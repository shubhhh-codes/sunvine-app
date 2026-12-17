import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { emitKeypressEvents } from 'node:readline';
import { fileURLToPath } from 'node:url';

const projectRoot = fileURLToPath(new URL('../', import.meta.url));
const [action, ...args] = process.argv.slice(2);
const windows = process.platform === 'win32';
const devConfigPath = join(projectRoot, 'config', 'development.example.json');
const debugApkPath = join(
  projectRoot,
  'build',
  'app',
  'outputs',
  'flutter-apk',
  'app-debug.apk',
);
const devPackageId = 'com.sunvine.ev.dev';

function quoteForCmd(value) {
  if (/["%\r\n]/.test(value)) {
    throw new Error(
      'Windows command paths and arguments cannot contain quotes, percent signs, or line breaks.',
    );
  }
  return /^[\w.:=\\/-]+$/.test(value) ? value : `"${value}"`;
}

function run(program, programArgs) {
  const batch = windows && program.endsWith('.bat');
  const command = batch
    ? `/d /v:off /s /c "${[program, ...programArgs].map(quoteForCmd).join(' ')}"`
    : null;
  const result = batch
    ? spawnSync(process.env.ComSpec || 'cmd.exe', [command], {
        cwd: projectRoot,
        stdio: 'inherit',
        windowsVerbatimArguments: true,
      })
    : spawnSync(program, programArgs, { cwd: projectRoot, stdio: 'inherit' });

  if (result.error) throw result.error;
  if (result.status !== 0) {
    console.error(`${program} failed (${result.signal ?? result.status}).`);
    process.exit(result.status ?? 1);
  }
}

function requireFile(path, hint) {
  if (!existsSync(path)) {
    throw new Error(`Missing ${path}. ${hint}`);
  }
}

function androidSdk() {
  return (
    process.env.ANDROID_HOME ||
    process.env.ANDROID_SDK_ROOT ||
    (windows && process.env.LOCALAPPDATA
      ? join(process.env.LOCALAPPDATA, 'Android', 'Sdk')
      : null)
  );
}

function adbExecutable() {
  const sdk = androidSdk();
  const sdkAdb = sdk && join(sdk, 'platform-tools', windows ? 'adb.exe' : 'adb');
  return sdkAdb && existsSync(sdkAdb) ? sdkAdb : 'adb';
}

function requestedDevice() {
  if (args.length === 2 && args[0] === '-d' && /^[\w.:-]+$/.test(args[1])) {
    return args[1];
  }
  if (args.length !== 0) {
    throw new Error(`Use node tool/android-app.mjs ${action} -d <device-id>.`);
  }
  return null;
}

function connectedDevices() {
  const result = spawnSync(adbExecutable(), ['devices'], {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'inherit'],
  });
  if (result.error || result.status !== 0) {
    throw new Error(
      'Could not run adb. Add Android platform-tools to PATH or pass -d <device-id>.',
    );
  }
  return [...result.stdout.matchAll(/^([\w.:-]+)[ \t]+device[ \t\r]*$/gm)].map(
    (match) => match[1],
  );
}

async function selectDevice() {
  const requested = requestedDevice();
  if (requested) return requested;

  const devices = connectedDevices();
  if (devices.length === 0) {
    throw new Error(
      'No authorized Android devices found. Connect a phone or start an emulator.',
    );
  }
  if (devices.length === 1) {
    console.log(`Using Android device ${devices[0]}.`);
    return devices[0];
  }

  const { stdin, stdout } = process;
  if (!stdin.isTTY || !stdout.isTTY) {
    throw new Error(
      'Multiple Android devices connected. Pass -d <device-id> to select one.',
    );
  }

  let index = 0;
  function render() {
    for (const [position, id] of devices.entries()) {
      stdout.write(`${position === index ? '>' : ' '} ${id}\n`);
    }
  }

  console.log('Select an Android device with Up/Down and Enter. Esc cancels.');
  render();
  emitKeypressEvents(stdin);
  const wasRaw = stdin.isRaw;
  stdin.setRawMode(true);
  stdin.resume();

  return new Promise((resolve, reject) => {
    function onKey(_text, key) {
      if (
        key?.name === 'return' ||
        key?.name === 'escape' ||
        (key?.ctrl && key.name === 'c')
      ) {
        stdin.off('keypress', onKey);
        stdin.setRawMode(wasRaw);
        stdin.pause();
        if (key.name === 'return') resolve(devices[index]);
        else reject(new Error('Device selection cancelled.'));
        return;
      }
      const step = key?.name === 'up' ? -1 : key?.name === 'down' ? 1 : 0;
      if (step === 0) return;
      index = (index + step + devices.length) % devices.length;
      stdout.moveCursor(0, -devices.length);
      render();
    }
    stdin.on('keypress', onKey);
  });
}

function flutterExecutable() {
  if (!windows) return 'flutter';
  const result = spawnSync('where.exe', ['flutter.bat'], { encoding: 'utf8' });
  const path = result.stdout
    ?.split(/\r?\n/)
    .find((entry) => entry.trim())
    ?.trim();
  if (!path) throw new Error('Could not find flutter.bat on PATH.');
  return path;
}

function attachLogs(device) {
  const adb = adbExecutable();
  const result = spawnSync(
    adb,
    ['-s', device, 'shell', 'pidof', '-s', devPackageId],
    { encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] },
  );
  if (result.error) throw result.error;
  const pid = result.stdout?.trim();
  if (result.status !== 0 || !/^\d+$/.test(pid ?? '')) {
    throw new Error(
      `Open ${devPackageId} on your device before attaching logs.`,
    );
  }
  run(adb, ['-s', device, 'logcat', `--pid=${pid}`]);
}

async function main() {
  if (action === 'dev') {
    requireFile(
      devConfigPath,
      'Restore config/development.example.json before running.',
    );
    const device = await selectDevice();
    run(flutterExecutable(), [
      'run',
      '-d',
      device,
      '--dart-define-from-file=config/development.example.json',
    ]);
    return;
  }

  if (action === 'debug') {
    if (args.length !== 0) {
      throw new Error('Use node tool/android-app.mjs debug without arguments.');
    }
    requireFile(
      devConfigPath,
      'Restore config/development.example.json before building.',
    );
    run(flutterExecutable(), [
      'build',
      'apk',
      '--debug',
      '--dart-define-from-file=config/development.example.json',
    ]);
    return;
  }

  if (action === 'install') {
    requireFile(debugApkPath, 'Run npm run app:debug first.');
    const device = await selectDevice();
    run(adbExecutable(), ['-s', device, 'install', '-r', debugApkPath]);
    return;
  }

  if (action === 'logs') {
    const device = await selectDevice();
    attachLogs(device);
    return;
  }

  throw new Error(
    'Use node tool/android-app.mjs with dev, debug, install, or logs.',
  );
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});

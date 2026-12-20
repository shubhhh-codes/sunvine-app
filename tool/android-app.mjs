import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { emitKeypressEvents } from 'node:readline';
import { fileURLToPath } from 'node:url';
import { dartDefineArgs } from './android-env.mjs';
import { runFilteredStream } from './android-log-view.mjs';
import { signedApkPath, signReleaseApk } from './android-sign.mjs';

const projectRoot = fileURLToPath(new URL('../', import.meta.url));
const [action, ...args] = process.argv.slice(2);
const windows = process.platform === 'win32';
const debugApkPath = join(
  projectRoot,
  'build',
  'app',
  'outputs',
  'flutter-apk',
  'app-debug.apk',
);
const prodPackageId = 'com.sunvine.ev';
const devPackageId = 'com.sunvine.ev.dev';
const rawLogs = args.includes('--raw');
if (rawLogs) args.splice(args.indexOf('--raw'), 1);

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

async function attachLogs(device, packageId) {
  const adb = adbExecutable();
  const result = spawnSync(
    adb,
    ['-s', device, 'shell', 'pidof', '-s', packageId],
    { encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] },
  );
  if (result.error) throw result.error;
  const pid = result.stdout?.trim();
  if (result.status !== 0 || !/^\d+$/.test(pid ?? '')) {
    throw new Error(`Open ${packageId} on your device before attaching logs.`);
  }
  await runFilteredStream(adb, ['-s', device, 'logcat', `--pid=${pid}`], {
    cwd: projectRoot,
    windows,
    quoteForCmd,
    raw: rawLogs,
  });
}

async function main() {
  if (action === 'dev') {
    const defineArgs = dartDefineArgs(projectRoot, requireFile);
    const device = await selectDevice();
    spawnSync(adbExecutable(), ['-s', device, 'reverse', 'tcp:3000', 'tcp:3000'], {
      stdio: 'ignore',
    });
    await runFilteredStream(
      flutterExecutable(),
      ['run', '-d', device, '--device-user', '0', ...defineArgs],
      { cwd: projectRoot, windows, quoteForCmd, passStdin: true, raw: rawLogs },
    );
    return;
  }

  if (action === 'debug') {
    if (args.length !== 0) {
      throw new Error('Use node tool/android-app.mjs debug without arguments.');
    }
    const defineArgs = dartDefineArgs(projectRoot, requireFile);
    run(flutterExecutable(), ['build', 'apk', '--debug', ...defineArgs]);
    return;
  }

  if (action === 'prod') {
    if (args.length !== 0) {
      throw new Error('Use node tool/android-app.mjs prod without arguments.');
    }
    const defineArgs = dartDefineArgs(projectRoot, requireFile, true);
    run(flutterExecutable(), ['build', 'apk', '--release', ...defineArgs]);
    return;
  }

  if (action === 'sign') {
    const showPassword = args.includes('--show');
    if (args.length > (showPassword ? 1 : 0)) {
      throw new Error('Use node tool/android-app.mjs sign [--show].');
    }
    await signReleaseApk({
      projectRoot,
      sdk: androidSdk(),
      windows,
      showPassword,
      requireFile,
      run,
    });
    return;
  }

  if (action === 'install') {
    const useDebug = args.includes('--debug');
    if (useDebug) args.splice(args.indexOf('--debug'), 1);
    const apk = useDebug ? debugApkPath : signedApkPath(projectRoot);
    requireFile(apk, useDebug ? 'Run npm run app:debug first.' : 'Run npm run app:sign first.');
    run(adbExecutable(), ['-s', await selectDevice(), 'install', '--user', '0', '-r', apk]);
    return;
  }

  if (action === 'logs') {
    const isDebug = args.includes('--debug');
    if (isDebug) args.splice(args.indexOf('--debug'), 1);
    await attachLogs(await selectDevice(), isDebug ? devPackageId : prodPackageId);
    return;
  }

  throw new Error(
    'Use node tool/android-app.mjs with dev, debug, prod, sign, install, or logs.',
  );
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});

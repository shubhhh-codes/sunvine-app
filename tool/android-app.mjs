import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { emitKeypressEvents } from 'node:readline';
import { fileURLToPath } from 'node:url';

const projectRoot = fileURLToPath(new URL('../', import.meta.url));
const [action, ...args] = process.argv.slice(2);
const windows = process.platform === 'win32';
const envLocalPath = join(projectRoot, '.env.local');
const envProdPath = join(projectRoot, '.env.production');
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

function readDotEnv(path) {
  const values = {};
  for (const rawLine of readFileSync(path, 'utf8').split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith('#')) continue;
    const idx = line.indexOf('=');
    if (idx <= 0) continue;
    const key = line.slice(0, idx).trim();
    const val = line.slice(idx + 1).trim().replace(/^["']|["']$/g, '');
    values[key] = val;
  }
  return values;
}

function osmFallbackArgs(reason) {
  requireFile(devConfigPath, 'Restore config/development.example.json.');
  console.log(`${reason}; using OpenStreetMap (flutter_map) for free testing.`);
  return [
    '--dart-define-from-file=config/development.example.json',
    '--dart-define=USE_OSM=true',
  ];
}

function dartDefineArgs(isProd = false) {
  const sourcePath = isProd && existsSync(envProdPath) ? envProdPath : envLocalPath;
  const sourceName =
    sourcePath === envProdPath ? '.env.production' : '.env.local';
  if (!isProd && !existsSync(sourcePath)) {
    return osmFallbackArgs('No .env.local found');
  }
  requireFile(
    sourcePath,
    'Copy .env.example to .env.local at the repo root and set GOOGLE_MAPS_API_KEY.',
  );
  const envValues = readDotEnv(sourcePath);
  const mapsKey = envValues.GOOGLE_MAPS_API_KEY ?? '';
  if (!mapsKey || mapsKey === 'your_google_maps_android_api_key') {
    if (!isProd) {
      return osmFallbackArgs(`No valid GOOGLE_MAPS_API_KEY in ${sourceName}`);
    }
    throw new Error(
      `Set a valid GOOGLE_MAPS_API_KEY in ${sourceName} before running.`,
    );
  }
  if (isProd) {
    return [`--dart-define-from-file=${sourceName}`, '--dart-define=APP_ENV=production'];
  }
  if (envValues.APP_ENV) {
    return [`--dart-define-from-file=${sourceName}`];
  }
  requireFile(
    devConfigPath,
    `Set APP_ENV in ${sourceName} or restore config/development.example.json.`,
  );
  return [
    '--dart-define-from-file=config/development.example.json',
    `--dart-define-from-file=${sourceName}`,
  ];
}

async function main() {
  if (action === 'dev') {
    const defineArgs = dartDefineArgs();
    const device = await selectDevice();
    run(flutterExecutable(), ['run', '-d', device, ...defineArgs]);
    return;
  }

  if (action === 'debug') {
    if (args.length !== 0) {
      throw new Error('Use node tool/android-app.mjs debug without arguments.');
    }
    const defineArgs = dartDefineArgs();
    run(flutterExecutable(), ['build', 'apk', '--debug', ...defineArgs]);
    return;
  }

  if (action === 'prod') {
    if (args.length !== 0) {
      throw new Error('Use node tool/android-app.mjs prod without arguments.');
    }
    const defineArgs = dartDefineArgs(true);
    run(flutterExecutable(), ['build', 'apk', '--release', ...defineArgs]);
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
    'Use node tool/android-app.mjs with dev, debug, prod, install, or logs.',
  );
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});

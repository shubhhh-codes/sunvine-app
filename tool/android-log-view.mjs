import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { createInterface } from 'node:readline';

const noisyPatterns = [
  /ProxyAndroidLoggerBackend/,
  /\bKumiho-Kumiho\b/,
  /\b(BufferQueueProducer|BufferQueueConsumer|BLASTBufferQueue|SurfaceFlinger|SurfaceView|Surface|HWUI|skia|mali_gralloc|Gralloc4|GraphicBufferAllocator|AHardwareBuffer|AdrenoVK|Adreno-AppProfiles|GrallocExtra|ConsumerBase)\b/,
  /QSPM AIDL service|libpenguin\.so|legacy_receive_flag|^I\/SV\[/,
  /\b(VRI\[|InsetsController|InsetsSourceConsumer|ImeTracker|ImeFocusController|InputTransport|InputMethodManager)\b/,
  /\b(Oplus\w*|IJankManager|DynamicFramerate|FRTCConfigManager|DynamicFrameRateController|ProfileInstaller|PowerHalMgrImpl|ClientParamsBlocking)\b/,
  /\b(Finsky|BoundBrokerSvc|FlagRegistrar|FlagStore|StrictMode|nativeloader|AssetManager2|WindowLayoutComponentImpl)\b/,
  /\b(ExtensionsLoader|LibMBrainProxy|ServiceManagerCppClient|DynamiteModule|GoogleCertificates|PlatformViewsController|TextureView)\b/,
  /Invalid base format! req_base_format/,
  /Compiler allocated \d+KB to compile/,
  /Background concurrent mark compact GC/,
  /^\s*at (m140\.|com\.google\.|android\.|androidx\.|java\.|io\.flutter\.plugin)/,
  /^\s*(Caused by|java\.lang\.Throwable)/,
];

const importantPatterns = [
  /^(Launching|Syncing|Running|Built|Flutter run|r Hot|R Hot|h List|d Detach|c Clear|q Quit|A Dart VM|The Flutter DevTools|Application finished|Lost connection)/,
  /\b(flutter|SUNVINE|Sunvine|FlutterGeolocator|GoogleMapController|Google Android Maps SDK|Google Maps Android API|MapsInitializer)\b/,
  /^[EF]\//,
  /\b(FATAL|Unhandled Exception|Exception:|Error:)\b/,
];

export function shouldPrintLogLine(line) {
  const trimmed = line.trim();
  if (!trimmed) return false;
  if (noisyPatterns.some((pattern) => pattern.test(trimmed))) return false;
  if (importantPatterns.some((pattern) => pattern.test(trimmed))) return true;
  return !/^[VDIW]\//.test(trimmed);
}

function formatLine(line, color) {
  if (!color) return line;
  if (/^[EF]\//.test(line) || /\b(FATAL|Exception|Error)\b/.test(line)) {
    return `\x1b[31m${line}\x1b[0m`;
  }
  if (/^W\//.test(line)) return `\x1b[33m${line}\x1b[0m`;
  if (/^I\/flutter\b/.test(line)) return `\x1b[36m${line}\x1b[0m`;
  return line;
}

export async function runFilteredStream(
  program,
  programArgs,
  { cwd, windows, quoteForCmd, passStdin = false, raw = false },
) {
  const batch = windows && program.endsWith('.bat');
  const command = batch
    ? [`/d /v:off /s /c "${[program, ...programArgs].map(quoteForCmd).join(' ')}"`]
    : programArgs;
  const child = spawn(batch ? process.env.ComSpec || 'cmd.exe' : program, command, {
    cwd,
    windowsVerbatimArguments: batch,
    stdio: [passStdin ? 'inherit' : 'ignore', 'pipe', 'inherit'],
  });
  const stop = () => child.kill();
  process.once('SIGINT', stop);

  try {
    if (raw) {
      child.stdout.pipe(process.stdout);
    } else {
      const color = Boolean(process.stdout.isTTY);
      if (color) {
        child.stdout.on('data', (chunk) => {
          const text = chunk.toString('utf8');
          if (/\x1b\[2J|\x1bc|^(?:\r?\n){2,}$/.test(text)) {
            process.stdout.write('\x1b[2J\x1b[3J\x1b[H');
          }
        });
      }
      const rl = createInterface({ input: child.stdout, crlfDelay: Infinity });
      rl.on('line', (line) => {
        if (shouldPrintLogLine(line)) {
          process.stdout.write(`${formatLine(line, color)}\n`);
        }
      });
    }
    const [exit] = await once(child, 'close');
    process.exitCode = exit ?? 1;
  } finally {
    process.off('SIGINT', stop);
    if (child.exitCode === null && child.signalCode === null) stop();
  }
}

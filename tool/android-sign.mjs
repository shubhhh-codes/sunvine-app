import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { createInterface } from 'node:readline/promises';

export function apkDir(projectRoot) {
  return join(projectRoot, 'build', 'app', 'outputs', 'flutter-apk');
}

export function signedApkPath(projectRoot) {
  const spec = readFileSync(join(projectRoot, 'pubspec.yaml'), 'utf8');
  const version = spec.match(/^version:\s*([\w.-]+)\+\d+\s*$/m)?.[1];
  if (!version) {
    throw new Error('Set a version and build number in pubspec.yaml.');
  }
  return join(apkDir(projectRoot), `Sunvine-EV-v${version}.apk`);
}

async function readVisiblePassword() {
  const rl = createInterface({ input: process.stdin, output: process.stdout });
  try {
    const password = await rl.question('Keystore password (visible): ');
    if (!password) throw new Error('Keystore password cannot be empty.');
    return password;
  } finally {
    rl.close();
  }
}

function runWithEnv(program, programArgs, projectRoot, windows, extraEnv) {
  const env = { ...process.env, ...extraEnv };
  const batch = windows && program.endsWith('.bat');
  const quote = (v) => (/^[\w.:=\\/-]+$/.test(v) ? v : `"${v}"`);
  const result = batch
    ? spawnSync(
        process.env.ComSpec || 'cmd.exe',
        [`/d /v:off /s /c "${[program, ...programArgs].map(quote).join(' ')}"`],
        { cwd: projectRoot, stdio: 'inherit', windowsVerbatimArguments: true, env },
      )
    : spawnSync(program, programArgs, { cwd: projectRoot, stdio: 'inherit', env });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    console.error(`${program} failed (${result.signal ?? result.status}).`);
    process.exit(result.status ?? 1);
  }
}

export async function signReleaseApk({
  projectRoot,
  sdk,
  windows,
  showPassword,
  requireFile,
  run,
}) {
  const input = join(apkDir(projectRoot), 'app-release.apk');
  requireFile(input, 'Run npm run app:prod first.');
  const output = signedApkPath(projectRoot);

  const home = process.env.USERPROFILE || process.env.HOME;
  if (!sdk) throw new Error('Set ANDROID_HOME or install Android SDK.');
  if (!home) throw new Error('Set your user profile directory before signing.');

  const vaultKeystore = join(projectRoot, 'Vault', 'sunvine-ev-release.jks');
  const homeKeystore = join(home, 'sunvine-ev-release.jks');
  const keystore =
    process.env.SUNVINE_KEYSTORE_PATH ||
    (existsSync(vaultKeystore) ? vaultKeystore : homeKeystore);
  const alias = process.env.SUNVINE_KEY_ALIAS || 'sunvine';
  const tools = join(resolve(sdk), 'build-tools', '36.0.0');
  const signer = join(tools, windows ? 'apksigner.bat' : 'apksigner');
  const zipalign = join(tools, windows ? 'zipalign.exe' : 'zipalign');

  requireFile(
    keystore,
    `Place sunvine-ev-release.jks in Vault/ or ${homeKeystore}, or set SUNVINE_KEYSTORE_PATH.`,
  );
  requireFile(signer, 'Install Android SDK Build Tools 36.0.0.');
  requireFile(zipalign, 'Install Android SDK Build Tools 36.0.0.');

  const signArgs = ['sign', '--ks', keystore, '--ks-key-alias', alias];
  if (showPassword) {
    const password = await readVisiblePassword();
    signArgs.push('--ks-pass', 'env:SUNVINE_KS_PASS', '--out', output, input);
    runWithEnv(signer, signArgs, projectRoot, windows, {
      SUNVINE_KS_PASS: password,
    });
  } else {
    console.log(
      `Signing with ${keystore}. Enter your keystore password when prompted.`,
    );
    signArgs.push('--out', output, input);
    run(signer, signArgs);
  }
  run(signer, ['verify', '--verbose', '--print-certs', output]);
  run(zipalign, ['-c', '-P', '16', '4', output]);
  console.log(`Signed APK: ${output}`);
}

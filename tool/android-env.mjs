import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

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

export function dartDefineArgs(projectRoot, requireFile, isProd = false) {
  const envLocalPath = join(projectRoot, '.env.local');
  const envProdPath = join(projectRoot, '.env.production');
  const devConfigPath = join(projectRoot, 'config', 'development.example.json');
  const sourcePath = isProd && existsSync(envProdPath) ? envProdPath : envLocalPath;
  const sourceName = sourcePath === envProdPath ? '.env.production' : '.env.local';

  requireFile(
    sourcePath,
    'Copy .env.example to .env.local at the repo root and set GOOGLE_MAPS_API_KEY.',
  );
  const envValues = readDotEnv(sourcePath);
  const mapsKey = envValues.GOOGLE_MAPS_API_KEY ?? '';
  if (!mapsKey || mapsKey === 'your_google_maps_android_api_key') {
    throw new Error(`Set a valid GOOGLE_MAPS_API_KEY in ${sourceName} before running.`);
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

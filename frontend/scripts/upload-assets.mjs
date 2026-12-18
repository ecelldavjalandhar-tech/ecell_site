// Uploads all site graphics/videos to Cloudinary and writes the resulting
// config into .env.local.   Usage:  npm run upload-assets
// Needs CLOUDINARY_URL=cloudinary://key:secret@cloud in .env.local (or the shell).
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawnSync } from 'node:child_process';
import { v2 as cloudinary } from 'cloudinary';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const envFile = path.join(root, '.env.local');
const backendEnvFile = path.join(root, '..', 'backend', '.env');
const readEnvFile = (file) =>
  Object.fromEntries(
    (fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '')
      .split(/\r?\n/).filter((l) => l.includes('=') && !l.trim().startsWith('#'))
      .map((l) => [l.slice(0, l.indexOf('=')).trim(), l.slice(l.indexOf('=') + 1).trim()]),
  );
const env = { ...readEnvFile(backendEnvFile), ...readEnvFile(path.join(root, '.env')), ...readEnvFile(envFile), ...process.env };
if (env.CLOUDINARY_URL) {
  env.CLOUDINARY_URL = env.CLOUDINARY_URL.replace(/[<>]/g, '').trim();
}
if (!env.CLOUDINARY_URL) {
  console.error('Missing CLOUDINARY_URL. Set it in backend/.env, frontend/.env.local, or your shell.');
  process.exit(1);
}
const urlMatch = env.CLOUDINARY_URL.match(/^cloudinary:\/\/([^:]+):([^@]+)@(.+)$/);
if (!urlMatch) {
  console.error('Invalid CLOUDINARY_URL format. Expected: cloudinary://api_key:api_secret@cloud_name');
  process.exit(1);
}
const [, api_key, api_secret, cloud_name] = urlMatch;
process.env.CLOUDINARY_URL = env.CLOUDINARY_URL;
cloudinary.config({ cloud_name, api_key, api_secret, secure: true });
const cloudName = cloud_name;
const folder = env.VITE_CLOUDINARY_FOLDER || 'ecell';

// Video source folder (default: ../Assets inside the repo). Override: ASSETS_DIR=...
const assetsDir = path.resolve(env.ASSETS_DIR || path.join(root, '..', 'Assets'));
const pub = (f) => path.join(root, 'public', f);
const list = [
  { id: 'logo', type: 'image', file: pub('logo.png') },
  { id: 'backdrop_night_image', type: 'image', file: pub('Moonlit Temple Garden at Night (1).png') },
  { id: 'backdrop_day_image', type: 'image', file: pub('Red and White Garden Courtyard.png') },
  { id: 'backdrop_night_video', type: 'video', file: path.join(assetsDir, 'NIGHT_BACKDROP_4k.mp4') },
  { id: 'backdrop_day_video', type: 'video', file: path.join(assetsDir, 'finalise_web_backdrop_4k.mp4') },
];
const LIMIT = 100 * 1024 * 1024; // Cloudinary free plan per-video limit
const keyOf = (id) => `VITE_ASSET_${id.toUpperCase()}`;

// Shrink a video with ffmpeg if it exceeds the plan limit (4K -> 1080p web backdrop).
function shrink(file) {
  const out = path.join(os.tmpdir(), `ecell-${path.basename(file)}`);
  console.log(`  ${path.basename(file)} is over 100MB -> compressing to 1080p (one-off)...`);
  const r = spawnSync('ffmpeg', ['-y', '-i', file, '-vf', 'scale=-2:1080', '-c:v', 'libx264', '-crf', '27',
    '-preset', 'medium', '-an', '-movflags', '+faststart', out], { stdio: 'inherit' });
  if (r.status !== 0) throw new Error('ffmpeg failed/not installed. Compress the video manually below 100MB.');
  return out;
}

const urls = {};
for (const a of list) {
  if (!fs.existsSync(a.file)) { console.warn(`skip (not found): ${a.file}`); continue; }
  let file = a.file;
  if (a.type === 'video' && fs.statSync(file).size > LIMIT) file = shrink(file);
  const size = fs.statSync(file).size;
  console.log(`Uploading ${a.id} (${(size / 1048576).toFixed(1)} MB)...`);
  const opts = { public_id: a.id, folder, resource_type: a.type, overwrite: true, invalidate: true };
  const res = a.type === 'video' && size > 20 * 1024 * 1024
    ? await new Promise((resolve, reject) => {
        cloudinary.uploader.upload_large(file, { ...opts, chunk_size: 20 * 1024 * 1024 }, (err, result) =>
          err ? reject(err) : resolve(result),
        );
      })
    : await cloudinary.uploader.upload(file, opts);
  if (!res?.secure_url) throw new Error(`Upload returned no secure_url for ${a.id}`);
  urls[a.id] = res.secure_url;
  console.log(`  -> ${res.secure_url}`);
}

// Persist: cloud name + exact URLs (so the site works with no further setup).
const cur = readEnvFile(envFile);
cur.VITE_CLOUDINARY_CLOUD_NAME = cloudName;
cur.VITE_CLOUDINARY_FOLDER = folder;
for (const [id, u] of Object.entries(urls)) cur[keyOf(id)] = u;
fs.writeFileSync(envFile, Object.entries(cur).map(([k, v]) => `${k}=${v}`).join('\n') + '\n');
console.log(`\nDone. Wrote ${Object.keys(urls).length} URLs to .env.local. Restart \`npm run dev\`.`);

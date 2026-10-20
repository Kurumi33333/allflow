// Dev server with the Flutter app on its own origin, like production should be:
//   landing  -> http://localhost:5174
//   app      -> http://127.0.0.1:5175   (a different *site*, so the browser gives it its own process)
// Needs `npm run sync-app` first; this serves a copy of it with base href "/" from .app-site/.
import { createServer } from 'node:http';
import { createReadStream, statSync, existsSync, readFileSync } from 'node:fs';
import { spawn, spawnSync } from 'node:child_process';
import { extname, join, normalize } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const site = join(root, '.app-site');
spawnSync(process.execPath, [join(root, 'scripts/sync-app.mjs'), join(root, 'public/app')], {
  env: { ...process.env, OUT: site, APP_BASE: '/' }, stdio: 'inherit',
});
const mime = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.otf': 'font/otf', '.ttf': 'font/ttf', '.bin': 'application/octet-stream', '.frag': 'text/plain', '.symbols': 'text/plain' };
createServer((req, res) => {
  const p = normalize(decodeURIComponent(new URL(req.url, 'http://x').pathname)).split(/[\\/]+/).filter((x) => x !== '..').join('/');
  let f = join(site, p);
  if (existsSync(f) && statSync(f).isDirectory()) f = join(f, 'index.html');
  if (!existsSync(f)) { res.writeHead(404).end('not found'); return; }
  res.writeHead(200, { 'Content-Type': mime[extname(f)] || 'application/octet-stream', 'Cache-Control': 'no-cache' });
  createReadStream(f).pipe(res);
}).listen(5175, '127.0.0.1', () => console.log('app   http://127.0.0.1:5175'));

spawn('npx', ['vite', '--host', '--port', '5174'], {
  cwd: root, stdio: 'inherit', shell: true,
  env: { ...process.env, VITE_FRAME_URL: 'http://127.0.0.1:5175/index.html?fullscreen' },
});

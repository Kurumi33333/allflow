// Copies the Flutter web build (flutter build web ... -> ../build/web) into public/app
// so the landing page can embed the real app in iframes. Run: npm run sync-app
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { cpSync, rmSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
// Usage: npm run sync-app [path/to/build/web]  (default ../build/web, built with --dart-define=ALLFLOW_PREVIEW=true)
const src = process.argv[2] ? pathToFileURL(resolve(process.argv[2]) + '/') : new URL('../../build/web/', import.meta.url);
// APP_BASE: where the app is served from (default /app/, or / when it has its own host). OUT: target dir.
const base = process.env.APP_BASE || '/app/';
const dst = process.env.OUT ? pathToFileURL(resolve(process.env.OUT) + '/') : new URL('../public/app/', import.meta.url);
if (!existsSync(src)) { console.error('Missing ../build/web — build the Flutter web app first.'); process.exit(1); }
rmSync(dst, { recursive: true, force: true });
cpSync(src, dst, { recursive: true });
rmSync(new URL('assets/assets/speech', dst), { recursive: true, force: true }); // not used on Web
// Only the CanvasKit builds the loader can pick (renderer: canvaskit); drop skwasm / wimp variants.
for (const f of ['skwasm','skwasm_heavy','wimp']) for (const e of ['js','js.symbols','wasm']) rmSync(new URL(`canvaskit/${f}.${e}`, dst), { force: true });
const idx = new URL('index.html', dst);
writeFileSync(idx, readFileSync(idx, 'utf8').replace(/<base href="[^"]*">/, `<base href="${base}">`));
console.log('synced build/web -> public/app');

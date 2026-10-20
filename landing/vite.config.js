import { defineConfig, loadEnv } from 'vite';

// When the app lives on its own origin, the same-origin preload hints for /app/* would only 404
// (and the HTTP cache is partitioned per frame site, so they could not warm the iframe anyway).
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');
  return {
    plugins: [
      {
        name: 'drop-same-origin-app-preload',
        transformIndexHtml: (html) => (env.VITE_FRAME_URL ? html.replace(/^\s*<link rel="preload" href="\/app\/[^>]*>\r?\n/gm, '') : html),
      },
    ],
  };
});

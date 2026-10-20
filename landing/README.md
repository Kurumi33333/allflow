# ALLFLOW landing

GSAP + ScrollTrigger + Lenis. The phone is Apple's iPhone 18 Pro bezel around the real Flutter preview build.

```bash
npm install
npm run sync-app [path/to/build/web]   # copy the Flutter preview build into public/app (flutter build web --dart-define=ALLFLOW_PREVIEW=true)
npm run dev:split                      # landing :5174 + app on its own site 127.0.0.1:5175 (how production should run)
npm run dev                            # single origin: app at /app (simpler, but shares the page's thread)
```

Production: deploy the app build as its own Pages project (its own `*.pages.dev` is a different site, so the browser
runs it in a separate process), then build the landing with `VITE_FRAME_URL=https://<app-host>/index.html?fullscreen`
and `VITE_APP_URL=<link for the 在线体验 buttons>`. The page and the app talk by `postMessage`
(bridge in `web/index.html`).

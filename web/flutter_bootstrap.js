{{flutter_js}}
{{flutter_build_config}}

// On a desktop browser index.html builds an iPhone frame and marks its screen as the
// host element; Flutter then renders only inside that screen. On phones and narrow
// windows there is no host and the app takes the whole page, as before.
const stage = (min, max, text) => window.__alStage && window.__alStage(min, max, text);
stage(12, 45, '正在下载应用…');
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    stage(50, 78, '正在启动引擎…');
    const host = document.getElementById('allflow-screen');
    const appRunner = await engineInitializer.initializeEngine(host ? { hostElement: host } : {});
    stage(82, 96, '正在渲染界面…');
    await appRunner.runApp();
    // Backstop in case the first-frame event is not delivered.
    setTimeout(() => window.__alDone && window.__alDone(), 1500);
  },
});

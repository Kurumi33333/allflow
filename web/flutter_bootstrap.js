{{flutter_js}}
{{flutter_build_config}}

// On a desktop browser index.html builds an iPhone frame and marks its screen as the
// host element; Flutter then renders only inside that screen. On phones and narrow
// windows there is no host and the app takes the whole page, as before.
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    const host = document.getElementById('allflow-screen');
    const appRunner = await engineInitializer.initializeEngine(host ? { hostElement: host } : {});
    await appRunner.runApp();
  },
});

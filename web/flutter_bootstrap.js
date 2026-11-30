{{flutter_js}}
{{flutter_build_metadata}}

_flutter.loader.load({
  config: {
    // Serve the renderer from our own /canvaskit/ copy (the CSP blocks the gstatic CDN).
    canvasKitBaseUrl: "canvaskit/",
  },
});

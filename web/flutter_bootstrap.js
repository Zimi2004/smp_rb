{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    // Use the CanvasKit files included in build/web, not Google's CDN.
    canvasKitBaseUrl: "canvaskit/",
    canvasKitVariant: "full",
  },
});

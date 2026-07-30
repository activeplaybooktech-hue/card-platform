{{flutter_js}}
{{flutter_build_config}}

// Keep the Web development runner self-contained. The Flutter tool serves the
// matching CanvasKit build at this path, so startup never depends on gstatic or
// another external runtime asset host.
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: 'canvaskit/',
  },
});

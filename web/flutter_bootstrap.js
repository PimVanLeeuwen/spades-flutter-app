{{flutter_js}}
{{flutter_build_config}}

// One engine for all browsers, so service_worker.js knows which files to keep.
// The app registers its own service worker, in index.html.
_flutter.loader.load({ config: { canvasKitVariant: 'full' } });

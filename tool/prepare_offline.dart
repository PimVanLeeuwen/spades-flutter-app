import 'dart:io';

/// Lists the files of a finished web build in its service worker, so the
/// browser can keep the app on the device. Run it after every
/// `flutter build web --no-web-resources-cdn`.
void main(List<String> arguments) {
  final build = Directory(arguments.firstOrNull ?? 'build/web');
  final files = prepareOffline(build);
  stdout.writeln('The app works offline with ${files.length} files.');
}

/// Files that have to be there. Without them the app would only seem to work
/// offline, so a build that misses one is refused.
const _required = [
  'index.html',
  'flutter_bootstrap.js',
  'main.dart.js',
  'manifest.json',
  'favicon.ico',
  'favicon.svg',
  'canvaskit/canvaskit.js',
  'canvaskit/canvaskit.wasm',
  'assets/FontManifest.json',
  'assets/AssetManifest.bin.json',
];

List<String> prepareOffline(Directory build) {
  File at(String path) => File('${build.path}/$path');

  for (final path in _required) {
    if (!at(path).existsSync()) {
      throw StateError(
        '$path is missing. Build with flutter build web --no-web-resources-cdn',
      );
    }
  }
  final assets = Directory('${build.path}/assets')
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.substring(build.path.length + 1))
      // The licences of all packages: large, and not shown in the app.
      .where((path) => path != 'assets/NOTICES');
  final files = {..._required, ...assets}.toList()..sort();

  // FNV-1a over all names and contents: any change gives a new version.
  var hash = 0x811c9dc5;
  void add(List<int> bytes) {
    for (final byte in bytes) {
      hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
    }
  }

  for (final path in files) {
    add(path.codeUnits);
    add(at(path).readAsBytesSync());
  }

  final worker = at('service_worker.js');
  // The start page is asked for as the folder, not as index.html.
  final urls = ['./', ...files.where((path) => path != 'index.html')];
  worker.writeAsStringSync(
    _fill(
      _fill(
        worker.readAsStringSync(),
        'VERSION',
        "'${hash.toRadixString(16)}'",
      ),
      'FILES',
      "[\n${urls.map((url) => "  '$url',\n").join()}]",
    ),
  );
  return urls;
}

/// Replaces the value of the constant [name], also when it was filled before.
String _fill(String script, String name, String value) {
  final constant = RegExp('const $name = [^;]*;');
  if (!constant.hasMatch(script)) {
    throw StateError('service_worker.js has no constant $name');
  }
  return script.replaceFirst(constant, 'const $name = $value;');
}

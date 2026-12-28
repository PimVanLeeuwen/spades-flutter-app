import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/prepare_offline.dart';

void main() {
  late Directory build;

  void write(String path, [String text = 'x']) => File('${build.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

  String worker() => File('${build.path}/service_worker.js').readAsStringSync();
  String version() =>
      RegExp("const VERSION = '(.*)';").firstMatch(worker())!.group(1)!;

  setUp(() {
    build = Directory.systemTemp.createTempSync('scorebord');
    for (final path in [
      'index.html',
      'flutter_bootstrap.js',
      'main.dart.js',
      'manifest.json',
      'favicon.ico',
      'favicon.svg',
      'canvaskit/canvaskit.js',
      'canvaskit/canvaskit.wasm',
      'canvaskit/skwasm.wasm',
      'assets/FontManifest.json',
      'assets/AssetManifest.bin.json',
      'assets/NOTICES',
      'assets/fonts/fallback/Roboto-Regular.ttf',
    ]) {
      write(path);
    }
    // The real one, so a change there cannot break this step unnoticed.
    File('web/service_worker.js').copySync('${build.path}/service_worker.js');
  });

  tearDown(() => build.deleteSync(recursive: true));

  test('lists what the app needs, and nothing it does not use', () {
    final files = prepareOffline(build);
    expect(files, contains('./'));
    expect(files, contains('assets/fonts/fallback/Roboto-Regular.ttf'));
    expect(files, contains('canvaskit/canvaskit.wasm'));
    expect(files, isNot(contains('canvaskit/skwasm.wasm')));
    expect(files, isNot(contains('assets/NOTICES')));
    for (final file in files) {
      expect(worker(), contains("  '$file',\n"));
    }
  });

  test('gives a new version only when a file changed', () {
    prepareOffline(build);
    final first = version();
    prepareOffline(build);
    expect(version(), first);
    write('main.dart.js', 'changed');
    prepareOffline(build);
    expect(version(), isNot(first));
  });

  test('refuses a build that would still need the internet', () {
    File('${build.path}/canvaskit/canvaskit.wasm').deleteSync();
    expect(() => prepareOffline(build), throwsStateError);
  });
}

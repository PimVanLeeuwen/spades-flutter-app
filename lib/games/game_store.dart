import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../bridge/bridge_game.dart';
import '../spades/spades_game.dart';
import 'key_value_store.dart';
import 'saved_game.dart';

/// Loads and saves games, each under its own key, so one damaged game never
/// takes the others with it.
class GameStore {
  static const _prefix = 'game.';

  /// Raise this when the format changes, and convert older versions in
  /// [_decode].
  static const _version = 1;

  final KeyValueStore _store;

  const GameStore(this._store);

  /// All games, most recently changed first. A game that cannot be read is
  /// left out, but stays stored.
  Future<List<SavedGame>> loadAll() async {
    final games = <SavedGame>[];
    for (final key in await _store.keys()) {
      if (!key.startsWith(_prefix)) continue;
      try {
        final text = await _store.read(key);
        if (text != null) games.add(_decode(text));
      } catch (error) {
        // Only the kind of error: the data itself holds player names.
        debugPrint('Skipped an unreadable game: ${error.runtimeType}');
      }
    }
    return games..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> save(SavedGame game) =>
      _store.write('$_prefix${game.id}', _encode(game));

  Future<void> delete(String id) => _store.remove('$_prefix$id');

  String _encode(SavedGame game) => jsonEncode({
    'version': _version,
    'type': switch (game) {
      SpadesGame() => 'spades',
      BridgeGame() => 'bridge',
      _ => throw ArgumentError.value(game, 'game', 'is of an unknown type'),
    },
    ...game.toJson(),
  });

  SavedGame _decode(String text) {
    final json = jsonDecode(text) as Map<String, Object?>;
    if (json['version'] != _version) {
      throw const FormatException('Unknown version');
    }
    return switch (json['type']) {
      'spades' => SpadesGame.fromJson(json),
      'bridge' => BridgeGame.fromJson(json),
      _ => throw const FormatException('Unknown type of game'),
    };
  }
}

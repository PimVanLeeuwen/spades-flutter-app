import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../bridge/bridge_game.dart';
import '../spades/spades_game.dart';
import 'game_store.dart';
import 'key_value_store.dart';
import 'saved_game.dart';

final gameStoreProvider = Provider<GameStore>(
  (ref) => GameStore(DeviceStore()),
);

/// The clock, replaceable in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// All saved games of both kinds, most recently changed first.
final savedGamesProvider = AsyncNotifierProvider<SavedGames, List<SavedGame>>(
  SavedGames.new,
);

class SavedGames extends AsyncNotifier<List<SavedGame>> {
  @override
  Future<List<SavedGame>> build() => ref.watch(gameStoreProvider).loadAll();

  Future<SpadesGame> startSpades(List<String> players) => _add(
    SpadesGame.start(id: const Uuid().v4(), now: _now(), players: players),
  );

  Future<BridgeGame> startBridge(List<String> players) => _add(
    BridgeGame.start(
      id: const Uuid().v4(),
      now: _now(),
      players: players,
    ).withNewRound(),
  );

  /// Shows the change at once and then stores it. The returned future fails
  /// when storing fails, for example because the browser's storage is full.
  Future<void> save(SavedGame game) async {
    await future;
    final changed = game.withUpdatedAt(_now());
    state = AsyncData([
      changed,
      for (final other in state.requireValue)
        if (other.id != game.id) other,
    ]);
    await ref.read(gameStoreProvider).save(changed);
  }

  /// Changes the latest version of a game, so quick taps after each other all
  /// count. Does nothing when the game is gone or [change] returns it as is.
  Future<void> change<T extends SavedGame>(
    String id,
    T Function(T game) change,
  ) async {
    await future;
    final game = state.requireValue.where((game) => game.id == id).firstOrNull;
    if (game is! T) return;
    final changed = change(game);
    if (!identical(changed, game)) await save(changed);
  }

  Future<void> delete(String id) async {
    await future;
    await ref.read(gameStoreProvider).delete(id);
    state = AsyncData([
      for (final game in state.requireValue)
        if (game.id != id) game,
    ]);
  }

  Future<T> _add<T extends SavedGame>(T game) async {
    await save(game);
    return game;
  }

  DateTime _now() => ref.read(clockProvider)();
}

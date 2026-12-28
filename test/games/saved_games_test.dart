import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/bridge/bridge_game.dart';
import 'package:spades/games/game_store.dart';
import 'package:spades/games/saved_games.dart';

import 'memory_store.dart';

void main() {
  late MemoryStore memory;
  late DateTime now;

  ProviderContainer openApp() {
    final container = ProviderContainer.test(
      overrides: [
        gameStoreProvider.overrideWithValue(GameStore(memory)),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    container.listen(savedGamesProvider, (_, _) {});
    return container;
  }

  setUp(() {
    memory = MemoryStore();
    now = DateTime.utc(2027);
  });

  test('new games of both kinds are still there after a restart', () async {
    final games = openApp().read(savedGamesProvider.notifier);
    final spades = await games.startSpades(['A', 'B', 'C', 'D']);
    now = now.add(const Duration(minutes: 1));
    final bridge = await games.startBridge(['A', 'B', 'C']);
    expect(spades.id, isNot(bridge.id));

    final reopened = await openApp().read(savedGamesProvider.future);
    expect([for (final g in reopened) g.id], [bridge.id, spades.id]);
  });

  test('saving moves a game to the top with a new time', () async {
    final app = openApp();
    final games = app.read(savedGamesProvider.notifier);
    final first = await games.startBridge(['A', 'B']);
    await games.startBridge(['C', 'D']);
    now = now.add(const Duration(hours: 1));
    await games.save(first.withNewRound());

    final list = app.read(savedGamesProvider).requireValue;
    expect(list, hasLength(2));
    expect(list.first.id, first.id);
    expect(list.first.updatedAt, now);
    expect((list.first as BridgeGame).rounds, hasLength(2));
  });

  test('a deleted game is gone, also after a restart', () async {
    final app = openApp();
    final games = app.read(savedGamesProvider.notifier);
    final game = await games.startBridge(['A', 'B']);
    await games.delete(game.id);
    expect(app.read(savedGamesProvider).requireValue, isEmpty);
    expect(await openApp().read(savedGamesProvider.future), isEmpty);
  });

  test('a failed save is reported and keeps the change on screen', () async {
    final app = openApp();
    final games = app.read(savedGamesProvider.notifier);
    final game = await games.startBridge(['A', 'B']);
    memory.failWrites = true;
    await expectLater(games.save(game.withNewRound()), throwsStateError);
    final shown = app.read(savedGamesProvider).requireValue.single;
    expect((shown as BridgeGame).rounds, hasLength(2));
  });
}

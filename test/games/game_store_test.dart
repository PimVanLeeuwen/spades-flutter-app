import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spades/bridge/bridge_game.dart';
import 'package:spades/games/game_store.dart';
import 'package:spades/games/saved_game.dart';
import 'package:spades/spades/spades_game.dart';
import 'package:spades/spades/spades_hand.dart';

import 'memory_store.dart';

final _spades = SpadesGame(
  id: 's',
  createdAt: DateTime.utc(2027),
  updatedAt: DateTime.utc(2027, 1, 2),
  players: const ['Ann/a', 'Bram "B"', 'Ças', 'Dewi'],
  hands: const [
    SpadesHand(
      firstTeam: TeamHand(
        firstBid: PlayerBid.nil(NilResult.made),
        secondBid: PlayerBid(4),
        tricksWon: 6,
      ),
      secondTeam: TeamHand(
        firstBid: PlayerBid.nil(NilResult.failed),
        secondBid: PlayerBid(7),
        tricksWon: 7,
      ),
    ),
  ],
  openHand: const SpadesHand(
    firstTeam: TeamHand(firstBid: PlayerBid.nil(), secondBid: PlayerBid(3)),
  ),
);

final _bridge = BridgeGame(
  id: 'b',
  createdAt: DateTime.utc(2027),
  updatedAt: DateTime.utc(2027, 1, 3),
  players: const ['Anna', 'Bram', 'Cas'],
  rounds: const [
    [12, -2, 10],
    [-4, 14, 0],
  ],
  isFinished: true,
);

void main() {
  late MemoryStore memory;
  late GameStore store;

  setUp(() {
    memory = MemoryStore();
    store = GameStore(memory);
  });

  /// Saves [game], then changes its stored JSON.
  Future<void> saveDamaged(
    SavedGame game,
    void Function(Map<String, dynamic>) damage,
  ) async {
    await store.save(game);
    final json = jsonDecode(memory.data['game.${game.id}']!);
    damage(json as Map<String, dynamic>);
    memory.data['game.${game.id}'] = jsonEncode(json);
  }

  test('a Spades game comes back exactly as it was saved', () async {
    await store.save(_spades);
    final loaded = (await store.loadAll()).single as SpadesGame;
    expect(loaded.players, _spades.players);
    expect(loaded.createdAt, _spades.createdAt);
    expect(loaded.updatedAt, _spades.updatedAt);
    expect(loaded.hands, _spades.hands);
    expect(loaded.openHand, _spades.openHand);
  });

  test('a Boeren Bridge game comes back exactly as it was saved', () async {
    await store.save(_bridge);
    final loaded = (await store.loadAll()).single as BridgeGame;
    expect(loaded.players, _bridge.players);
    expect(loaded.rounds, _bridge.rounds);
    expect(loaded.isFinished, isTrue);
  });

  test('games are sorted by last change and can be deleted', () async {
    await store.save(_spades);
    await store.save(_bridge);
    expect([for (final g in await store.loadAll()) g.id], ['b', 's']);
    await store.delete('b');
    expect([for (final g in await store.loadAll()) g.id], ['s']);
  });

  test('damaged games are skipped, kept, and do not hide others', () async {
    await store.save(_bridge);
    memory.data['game.x'] = 'not json';
    memory.data['game.y'] = '{"version": 1, "type": "poker"}';
    await saveDamaged(_spades, (json) => json['hands'][0][0]['won'] = 99);
    expect([for (final g in await store.loadAll()) g.id], ['b']);
    expect(memory.data, hasLength(4));
  });

  test(
    'games that break the rules or are from a newer app are skipped',
    () async {
      for (final damage in <void Function(Map<String, dynamic>)>[
        (json) => json['version'] = 2,
        (json) => json['players'] = ['Anna'],
        (json) => json['hands'][0][0]['won'] = null,
        (json) => json['hands'][0][1]['bids'][0]['nil'] = 'maybe',
      ]) {
        await saveDamaged(_spades, damage);
        expect(await store.loadAll(), isEmpty);
      }
      await saveDamaged(_bridge, (json) => json['rounds'][0] = [1, 2]);
      memory.data.remove('game.s');
      expect(await store.loadAll(), isEmpty);
    },
  );

  test('keys of other apps on the same site are ignored', () async {
    memory.data['theme'] = 'dark';
    expect(await store.loadAll(), isEmpty);
  });
}

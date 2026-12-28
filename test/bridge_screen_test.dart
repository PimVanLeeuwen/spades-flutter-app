import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/bridge/bridge_game.dart';
import 'package:spades/games/game_store.dart';
import 'package:spades/games/saved_games.dart';
import 'package:spades/main.dart';
import 'package:spades/widget/win_card.dart';

import 'games/memory_store.dart';

BridgeGame _game(
  List<List<int>> rounds, {
  List<String> players = const ['Anna', 'Bram', 'Cas', 'Dewi'],
  bool finished = false,
}) => BridgeGame(
  id: 'b',
  createdAt: DateTime(2026, 12, 28),
  updatedAt: DateTime(2026, 12, 28),
  players: players,
  rounds: rounds,
  isFinished: finished,
);

void main() {
  late MemoryStore memory;

  setUp(() => memory = MemoryStore());

  Future<void> open(
    WidgetTester tester, {
    String at = '/bridge/b',
    BridgeGame? game,
    Size size = const Size(375, 812),
  }) async {
    if (game != null) await GameStore(memory).save(game);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [gameStoreProvider.overrideWithValue(GameStore(memory))],
        child: App(initialLocation: at),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<BridgeGame> stored() async =>
      (await GameStore(memory).loadAll()).single as BridgeGame;

  /// Taps the button of the n-th player, in the first editor on screen.
  Future<void> score(WidgetTester tester, String button, int player) async {
    await tester.tap(find.widgetWithText(CupertinoButton, button).at(player));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<CupertinoButton>(find.widgetWithText(CupertinoButton, label))
          .onPressed !=
      null;

  testWidgets('from the home screen to a finished game', (tester) async {
    await open(tester, at: '/');
    await tapText(tester, 'Boeren Bridge');
    await tester.enterText(find.byType(CupertinoTextField).at(0), 'Anna');
    await tester.enterText(find.byType(CupertinoTextField).at(1), 'Bram');
    await tapText(tester, 'Start spel');
    expect(find.text('Ronde 1'), findsOneWidget);
    expect(find.text('Vul de scores in'), findsOneWidget);
    expect(enabled(tester, 'Ronde 2 toevoegen'), isFalse);
    expect(enabled(tester, 'Spel afronden'), isFalse);

    await score(tester, '+10', 0);
    await score(tester, '+2', 0);
    await score(tester, '-10', 1);
    await score(tester, '-2', 1);
    expect((await stored()).rounds, [
      [12, -12],
    ]);

    await tapText(tester, 'Ronde 2 toevoegen');
    expect(find.text('Ronde 2'), findsOneWidget);
    // An added round that stays empty is not part of the result.
    await tapText(tester, 'Spel afronden');
    expect(find.text('Anna wint'), findsOneWidget);
    expect(find.text('12 punten na 1 ronde'), findsOneWidget);
    expect((await stored()).isFinished, isTrue);

    await tapText(tester, 'Verder spelen');
    expect(find.byType(WinCard), findsNothing);
    expect((await stored()).isFinished, isFalse);
    expect(find.text('Ronde 1'), findsOneWidget);
  });

  testWidgets('fast taps all count, but a double tap adds one round', (
    tester,
  ) async {
    await open(
      tester,
      game: _game([
        [0, 0, 0, 0],
      ]),
    );
    final plus = tester.getCenter(find.text('+2').first);
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(plus);
    }
    await tester.pumpAndSettle();
    expect((await stored()).rounds.single, [8, 0, 0, 0]);

    final add = tester.getCenter(find.text('Ronde 2 toevoegen'));
    await tester.tapAt(add);
    await tester.tapAt(add);
    await tester.pumpAndSettle();
    expect((await stored()).rounds, hasLength(2));
  });

  testWidgets('odd looking scores get a hint and never block', (tester) async {
    for (final (scores, hint) in [
      ([12, 10, -2, 0], 'Dewi staat nog op 0'),
      ([12, 0, -2, 0], '2 spelers staan nog op 0'),
      ([12, 0, 4, -2], 'Cas: +4 is ongebruikelijk'),
      ([13, 10, 10, -2], 'Anna: +13 is oneven'),
      ([12, 38, 10, -2], 'Bram: normaal hoogstens +36'),
      ([12, -28, 10, -2], 'Bram: normaal minstens -26'),
    ]) {
      await open(tester, game: _game([scores]));
      expect(find.text(hint), findsOneWidget);
      expect(enabled(tester, 'Ronde 2 toevoegen'), isTrue);
      expect(enabled(tester, 'Spel afronden'), isTrue);
    }
    await open(
      tester,
      game: _game([
        [12, 10, 10, -2],
      ]),
    );
    expect(find.textContaining(':'), findsNothing);
    expect(find.textContaining('nog op 0'), findsNothing);
  });

  testWidgets('an earlier round can be corrected or left as it was', (
    tester,
  ) async {
    final game = _game([
      [12, 10, 10, -2],
      [10, 10, 10, 10],
    ]);
    await open(tester, game: game);
    await tester.tap(find.byIcon(CupertinoIcons.pencil));
    await tester.pumpAndSettle();
    await score(tester, '+10', 3);
    expect((await stored()).rounds.first, [12, 10, 10, -2]);
    await tapText(tester, 'Annuleren');
    expect((await stored()).rounds, game.rounds);

    await tester.tap(find.byIcon(CupertinoIcons.pencil));
    await tester.pumpAndSettle();
    await score(tester, '+10', 3);
    await score(tester, '+2', 3);
    await tapText(tester, 'Wijziging opslaan');
    expect((await stored()).rounds.first, [12, 10, 10, 10]);
  });

  testWidgets('correcting a finished game can change the winner', (
    tester,
  ) async {
    await open(
      tester,
      game: _game([
        [12, 10, 10, -2],
      ], finished: true),
    );
    expect(find.text('Anna wint'), findsOneWidget);
    await tester.tap(find.byIcon(CupertinoIcons.pencil));
    await tester.pumpAndSettle();
    await score(tester, '+2', 1);
    await tapText(tester, 'Wijziging opslaan');
    expect(find.text('Anna en Bram winnen'), findsOneWidget);
  });

  testWidgets('rounds can be deleted after a question, even the last one', (
    tester,
  ) async {
    await open(
      tester,
      game: _game([
        [12, 10, 10, -2],
      ]),
    );
    await tester.tap(find.byIcon(CupertinoIcons.trash));
    await tester.pumpAndSettle();
    expect(find.text('Ronde 1 verwijderen?'), findsOneWidget);
    await tapText(tester, 'Verwijderen');
    expect((await stored()).rounds, isEmpty);
    await tapText(tester, 'Ronde 1 toevoegen');
    expect((await stored()).rounds, hasLength(1));
  });

  testWidgets('the history shows the winner first', (tester) async {
    final rounds = [
      [10, 14, -2, 12],
    ];
    await open(tester, at: '/games', game: _game(rounds, finished: true));
    expect(find.text('Afgelopen'), findsOneWidget);
    expect(find.text('Bram'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('Dewi 12, Anna 10, Cas -2'), findsOneWidget);

    await open(tester, at: '/games', game: _game(rounds));
    expect(find.text('Nog bezig'), findsOneWidget);
    expect(find.text('Anna 10, Bram 14, Cas -2, Dewi 12'), findsOneWidget);
  });

  testWidgets('fits 2 to 10 players with long names on a small phone', (
    tester,
  ) async {
    for (var count = 2; count <= 10; count++) {
      final players = [
        for (var i = 0; i < count; i++) 'Wilhelmina-$i van der Berg',
      ];
      for (final finished in [false, true]) {
        final game = _game(
          [for (var round = 0; round < 12; round++) List.filled(count, -26)],
          players: players,
          finished: finished,
        );
        for (final at in ['/', '/games', '/bridge/b']) {
          await open(tester, at: at, game: game, size: const Size(320, 480));
          expect(tester.takeException(), isNull, reason: '$count $at');
        }
      }
    }
  });
}

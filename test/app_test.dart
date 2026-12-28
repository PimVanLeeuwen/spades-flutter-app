import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/games/game_store.dart';
import 'package:spades/games/saved_games.dart';
import 'package:spades/main.dart';
import 'package:spades/spades/spades_game.dart';
import 'package:spades/spades/spades_hand.dart';
import 'package:spades/widget/spades_win_card.dart';

import 'games/memory_store.dart';

const _names = ['Anna', 'Bram', 'Cas', 'Dewi'];

SpadesHand _hand((int, int) first, (int, int) second, int tricks) => SpadesHand(
  firstTeam: TeamHand(
    firstBid: PlayerBid(first.$1),
    secondBid: PlayerBid(first.$2),
  ),
  secondTeam: TeamHand(
    firstBid: PlayerBid(second.$1),
    secondBid: PlayerBid(second.$2),
  ),
).withTricksWon(team: 0, tricks: tricks);

SpadesGame _game({int hands = 0, SpadesHand openHand = const SpadesHand()}) =>
    SpadesGame(
      id: 'g',
      createdAt: DateTime(2026, 12, 28, 13, 5),
      updatedAt: DateTime(2026, 12, 28, 13, 5),
      players: _names,
      // 90 points for the first team and 40 for the second, every hand.
      hands: [for (var i = 0; i < hands; i++) _hand((5, 4), (3, 1), 9)],
      openHand: openHand,
    );

void main() {
  late MemoryStore memory;

  setUp(() => memory = MemoryStore());

  Future<void> open(
    WidgetTester tester, {
    String at = '/',
    SpadesGame? game,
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

  Future<SpadesGame> stored() async =>
      (await GameStore(memory).loadAll()).single as SpadesGame;

  Future<void> tapLabel(WidgetTester tester, String label, [int n = 1]) async {
    for (var i = 0; i < n; i++) {
      await tester.tap(find.bySemanticsLabel(label));
      await tester.pump();
    }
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

  group('home and history', () {
    testWidgets('without games there is nothing to continue', (tester) async {
      await open(tester);
      expect(find.text('Verder spelen'), findsNothing);
      expect(find.text('Nog geen spellen'), findsOneWidget);
      expect(find.text('Boeren Bridge'), findsOneWidget);
    });

    testWidgets('the whole app runs in Dutch', (tester) async {
      await open(tester);
      final context = tester.element(find.text('Nieuw spel'));
      expect(Localizations.localeOf(context), const Locale('nl'));
      expect(CupertinoLocalizations.of(context).pasteButtonLabel, 'Plakken');
    });

    testWidgets('starts a game and offers it again after a restart', (
      tester,
    ) async {
      await open(tester);
      await tapText(tester, 'Spades');
      for (final (index, name) in _names.indexed) {
        await tester.enterText(find.byType(CupertinoTextField).at(index), name);
      }
      await tapText(tester, 'Start spel');
      expect(find.text('Ronde 1'), findsOneWidget);
      expect((await stored()).players, _names);

      await tester.tap(find.byIcon(CupertinoIcons.back));
      await tester.pumpAndSettle();
      expect(find.text('Anna en Bram tegen Cas en Dewi'), findsOneWidget);

      await open(tester);
      expect(find.text('Spades, 0 rondes'), findsOneWidget);
      await tapText(tester, 'Spades');
      expect(find.text('Eerder gespeeld'), findsOneWidget);
      expect(find.text('Dewi'), findsOneWidget);
    });

    testWidgets('a won game is history, not something to continue', (
      tester,
    ) async {
      await open(tester, game: _game(hands: 6));
      expect(find.text('Verder spelen'), findsNothing);
      expect(find.text('1 spel'), findsOneWidget);
    });

    testWidgets('the history shows scores, winners and open games', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, at: '/games', game: _game(hands: 6));
      expect(find.text('Afgelopen'), findsOneWidget);
      expect(find.text('Nog bezig'), findsNothing);
      expect(find.text('540'), findsOneWidget);
      expect(find.text('240'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.suit_spade_fill), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Gewonnen')), findsOneWidget);

      await open(tester, at: '/games', game: _game(hands: 1));
      expect(find.text('Afgelopen'), findsNothing);
      expect(find.text('Nog bezig'), findsOneWidget);
      expect(find.text('90'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.suit_spade_fill), findsNothing);
      semantics.dispose();
    });

    testWidgets('a game can be deleted from the history', (tester) async {
      await open(tester, at: '/games', game: _game(hands: 1));
      expect(find.textContaining('Spades, 1 ronde, 28 dec 2026'), findsOne);
      await tester.tap(find.byIcon(CupertinoIcons.trash));
      await tester.pumpAndSettle();
      await tapText(tester, 'Annuleren');
      expect(memory.data, hasLength(1));
      await tester.tap(find.byIcon(CupertinoIcons.trash));
      await tester.pumpAndSettle();
      await tapText(tester, 'Verwijderen');
      expect(memory.data, isEmpty);
      expect(find.text('Nog geen spellen'), findsOneWidget);
    });

    testWidgets('unknown games and pages lead back to the start', (
      tester,
    ) async {
      for (final at in ['/spades/nope', '/bridge/nope', '/play/old-link']) {
        await open(tester, at: at);
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Naar het begin');
        expect(find.text('Nieuw spel'), findsOneWidget);
      }
    });
  });

  group('entering a hand', () {
    testWidgets('from empty to finished, and saved along the way', (
      tester,
    ) async {
      await open(tester, at: '/spades/g', game: _game());
      expect(find.text('Vul ieders bod in'), findsOneWidget);
      expect(enabled(tester, 'Ronde 1 afronden'), isFalse);

      await tapLabel(tester, 'Bod van Anna, meer', 3);
      await tapLabel(tester, 'Bod van Bram, meer', 5);
      await tapLabel(tester, 'Bod van Cas, meer', 4);
      await tapLabel(tester, 'Bod van Dewi, minder');
      expect(find.text('Vul de slagen in'), findsOneWidget);
      expect((await stored()).openHand.firstTeam.totalBid, 8);

      // The first tap starts at the bid and fills in the other team.
      await tapLabel(tester, 'Slagen van Anna en Bram, meer');
      expect((await stored()).openHand.firstTeam.tricksWon, 8);
      expect((await stored()).openHand.secondTeam.tricksWon, 5);

      expect(find.text('Nil gehaald of mislukt?'), findsOneWidget);
      expect(enabled(tester, 'Ronde 1 afronden'), isFalse);
      await tapText(tester, 'Mislukt');
      expect(find.text('+80'), findsOneWidget);
      expect(find.text('-59'), findsOneWidget);
      expect((await stored()).hands, isEmpty);

      await tapText(tester, 'Ronde 1 afronden');
      final game = await stored();
      expect(game.hands, hasLength(1));
      expect(game.results.single.$2.score, -59);
      expect(find.text('Ronde 2'), findsOneWidget);
      expect(find.text('1 overslag'), findsOneWidget);
    });

    testWidgets('filling in a hand keeps the button in place', (tester) async {
      // Wide, because the font in tests is, and lines should not wrap here.
      await open(
        tester,
        at: '/spades/g',
        game: _game(hands: 5),
        size: const Size(800, 812),
      );
      final button = find.text('Ronde 6 afronden');
      final before = tester.getCenter(button);
      for (final name in _names) {
        await tapLabel(tester, 'Bod van $name, meer', 2);
      }
      await tapLabel(tester, 'Slagen van Anna en Bram, meer');
      await tester.pumpAndSettle();
      expect(find.text('5 overslagen'), findsOneWidget);
      expect(enabled(tester, 'Ronde 6 afronden'), isTrue);
      expect(tester.getCenter(button), before);
    });

    testWidgets('after choosing a nil result the button is in view', (
      tester,
    ) async {
      await open(
        tester,
        at: '/spades/g',
        game: _game(hands: 5),
        size: const Size(375, 480),
      );
      await tapLabel(tester, 'Bod van Dewi, minder');
      await tester.pumpAndSettle();
      expect(find.text('Ronde 6 afronden').hitTestable(), findsNothing);
      await tapText(tester, 'Gehaald');
      expect(find.text('Ronde 6 afronden').hitTestable(), findsOneWidget);
    });

    testWidgets('an impossible nil cannot be finished', (tester) async {
      await open(
        tester,
        at: '/spades/g',
        game: _game(
          openHand: _hand((5, 0), (3, 4), 0).withBid(
            team: 0,
            player: 1,
            bid: const PlayerBid.nil(NilResult.failed),
          ),
        ),
      );
      expect(find.text('Nil past niet bij de slagen'), findsOneWidget);
      expect(enabled(tester, 'Ronde 1 afronden'), isFalse);
      await tapText(tester, 'Gehaald');
      expect(enabled(tester, 'Ronde 1 afronden'), isTrue);
    });

    testWidgets('fast taps without a new frame all count', (tester) async {
      await open(tester, at: '/spades/g', game: _game());
      final plus = tester.getCenter(
        find.bySemanticsLabel('Bod van Anna, meer'),
      );
      for (var i = 0; i < 4; i++) {
        await tester.tapAt(plus);
      }
      await tester.pumpAndSettle();
      expect((await stored()).openHand.firstTeam.firstBid, const PlayerBid(4));
    });

    testWidgets('finishing twice by a double tap adds one hand', (
      tester,
    ) async {
      await open(
        tester,
        at: '/spades/g',
        game: _game(openHand: _hand((5, 4), (3, 1), 9)),
      );
      final button = tester.getCenter(find.text('Ronde 1 afronden'));
      await tester.tapAt(button);
      await tester.tapAt(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect((await stored()).hands, hasLength(1));
    });

    testWidgets('a failed save is shown and can be tried again', (
      tester,
    ) async {
      await open(tester, at: '/spades/g', game: _game());
      memory.failWrites = true;
      await tapLabel(tester, 'Bod van Anna, meer');
      await tester.pumpAndSettle();
      final message = find.textContaining('Opslaan is niet gelukt');
      expect(message, findsOneWidget);

      memory.failWrites = false;
      await tester.tap(message);
      await tester.pumpAndSettle();
      expect(message, findsNothing);
      expect((await stored()).openHand.firstTeam.firstBid, const PlayerBid(1));
    });
  });

  group('winning and correcting', () {
    testWidgets('a win ends the game', (tester) async {
      await open(
        tester,
        at: '/spades/g',
        game: _game(hands: 5, openHand: _hand((5, 4), (3, 1), 9)),
      );
      expect(find.textContaining('winnen'), findsNothing);
      await tapText(tester, 'Ronde 6 afronden');
      expect(find.text('Anna en Bram winnen').hitTestable(), findsOneWidget);
      expect(find.text('540 tegen 240 na 6 rondes'), findsOneWidget);
      expect(find.text('Ronde 7'), findsNothing);
    });

    testWidgets('a correction can decide the game and shows the result', (
      tester,
    ) async {
      // The failed first hand keeps the first team below 500.
      final game = _game(hands: 6)
          .withCorrectedHand(0, _hand((5, 4), (3, 1), 8));
      await open(
        tester,
        at: '/spades/g',
        game: game,
        size: const Size(375, 480),
      );
      expect(find.byType(SpadesWinCard), findsNothing);
      await tester.ensureVisible(find.text('Ronde 1'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Ronde 1');
      await tester.tap(
        find.bySemanticsLabel('Slagen van Anna en Bram, meer').first,
      );
      await tester.pump();
      await tapText(tester, 'Wijziging opslaan');
      expect((await stored()).winner, 0);
      expect(find.text('Anna en Bram winnen').hitTestable(), findsOneWidget);
    });

    testWidgets('the second team wins with its own score first', (
      tester,
    ) async {
      final game = SpadesGame(
        id: 'g',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        players: _names,
        hands: [for (var i = 0; i < 6; i++) _hand((3, 1), (5, 4), 4)],
      );
      await open(tester, at: '/spades/g', game: game);
      expect(find.text('Cas en Dewi winnen'), findsOneWidget);
      expect(find.text('540 tegen 240 na 6 rondes'), findsOneWidget);
    });

    testWidgets('a correction can undo the win', (tester) async {
      await open(tester, at: '/spades/g', game: _game(hands: 6));
      await tapText(tester, 'Ronde 1');
      await tapLabel(tester, 'Slagen van Anna en Bram, minder');
      expect(find.text('-90'), findsOneWidget);
      expect((await stored()).winner, 0, reason: 'not saved yet');

      await tapText(tester, 'Wijziging opslaan');
      expect((await stored()).winner, isNull);
      expect(find.textContaining('winnen'), findsNothing);
      expect(find.text('Ronde 7'), findsOneWidget);
    });

    testWidgets('a correction can be cancelled', (tester) async {
      await open(tester, at: '/spades/g', game: _game(hands: 2));
      await tapText(tester, 'Ronde 1');
      final before = memory.data.toString();
      await tester.tap(
        find.bySemanticsLabel('Slagen van Anna en Bram, minder').first,
      );
      await tester.pump();
      await tapText(tester, 'Annuleren');
      expect(memory.data.toString(), before);
      expect(find.text('Wijziging opslaan'), findsNothing);
    });

    testWidgets('a hand can be deleted after a question', (tester) async {
      await open(tester, at: '/spades/g', game: _game(hands: 2));
      await tapText(tester, 'Ronde 2');
      await tapText(tester, 'Ronde verwijderen');
      await tapText(tester, 'Verwijderen');
      expect((await stored()).hands, hasLength(1));
      expect(find.text('Wijziging opslaan'), findsNothing);
    });
  });

  testWidgets('opens at the current hand in a long game', (tester) async {
    final game = SpadesGame(
      id: 'g',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      players: _names,
      // Both teams stay close to 0, so the game goes on.
      hands: [
        for (var i = 0; i < 24; i++) _hand((3, 4), (3, 4), i.isEven ? 7 : 6),
      ],
    );
    await open(tester, at: '/spades/g', game: game);
    expect(find.text('Ronde 25 afronden').hitTestable(), findsOneWidget);
    expect(find.text('Anna en Bram').hitTestable(), findsOneWidget);
  });

  testWidgets('fits a very small phone with long names', (tester) async {
    final game = SpadesGame(
      id: 'g',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      players: [for (final name in _names) '$name-Wilhelmina van der Berg'],
      hands: [_hand((5, 4), (3, 1), 9)],
      openHand: const SpadesHand(
        firstTeam: TeamHand(firstBid: PlayerBid.nil()),
        secondTeam: TeamHand(secondBid: PlayerBid.nil(NilResult.made)),
      ),
    );
    final won = SpadesGame(
      id: 'g',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      players: game.players,
      hands: [for (var i = 0; i < 6; i++) _hand((5, 4), (3, 1), 9)],
    );
    for (final game in [game, won]) {
      for (final at in ['/', '/games', '/spades/g']) {
        await open(tester, at: at, game: game, size: const Size(320, 480));
        expect(tester.takeException(), isNull, reason: at);
      }
    }
  });
}

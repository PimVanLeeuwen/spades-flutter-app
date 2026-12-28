import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:spades/game_repository.dart';
import 'package:spades/main.dart';
import 'package:spades/models.dart';
import 'package:spades/screens/home_screen.dart';
import 'package:spades/state.dart';

class _MemoryRepository implements GameRepository {
  final games = <Game>[];

  @override
  List<Game> listGames() => games.reversed.toList();

  @override
  Future<void> upsertGame(Game game) async => games.add(game);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _MemoryRepository repository;

  Future<void> openHome(WidgetTester tester, {Size? size}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size ?? const Size(375, 700);
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        GoRoute(path: '/play/:id', builder: (_, _) => const Text('PLAY')),
        GoRoute(path: '/games', builder: (_, _) => const Text('GAMES')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repoProvider.overrideWithValue(repository)],
        child: CupertinoApp.router(routerConfig: router),
      ),
    );
  }

  Future<void> startGame(WidgetTester tester, List<String> names) async {
    await tester.tap(find.text('Spades'));
    await tester.pumpAndSettle();
    for (final (index, name) in names.indexed) {
      await tester.enterText(find.byType(CupertinoTextField).at(index), name);
    }
    await tester.tap(find.text('Start spel'));
    await tester.pumpAndSettle();
  }

  setUp(() => repository = _MemoryRepository());

  testWidgets('without games there is nothing to continue', (tester) async {
    await openHome(tester);
    expect(find.text('Verder spelen'), findsNothing);
    expect(find.text('Nog geen spellen'), findsOneWidget);
    expect(find.text('Binnenkort'), findsOneWidget);
  });

  testWidgets('starts a game with partners in the same team', (tester) async {
    await openHome(tester);
    await startGame(tester, ['Anna', 'Bram', 'Cas', 'Dewi']);
    expect(find.text('PLAY'), findsOneWidget);
    expect(
      [for (final team in repository.games.single.teams) team.name],
      ['Anna/Bram', 'Cas/Dewi'],
    );
  });

  testWidgets('offers the last game and its players again', (tester) async {
    await openHome(tester);
    await startGame(tester, ['Anna', 'Bram', 'Cas', 'Dewi']);
    await openHome(tester);
    await tester.pumpAndSettle();
    expect(find.text('Anna en Bram tegen Cas en Dewi'), findsOneWidget);
    expect(find.text('Spades, 0 rondes'), findsOneWidget);
    expect(find.text('1 spel'), findsOneWidget);

    await tester.tap(find.text('Spades'));
    await tester.pumpAndSettle();
    expect(find.text('Eerder gespeeld'), findsOneWidget);
    expect(find.text('Dewi'), findsOneWidget);
  });

  testWidgets('fits a small phone and long names', (tester) async {
    await openHome(tester, size: const Size(320, 480));
    await startGame(tester, [
      for (var i = 0; i < 4; i++) 'Wilhelmina-Johanna $i',
    ]);
    await openHome(tester, size: const Size(320, 480));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the whole app runs in Dutch', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repoProvider.overrideWithValue(repository)],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Nieuw spel'));
    expect(Localizations.localeOf(context), const Locale('nl'));
    expect(CupertinoLocalizations.of(context).pasteButtonLabel, 'Plakken');
  });
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/widget/new_game_sheet.dart';

void main() {
  late Future<List<String>?> result;

  Future<void> open(
    WidgetTester tester,
    List<String> suggestions, {
    bool bridge = false,
  }) async {
    await tester.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (context) => CupertinoButton(
            onPressed: () => result = (bridge
                ? showNewBridgeSheet
                : showNewSpadesSheet)(context, suggestions: suggestions),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(int index) => find.byType(CupertinoTextField).at(index);

  testWidgets('missing names are pointed out and keep the form open', (
    tester,
  ) async {
    await open(tester, []);
    await tester.enterText(field(0), 'Anna');
    await tester.enterText(field(1), '   ');
    await tester.tap(find.text('Start spel'));
    await tester.pumpAndSettle();
    expect(find.text('Vul een naam in'), findsNWidgets(3));

    await tester.enterText(field(1), 'Bram');
    await tester.pump();
    expect(find.text('Vul een naam in'), findsNWidgets(2));
  });

  testWidgets('suggestions fill the fields one after the other', (
    tester,
  ) async {
    await open(tester, ['Anna', 'Bram', 'Cas', 'Dewi', 'Eva']);
    for (final name in ['Dewi', 'Anna', 'Eva', 'Bram']) {
      await tester.tap(find.widgetWithText(CupertinoButton, name));
      await tester.pumpAndSettle();
      final button = find.widgetWithText(CupertinoButton, name);
      expect(tester.widget<CupertinoButton>(button).onPressed, isNull);
    }
    await tester.tap(find.text('Start spel'));
    await tester.pumpAndSettle();
    expect(await result, ['Dewi', 'Anna', 'Eva', 'Bram']);
  });

  testWidgets('a double tap fills in one name, and only once', (tester) async {
    await open(tester, ['Anna', 'Bram']);
    // No new frame in between, like a fast double tap.
    final button = tester.getCenter(find.text('Anna'));
    await tester.tapAt(button);
    await tester.tapAt(button);
    await tester.pumpAndSettle();
    String text(int index) =>
        tester.widget<CupertinoTextField>(field(index)).controller!.text;
    expect([for (var i = 0; i < 4; i++) text(i)], ['Anna', '', '', '']);
  });

  testWidgets('a suggestion goes to the chosen field', (tester) async {
    await open(tester, ['Anna']);
    await tester.tap(field(2));
    await tester.pump();
    await tester.tap(find.text('Anna'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CupertinoTextField>(field(2)).controller!.text,
      'Anna',
    );
  });

  testWidgets('the keyboard moves through the fields and starts', (
    tester,
  ) async {
    await open(tester, []);
    for (final name in [' Anna ', 'Bram', 'Cas', 'Dewi']) {
      tester.testTextInput.enterText(name);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
    }
    expect(await result, ['Anna', 'Bram', 'Cas', 'Dewi']);
  });

  testWidgets('closing gives no names', (tester) async {
    await open(tester, []);
    await tester.tap(find.byIcon(CupertinoIcons.xmark));
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });

  group('Boeren Bridge', () {
    testWidgets('two players are enough, empty fields are skipped', (
      tester,
    ) async {
      await open(tester, [], bridge: true);
      await tester.enterText(field(1), 'Anna');
      await tester.tap(find.text('Start spel'));
      await tester.pumpAndSettle();
      expect(find.text('Vul een naam in'), findsOneWidget);

      await tester.enterText(field(3), 'Bram');
      await tester.tap(find.text('Start spel'));
      await tester.pumpAndSettle();
      expect(await result, ['Anna', 'Bram']);
    });

    testWidgets('fields are added until there are ten', (tester) async {
      final names = [for (var i = 0; i < 12; i++) 'Naam$i'];
      await open(tester, names, bridge: true);
      expect(find.byType(CupertinoTextField), findsNWidgets(4));
      for (final name in names) {
        final chip = find.widgetWithText(CupertinoButton, name);
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }
      expect(find.byType(CupertinoTextField), findsNWidgets(10));
      await tester.tap(find.text('Start spel'));
      await tester.pumpAndSettle();
      expect(await result, names.take(10));
    });

    testWidgets('done on an empty field starts with enough players', (
      tester,
    ) async {
      await open(tester, [], bridge: true);
      for (final name in ['Anna', 'Bram', 'Cas', '']) {
        tester.testTextInput.enterText(name);
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
      }
      expect(await result, ['Anna', 'Bram', 'Cas']);
    });
  });
}

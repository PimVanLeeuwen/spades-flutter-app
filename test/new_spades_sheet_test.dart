import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/widget/new_spades_sheet.dart';

void main() {
  late Future<List<String>?> result;

  Future<void> open(WidgetTester tester, List<String> suggestions) async {
    await tester.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (context) => CupertinoButton(
            onPressed: () =>
                result = showNewSpadesSheet(context, suggestions: suggestions),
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
}

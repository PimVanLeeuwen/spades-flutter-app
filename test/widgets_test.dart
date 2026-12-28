import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/games/recent_players.dart';
import 'package:spades/widget/app_page.dart';
import 'package:spades/widget/compact_stepper.dart';

void main() {
  test('recent players are unique, in order and limited', () {
    final games = [
      ['Anna', 'Bram'],
      ['anna ', 'Cas', ' '],
      ['Dewi'],
    ];
    expect(recentPlayers(games), ['Anna', 'Bram', 'Cas', 'Dewi']);
    expect(recentPlayers(games, max: 2), ['Anna', 'Bram']);
  });

  for (final direction in Axis.values) {
    testWidgets('$direction stepper reports taps and can be limited', (
      tester,
    ) async {
      final taps = <String>[];
      Widget build({required bool atMinimum}) => CupertinoApp(
        home: Center(
          child: SizedBox(
            width: direction == Axis.vertical ? 60 : 160,
            child: CompactStepper(
              value: 'Nil',
              label: 'Bod van Anna',
              direction: direction,
              onMinus: atMinimum ? null : () => taps.add('-'),
              onPlus: () => taps.add('+'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(build(atMinimum: false));
      await tester.tap(find.bySemanticsLabel('Bod van Anna, meer'));
      await tester.tap(find.bySemanticsLabel('Bod van Anna, minder'));
      expect(taps, ['+', '-']);
      expect(find.text('Nil'), findsOneWidget);

      await tester.pumpWidget(build(atMinimum: true));
      await tester.tap(find.bySemanticsLabel('Bod van Anna, minder'));
      expect(taps, ['+', '-']);
    });
  }

  testWidgets('a page stays narrow on a wide screen', (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: AppPage(
          title: 'Titel',
          children: [SizedBox(height: 10, key: Key('x'))],
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('x'))).width, AppPage.maxWidth);
    expect(find.byIcon(CupertinoIcons.back), findsNothing);
  });
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/colors.dart';
import 'package:spades/widget/score_lines.dart';

void main() {
  const lines = [
    ScoreLine(color: AppColors.teamA, scores: [90, 180, 540], isWinner: true),
    ScoreLine(color: AppColors.teamB, scores: [-40, 60, 20]),
  ];

  Future<void> show(
    WidgetTester tester,
    List<ScoreLine> lines, {
    bool still = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 300,
            child: ScoreLines(lines: lines, target: 500),
          ),
        ),
      ),
    ),
  );

  ScoreLinesPainter painter(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(ScoreLines),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter!
          as ScoreLinesPainter;

  group('firstPart', () {
    const points = [Offset.zero, Offset(10, 20), Offset(20, 0)];

    test('grows step by step', () {
      expect(firstPart(points, 0), [Offset.zero, Offset.zero]);
      expect(firstPart(points, 0.25), [Offset.zero, const Offset(5, 10)]);
      expect(firstPart(points, 0.75), [
        ...points.take(2),
        const Offset(15, 10),
      ]);
      expect(firstPart(points, 1), points);
    });

    test('a single point stays a point', () {
      expect(firstPart([Offset.zero], 0.5), [Offset.zero]);
    });
  });

  testWidgets('draws the lines first and the spade after them', (tester) async {
    await show(tester, lines);
    expect(painter(tester).drawing.value, 0);

    await tester.pump(const Duration(milliseconds: 350));
    expect(painter(tester).drawing.value, inExclusiveRange(0, 1));
    expect(painter(tester).spade.value, 0);

    await tester.pumpAndSettle();
    expect(painter(tester).drawing.value, 1);
    expect(painter(tester).spade.value, 1);
  });

  testWidgets('does not move when the device asks for less motion', (
    tester,
  ) async {
    await show(tester, lines, still: true);
    expect(painter(tester).drawing.value, 1);
    expect(painter(tester).spade.value, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a correction changes the lines without playing again', (
    tester,
  ) async {
    await show(tester, lines);
    await tester.pumpAndSettle();
    await show(tester, [lines.first]);
    expect(painter(tester).lines, hasLength(1));
    expect(painter(tester).drawing.value, 1);
  });

  testWidgets('paints flat, empty and far negative scores', (tester) async {
    for (final scores in [
      <int>[],
      [0],
      [-300, -900],
    ]) {
      await show(tester, [
        ScoreLine(color: AppColors.teamA, scores: scores, isWinner: true),
      ], still: true);
      expect(tester.takeException(), isNull, reason: '$scores');
    }
  });

  test('a long game never takes much longer to draw', () {
    expect(ScoreLines.drawingTime(1), const Duration(milliseconds: 700));
    expect(ScoreLines.drawingTime(9), const Duration(milliseconds: 1620));
    expect(ScoreLines.drawingTime(60), const Duration(seconds: 2));
  });
}

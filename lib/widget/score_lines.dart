import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';

/// The score of one team or player after every round.
@immutable
class ScoreLine {
  final Color color;

  /// Without the 0 everyone starts with.
  final List<int> scores;

  /// Drawn thicker, and ends in a spade.
  final bool isWinner;

  const ScoreLine({
    required this.color,
    required this.scores,
    this.isWinner = false,
  });
}

/// A chart in which all [lines] draw themselves round by round, until a spade
/// appears where the winner ends. It plays once, when it is first shown, and
/// not at all when the device asks for less motion.
class ScoreLines extends StatefulWidget {
  final List<ScoreLine> lines;

  /// Marked with a dashed line.
  final int? target;
  final double height;

  const ScoreLines({
    super.key,
    required this.lines,
    this.target,
    this.height = 120,
  });

  /// Longer games take longer, but nobody has to wait for the end.
  static Duration drawingTime(int rounds) =>
      Duration(milliseconds: (rounds * 180).clamp(700, 2000));

  static const spadeTime = Duration(milliseconds: 450);

  @override
  State<ScoreLines> createState() => _ScoreLinesState();
}

class _ScoreLinesState extends State<ScoreLines>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _drawing;
  late final Animation<double> _spade;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final rounds = widget.lines.fold(
      0,
      (most, line) => math.max(most, line.scores.length),
    );
    final drawingTime = ScoreLines.drawingTime(rounds);
    final total = drawingTime + ScoreLines.spadeTime;
    final split = drawingTime.inMilliseconds / total.inMilliseconds;
    _controller = AnimationController(vsync: this, duration: total);
    _drawing = CurvedAnimation(
      parent: _controller,
      curve: Interval(0, split, curve: Curves.easeInOut),
    );
    _spade = CurvedAnimation(
      parent: _controller,
      curve: Interval(split, 1, curve: Curves.easeOutBack),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _controller.value = 1;
    } else if (!_started) {
      _controller.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(double.infinity, widget.height),
        painter: ScoreLinesPainter(
          lines: widget.lines,
          target: widget.target,
          drawing: _drawing,
          spade: _spade,
          labelStyle: DefaultTextStyle.of(context).style.copyWith(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    ),
  );
}

class ScoreLinesPainter extends CustomPainter {
  static const _spadeSize = 26.0;

  final List<ScoreLine> lines;
  final int? target;

  /// How much of the lines is visible, from 0 to 1.
  final Animation<double> drawing;

  /// The size of the spade, from 0 to 1 with a little overshoot.
  final Animation<double> spade;
  final TextStyle labelStyle;

  ScoreLinesPainter({
    required this.lines,
    required this.target,
    required this.drawing,
    required this.spade,
    required this.labelStyle,
  }) : super(repaint: Listenable.merge([drawing, spade]));

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(
      2,
      _spadeSize / 2 + 2,
      size.width - _spadeSize / 2 - 2,
      size.height - 4,
    );
    final target = this.target;
    final all = [0, ?target, for (final line in lines) ...line.scores];
    final low = all.reduce(math.min);
    final high = math.max(all.reduce(math.max), low + 1);
    double yOf(int score) =>
        area.bottom - (score - low) / (high - low) * area.height;

    if (target != null) _paintTarget(canvas, area, target, yOf(target));

    // The winner comes last, so its line stays on top.
    final ordered = [
      ...lines.where((line) => !line.isWinner),
      ...lines.where((line) => line.isWinner),
    ];
    final ends = <(ScoreLine, Offset)>[];
    for (final line in ordered) {
      final scores = [0, ...line.scores];
      final step = area.width / math.max(scores.length - 1, 1);
      final visible = firstPart([
        for (final (index, score) in scores.indexed)
          Offset(area.left + index * step, yOf(score)),
      ], drawing.value);
      canvas.drawPath(
        Path()..addPolygon(visible, false),
        Paint()
          ..color = line.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = line.isWinner ? 3 : 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      ends.add((line, visible.last));
    }
    for (final (line, end) in ends) {
      canvas.drawCircle(
        end,
        line.isWinner ? 4 : 3,
        Paint()..color = line.color,
      );
      if (line.isWinner) _paintSpade(canvas, end, line.color);
    }
  }

  void _paintTarget(Canvas canvas, Rect area, int target, double y) {
    final label = TextPainter(
      text: TextSpan(text: '$target', style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(area.left, y - label.height / 2));
    final paint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var x = area.left + label.width + 6; x < area.right; x += 7) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 3, area.right), y),
        paint,
      );
    }
    label.dispose();
  }

  void _paintSpade(Canvas canvas, Offset center, Color color) {
    if (spade.value <= 0) return;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(_spadeSize / 100 * spade.value)
      ..translate(-50, -50)
      // An edge in the card's colour keeps it clear of the lines behind it.
      ..drawPath(
        _spadePath,
        Paint()
          ..color = AppColors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(_spadePath, Paint()..color = color)
      ..restore();
  }

  /// Drawn on a square of 100 by 100.
  static final _spadePath = Path()
    ..moveTo(50, 5)
    ..cubicTo(60, 25, 92, 42, 92, 64)
    ..cubicTo(92, 80, 78, 88, 66, 84)
    ..cubicTo(60, 82, 55, 78, 53, 73)
    ..cubicTo(54, 84, 58, 91, 65, 96)
    ..lineTo(35, 96)
    ..cubicTo(42, 91, 46, 84, 47, 73)
    ..cubicTo(45, 78, 40, 82, 34, 84)
    ..cubicTo(22, 88, 8, 80, 8, 64)
    ..cubicTo(8, 42, 40, 25, 50, 5)
    ..close();

  @override
  bool shouldRepaint(ScoreLinesPainter old) => true;
}

/// The first [part] (0 to 1) of a line, in which every step counts equally.
/// The last point lies on the way to the next one while a step is under way.
List<Offset> firstPart(List<Offset> points, double part) {
  final steps = part.clamp(0.0, 1.0) * (points.length - 1);
  final whole = steps.floor();
  return [
    ...points.take(whole + 1),
    if (whole < points.length - 1)
      Offset.lerp(points[whole], points[whole + 1], steps - whole)!,
  ];
}

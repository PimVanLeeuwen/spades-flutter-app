import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import 'app_card.dart';
import 'score_lines.dart';

/// The end of a game: how the scores went up and down, and who won.
class WinCard extends StatelessWidget {
  final List<ScoreLine> lines;

  /// Marked in the chart with a dashed line.
  final int? target;

  /// "Anna en Bram winnen".
  final String title;
  final String subtitle;

  const WinCard({
    super.key,
    required this.lines,
    required this.title,
    required this.subtitle,
    this.target,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        ScoreLines(target: target, lines: lines),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ],
    ),
  );
}

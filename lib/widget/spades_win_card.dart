import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../spades/spades_game.dart';
import '../spades/spades_rules.dart';
import 'app_card.dart';
import 'score_lines.dart';

/// The end of a game: how the scores went up and down, and who won.
class SpadesWinCard extends StatelessWidget {
  final SpadesGame game;
  final int winner;

  const SpadesWinCard({super.key, required this.game, required this.winner});

  @override
  Widget build(BuildContext context) {
    final results = game.results;
    final scores = [
      [for (final (team, _) in results) team.score],
      [for (final (_, team) in results) team.score],
    ];
    return AppCard(
      child: Column(
        children: [
          ScoreLines(
            target: targetScore,
            lines: [
              for (final (team, scores) in scores.indexed)
                ScoreLine(
                  color: teamColor(team),
                  scores: scores,
                  isWinner: team == winner,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${teamName(game, winner)} winnen',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${scores[winner].last} tegen ${scores[1 - winner].last} '
            'na ${rounds(results.length)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

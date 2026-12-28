import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../spades/spades_game.dart';
import '../spades/spades_rules.dart';
import 'score_lines.dart';
import 'win_card.dart';

/// The end of a game of Spades, with the line of both teams.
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
    return WinCard(
      target: targetScore,
      lines: [
        for (final (team, scores) in scores.indexed)
          ScoreLine(
            color: teamColor(team),
            scores: scores,
            isWinner: team == winner,
          ),
      ],
      title: winText(game.teamPlayers(winner)),
      subtitle:
          '${scores[winner].last} tegen ${scores[1 - winner].last} '
          'na ${rounds(results.length)}',
    );
  }
}

import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../spades/spades_game.dart';
import 'app_card.dart';

/// The score of both teams, and the winner once there is one.
class SpadesScoreHeader extends StatelessWidget {
  final SpadesGame game;

  const SpadesScoreHeader({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final winner = game.winner;
    final last = game.results.lastOrNull;
    return AppCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _team(0, last?.$1.score ?? 0, last?.$1.openBags ?? 0),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _team(1, last?.$2.score ?? 0, last?.$2.openBags ?? 0),
              ),
            ],
          ),
          if (winner != null) ...[
            const SizedBox(height: 10),
            Text(
              '${teamName(game, winner)} winnen na ${rounds(game.hands.length)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.success,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _team(int team, int score, int bags) {
    final alignment = team == 0
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.end;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          teamName(game, team),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: team == 0 ? TextAlign.start : TextAlign.end,
          style: TextStyle(
            color: team == 0 ? AppColors.teamA : AppColors.teamB,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          '$score',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          countOf(bags, 'overslag', 'overslagen'),
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

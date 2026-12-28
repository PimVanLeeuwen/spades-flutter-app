import 'package:cupertino_ui/cupertino_ui.dart';

import '../bridge/bridge_rules.dart';
import '../colors.dart';
import '../games/game_text.dart';
import 'app_card.dart';

/// Enters one round of Boeren Bridge: a row per player with -10, -2, +2 and
/// +10. Scores that look wrong get a hint, but nothing is refused.
class RoundEditor extends StatelessWidget {
  final int number;
  final List<String> players;
  final List<int> scores;
  final void Function(int player, int change) onChange;

  /// Shows a button to delete the round when set.
  final VoidCallback? onDelete;

  const RoundEditor({
    super.key,
    required this.number,
    required this.players,
    required this.scores,
    required this.onChange,
    this.onDelete,
  });

  bool get _isEmpty => scores.every((score) => score == 0);

  ScoreWarning? _warning(int player) =>
      _isEmpty ? null : scoreWarning(scores[player], players: scores.length);

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'Ronde $number',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _buildHint()),
            if (onDelete != null)
              CupertinoButton(
                padding: const EdgeInsets.only(left: 12),
                minimumSize: const Size(28, 28),
                onPressed: onDelete,
                child: const Icon(
                  CupertinoIcons.trash,
                  size: 16,
                  color: AppColors.textMuted,
                  semanticLabel: 'Ronde verwijderen',
                ),
              ),
          ],
        ),
        for (var player = 0; player < players.length; player++) ...[
          const SizedBox(height: 6),
          _buildPlayer(player),
        ],
      ],
    ),
  );

  /// One line that is always there, so the buttons never move.
  Widget _buildHint() {
    final hint = _isEmpty ? 'Vul de scores in' : _warningText();
    return Text(
      hint,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.end,
      style: TextStyle(
        color: _isEmpty ? AppColors.textSecondary : AppColors.warning,
        fontSize: 13,
      ),
    );
  }

  /// The first score that looks wrong. Players at 0 come last, as they are
  /// probably still to be filled in.
  String _warningText() {
    for (final (player, score) in scores.indexed) {
      final name = players[player];
      final text = switch (_warning(player)) {
        ScoreWarning.outOfReach when score > 0 =>
          '$name: normaal hoogstens ${signed(highestScore(scores.length))}',
        ScoreWarning.outOfReach =>
          '$name: normaal minstens ${signed(lowestScore(scores.length))}',
        ScoreWarning.odd => '$name: ${signed(score)} is oneven',
        ScoreWarning.unlikely when score != 0 =>
          '$name: ${signed(score)} is ongebruikelijk',
        _ => null,
      };
      if (text != null) return text;
    }
    final atZero = [
      for (final (player, score) in scores.indexed)
        if (score == 0) players[player],
    ];
    return switch (atZero.length) {
      0 => '',
      1 => '${atZero.single} staat nog op 0',
      final count => '$count spelers staan nog op 0',
    };
  }

  Widget _buildPlayer(int player) => Row(
    children: [
      Expanded(
        child: Text(
          players[player],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        ),
      ),
      const SizedBox(width: 6),
      _button(player, -10),
      const SizedBox(width: 4),
      _button(player, -2),
      SizedBox(
        width: 44,
        child: Text(
          signed(scores[player]),
          textAlign: TextAlign.center,
          maxLines: 1,
          softWrap: false,
          semanticsLabel: '${players[player]}: ${signed(scores[player])}',
          style: TextStyle(
            color: _isEmpty
                ? AppColors.textMuted
                : _warning(player) != null
                ? AppColors.warning
                : AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
      _button(player, 2),
      const SizedBox(width: 4),
      _button(player, 10),
    ],
  );

  Widget _button(int player, int change) => CupertinoButton(
    padding: EdgeInsets.zero,
    minimumSize: const Size(42, 38),
    color: AppColors.surfaceElevated,
    borderRadius: BorderRadius.circular(8),
    onPressed: () => onChange(player, change),
    child: Text(
      signed(change),
      semanticsLabel: '${players[player]}, ${signed(change)}',
      style: const TextStyle(
        color: AppColors.accent,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../bridge/bridge_game.dart';
import '../colors.dart';
import '../games/game_text.dart';
import '../widget/app_button.dart';
import '../widget/bridge_table.dart';
import '../widget/round_editor.dart';
import '../widget/score_lines.dart';
import '../widget/win_card.dart';
import 'game_screen_state.dart';

/// Keeps the score of one game of Boeren Bridge.
class BridgeScreen extends ConsumerStatefulWidget {
  final String gameId;

  const BridgeScreen({super.key, required this.gameId});

  @override
  ConsumerState<BridgeScreen> createState() => _BridgeScreenState();
}

class _BridgeScreenState extends GameScreenState<BridgeGame, BridgeScreen> {
  /// The earlier round that is being corrected, and its unsaved new scores.
  int? _editedIndex;
  List<int> _draft = const [];

  @override
  String get gameId => widget.gameId;

  @override
  String get title => 'Boeren Bridge';

  /// Adds a round once the last one has scores, so a double tap adds one.
  Future<void> _addRound() async {
    await change(
      (game) =>
          game.isFinished || !_canAddRound(game) ? game : game.withNewRound(),
    );
    scrollToEnd();
  }

  static bool _canAddRound(BridgeGame game) =>
      game.rounds.isEmpty || game.lastRoundHasScores;

  void _setFinished(bool finished) {
    // The last round turns from a row into the open round, or back.
    _stopEditing();
    change((game) => game.withFinished(finished));
    scrollToEnd();
  }

  void _startEditing(int index, List<int> scores) => setState(() {
    _editedIndex = index;
    _draft = scores;
  });

  void _stopEditing() => setState(() => _editedIndex = null);

  void _saveEdit(int index) {
    final corrected = _draft;
    _stopEditing();
    change((game) => game.withCorrectedRound(index, corrected));
  }

  Future<void> _deleteRound(int index) async {
    if (!await confirmDeleteRound(index)) return;
    _stopEditing();
    await change(
      (game) => index < game.rounds.length ? game.withoutRound(index) : game,
    );
  }

  @override
  Widget buildHeader(BridgeGame game) => BridgeScoreHeader(game: game);

  @override
  List<Widget> buildRounds(BridgeGame game) {
    final open = game.isFinished ? null : game.rounds.length - 1;
    return [
      for (final (index, scores) in game.rounds.indexed) ...[
        if (index == open)
          RoundEditor(
            number: index + 1,
            players: game.players,
            scores: scores,
            onChange: (player, points) => change(
              (game) => game.withScoreChange(
                round: index,
                player: player,
                change: points,
              ),
            ),
            onDelete: () => _deleteRound(index),
          )
        else if (index == _editedIndex)
          _buildEditedRound(game, index)
        else
          BridgeRoundRow(
            number: index + 1,
            scores: scores,
            onPressed: () => _startEditing(index, scores),
          ),
        const SizedBox(height: 6),
      ],
      if (game.isFinished) ..._buildResult(game) else ..._buildActions(game),
    ];
  }

  Widget _buildEditedRound(BridgeGame game, int index) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RoundEditor(
        number: index + 1,
        players: game.players,
        scores: _draft,
        onChange: (player, points) => setState(
          () => _draft = [..._draft]..[player] = _draft[player] + points,
        ),
      ),
      const SizedBox(height: 8),
      EditActions(
        onSave: () => _saveEdit(index),
        onCancel: _stopEditing,
        onDelete: () => _deleteRound(index),
      ),
    ],
  );

  List<Widget> _buildActions(BridgeGame game) => [
    const SizedBox(height: 2),
    AppButton(
      label: 'Ronde ${game.rounds.length + 1} toevoegen',
      onPressed: _canAddRound(game) ? _addRound : null,
    ),
    AppTextButton(
      label: 'Spel afronden',
      onPressed: game.canFinish ? () => _setFinished(true) : null,
    ),
  ];

  List<Widget> _buildResult(BridgeGame game) {
    final winners = game.winners;
    return [
      WinCard(
        lines: [
          for (final (player, totals) in game.runningTotals.indexed)
            ScoreLine(
              color: winners.contains(player)
                  ? AppColors.accent
                  : AppColors.textMuted.withValues(alpha: 0.6),
              scores: totals,
              isWinner: winners.contains(player),
            ),
        ],
        title: winText([for (final winner in winners) game.players[winner]]),
        subtitle:
            '${countOf(game.totals[winners.first], 'punt', 'punten')} '
            'na ${rounds(game.rounds.length)}',
      ),
      AppTextButton(
        label: 'Verder spelen',
        onPressed: () => _setFinished(false),
      ),
    ];
  }
}

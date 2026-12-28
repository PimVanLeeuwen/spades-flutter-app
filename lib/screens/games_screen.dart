import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../games/saved_game.dart';
import '../games/saved_games.dart';
import '../spades/spades_game.dart';
import '../widget/app_card.dart';
import '../widget/app_page.dart';

/// All saved games: open ones first, then the finished ones with their winner.
/// Both most recently changed first.
class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(savedGamesProvider).value ?? const [];
    List<Widget> section(String title, Iterable<SavedGame> games) => [
      if (games.isNotEmpty) SectionTitle(title),
      for (final game in games)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _GameRow(
            game: game,
            onDelete: () => _confirmDelete(context, ref, game),
          ),
        ),
    ];
    return AppPage(
      title: 'Eerdere spellen',
      onBack: () => context.canPop() ? context.pop() : context.go('/'),
      children: [
        if (games.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Text(
              'Nog geen spellen',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
          ),
        ...section('Nog bezig', games.where((game) => !game.isFinished)),
        ...section('Afgelopen', games.where((game) => game.isFinished)),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SavedGame game,
  ) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Spel verwijderen?'),
        content: Text('${gameTitle(game)}. Dit kan niet ongedaan worden.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuleren'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Verwijderen'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(savedGamesProvider.notifier).delete(game.id);
  }
}

class _GameRow extends StatelessWidget {
  final SavedGame game;
  final VoidCallback onDelete;

  const _GameRow({required this.game, required this.onDelete});

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
    onPressed: () => context.push(gameRoute(game)),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              switch (game) {
                final SpadesGame game => _SpadesResult(game: game),
                _ => Text(
                  gameTitle(game),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              },
              const SizedBox(height: 4),
              Text(
                '${gameSubtitle(game)}, ${dateText(game.updatedAt)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onDelete,
          child: const Icon(
            CupertinoIcons.trash,
            size: 18,
            color: AppColors.textMuted,
            semanticLabel: 'Verwijderen',
          ),
        ),
      ],
    ),
  );
}

/// Both teams with their score. The winner stands out and has a spade.
class _SpadesResult extends StatelessWidget {
  final SpadesGame game;

  const _SpadesResult({required this.game});

  @override
  Widget build(BuildContext context) {
    final winner = game.winner;
    final last = game.results.lastOrNull;
    return Column(
      children: [
        _team(0, last?.$1.score ?? 0, winner),
        const SizedBox(height: 2),
        _team(1, last?.$2.score ?? 0, winner),
      ],
    );
  }

  Widget _team(int team, int score, int? winner) {
    final style = TextStyle(
      color: winner == null || winner == team
          ? AppColors.textPrimary
          : AppColors.textSecondary,
      fontSize: 15,
      fontWeight: winner == team ? FontWeight.w600 : FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(child: Text(teamName(game, team), style: style)),
              if (winner == team)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Icon(
                    CupertinoIcons.suit_spade_fill,
                    size: 14,
                    color: teamColor(team),
                    semanticLabel: 'Gewonnen',
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text('$score', style: style),
      ],
    );
  }
}

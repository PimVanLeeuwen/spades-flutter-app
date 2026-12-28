import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../colors.dart';
import '../games/game_text.dart';
import '../games/saved_game.dart';
import '../games/saved_games.dart';
import '../widget/app_card.dart';
import '../widget/app_page.dart';

/// All saved games, most recently changed first.
class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(savedGamesProvider).value ?? const [];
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
        for (final game in games)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _GameRow(
              game: game,
              onDelete: () => _confirmDelete(context, ref, game),
            ),
          ),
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
              Text(
                gameTitle(game),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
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

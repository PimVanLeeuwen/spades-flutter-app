import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import 'nav_back_button.dart';

/// The frame of every screen: a title bar and a scrolling column that stays
/// narrow on wide screens.
class AppPage extends StatelessWidget {
  static const maxWidth = 520.0;

  final String title;

  /// Shows a back arrow when set.
  final VoidCallback? onBack;
  final Widget? trailing;
  final List<Widget> children;

  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        automaticBackgroundVisibility: false,
        backgroundColor: AppColors.background,
        border: null,
        leading: onBack == null ? null : NavBackButton(onPressed: onBack),
        middle: Text(title),
        trailing: trailing,
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = (constraints.maxWidth - maxWidth) / 2;
            return ListView(
              padding: EdgeInsets.symmetric(
                horizontal: side > 12 ? side : 12,
                vertical: 12,
              ),
              children: children,
            );
          },
        ),
      ),
    );
  }
}

/// A small heading above a group of cards.
class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

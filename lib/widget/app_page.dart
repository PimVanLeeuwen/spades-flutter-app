import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import 'nav_back_button.dart';

/// The frame of every screen: a title bar, an optional header that stays in
/// view, and a scrolling column that stays narrow on wide screens.
class AppPage extends StatelessWidget {
  static const maxWidth = 520.0;

  final String title;

  /// Shows a back arrow when set.
  final VoidCallback? onBack;

  /// Stays in place while the [children] scroll.
  final Widget? header;
  final ScrollController? controller;
  final List<Widget> children;

  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
    this.header,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;
    final header = this.header;
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        automaticBackgroundVisibility: false,
        backgroundColor: AppColors.background,
        border: null,
        leading: onBack == null ? null : NavBackButton(onPressed: onBack),
        middle: Text(title),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final space = (constraints.maxWidth - maxWidth) / 2;
            final side = space > 12 ? space : 12.0;
            return Column(
              children: [
                if (header != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 8, side, 0),
                    child: header,
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: controller,
                    padding: EdgeInsets.symmetric(
                      horizontal: side,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ],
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

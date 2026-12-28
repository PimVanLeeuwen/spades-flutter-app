import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';

/// A bordered surface. With [onPressed] the whole card is a button.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onPressed;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.secondary),
      ),
      child: child,
    );
    if (onPressed == null) return card;
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: card,
    );
  }
}

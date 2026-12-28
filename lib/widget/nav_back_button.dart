import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';

/// The back arrow of a navigation bar.
///
/// `CupertinoNavigationBarBackButton` draws its arrow as text. The release
/// build then does not see that the icon is used and drops it from the icon
/// font, which leaves the button invisible. An [Icon] is always kept.
class NavBackButton extends StatelessWidget {
  final VoidCallback onPressed;

  const NavBackButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => CupertinoButton(
    padding: EdgeInsets.zero,
    onPressed: onPressed,
    child: const Icon(
      CupertinoIcons.back,
      color: AppColors.accent,
      size: 28,
      semanticLabel: 'Back',
    ),
  );
}

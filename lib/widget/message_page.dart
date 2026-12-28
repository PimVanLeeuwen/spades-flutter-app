import 'package:cupertino_ui/cupertino_ui.dart';

import '../colors.dart';
import 'app_button.dart';
import 'app_page.dart';

/// A page with only a message and one way forward, for example when a link
/// points to a game that is gone.
class MessagePage extends StatelessWidget {
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  const MessagePage({
    super.key,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    children: [
      const SizedBox(height: 32),
      Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
      ),
      const SizedBox(height: 24),
      AppButton(label: buttonLabel, onPressed: onPressed),
    ],
  );
}

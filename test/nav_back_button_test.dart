import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spades/widget/nav_back_button.dart';

void main() {
  testWidgets('shows the arrow as an icon and reacts to a tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      CupertinoApp(
        home: Center(child: NavBackButton(onPressed: () => taps++)),
      ),
    );
    expect(find.byIcon(CupertinoIcons.back), findsOneWidget);
    await tester.tap(find.byType(NavBackButton));
    expect(taps, 1);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ios_launcher_pro/main.dart';

void main() {
  testWidgets('iOS Launcher Pro renders onboarding screen', (WidgetTester tester) async {
    await tester.pumpWidget(const IOSLauncherProApp());
    expect(find.byType(IOSLauncherProApp), findsOneWidget);
  });
}

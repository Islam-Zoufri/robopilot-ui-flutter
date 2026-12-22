import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:robopilot_ui/main.dart';
import 'package:robopilot_ui/state/robot_controller.dart';

void main() {
  testWidgets('L’accueil affiche les deux robots', (tester) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
    RoboPilotApp(controller: RobotController(), initialDark: false),);
    await tester.pumpAndSettle();

    expect(find.text('LIMO Mini'), findsOneWidget);
    expect(find.text('Rover Test'), findsOneWidget);
    expect(find.text('Piloter'), findsNWidgets(2));
  });
}

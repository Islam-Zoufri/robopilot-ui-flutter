import 'package:flutter_test/flutter_test.dart';
import 'package:robopilot_ui/state/robot_controller.dart';

// Les 5 tests obligatoires du cahier des charges, puis la validation.
void main() {
  late RobotController c;
  setUp(() => c = RobotController());

  test('1. R01 à 25 % puis Avancer', () {
    c.selectRobot('R01');
    c.setSpeed(25);
    c.move('Avancer');
    expect(c.lastCommand!.direction, 'Avancer');
    expect(c.lastCommand!.speed, 25);
    expect(c.history.length, 1);
  });

  test('2. STOP puis Gauche : aucune nouvelle ligne', () {
    c.stop();
    final before = c.history.length;
    expect(c.move('Gauche'), isFalse);
    expect(c.history.length, before);
  });

  test('3. R02 déconnecté : commandes indisponibles', () {
    c.selectRobot('R02');
    expect(c.canMove, isFalse);
    expect(c.move('Avancer'), isFalse);
  });

  test('4. Mode prudent : 80 % est ramené à 40 %', () {
    c.setSafeMode(true);
    c.setSpeed(80);
    expect(c.speed, 40);
  });

  test('5. Douze commandes : dix restent', () {
    for (var i = 0; i < 12; i++) {
      c.setSpeed(i);
      c.move('Avancer');
    }
    expect(c.history.length, 10);
    expect(c.history.first.speed, 11);
    expect(c.history.last.speed, 2);
  });

  test('Validation du nom', () {
    expect(RobotController.validateName(''), isNotNull);
    expect(RobotController.validateName('ab'), isNotNull);
    expect(RobotController.validateName('LIMO'), isNull);
  });
}

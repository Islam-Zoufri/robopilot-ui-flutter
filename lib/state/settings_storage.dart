import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'battery_log.dart';
import '../models/robot.dart';
import '../models/robot_command.dart';
import 'robot_controller.dart';

class SettingsStorage {
  static const _customRobotsKey = 'custom_robots';
  static const _darkModeKey = 'is_dark_mode';
  static const _historyKey = 'command_history';

  static Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }

  static Future<void> load(RobotController controller) async {
    final prefs = await SharedPreferences.getInstance();
    final rawCustom = prefs.getStringList(_customRobotsKey) ?? [];
    for (final item in rawCustom) {
      final robot = Robot.fromJson(jsonDecode(item) as Map<String, dynamic>);
      if (!controller.robots.any((r) => r.id == robot.id)) {
        // La batterie est simulée : elle n'est pas conservée entre deux
        // lancements (même règle que pour R01, R02 et l'historique).
        robot.battery = 100;
        controller.robots.add(robot);
      }
    }

    for (final robot in controller.robots) {
      robot.name = prefs.getString('${robot.id}.name') ?? robot.name;
      robot.speed = prefs.getInt('${robot.id}.speed') ?? robot.speed;
      robot.safeMode = prefs.getBool('${robot.id}.safe') ?? robot.safeMode;
      robot.broker = prefs.getString('${robot.id}.broker') ?? robot.broker;
      robot.port = prefs.getInt('${robot.id}.port') ?? robot.port;
      robot.topic = prefs.getString('${robot.id}.topic') ?? robot.topic;
    }

    final saved = prefs.getStringList(_historyKey) ?? [];
    controller.history
      ..clear()
      ..addAll(saved.take(RobotController.historyLimit).map((item) {
        final json = jsonDecode(item) as Map<String, dynamic>;
        return RobotCommand(
          robotId: json['robotId'] as String,
          direction: json['direction'] as String,
          speed: json['speed'] as int,
          timestamp: DateTime.parse(json['timestamp'] as String),
        );
      }));
    controller.onHistoryChanged = () => saveHistory(controller.history);
    
    await BatteryLog.start(controller);
    final selected = controller.selectedRobot;
    controller.safeMode = selected.safeMode;
    controller.speed =
        RobotController.limitSpeed(selected.speed, selected.safeMode);
  }

  static Future<void> saveHistory(List<RobotCommand> history) async {
    // Copie faite tout de suite, avant l'attente.
    final items = [
      for (final c in history)
        jsonEncode({
          'robotId': c.robotId,
          'direction': c.direction,
          'speed': c.speed,
          'timestamp': c.timestamp.toIso8601String(),
        }),
    ];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_historyKey, items);
  }

  static Future<void> save(Robot robot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${robot.id}.name', robot.name);
    await prefs.setInt('${robot.id}.speed', robot.speed);
    await prefs.setBool('${robot.id}.safe', robot.safeMode);
    await prefs.setString('${robot.id}.broker', robot.broker);
    await prefs.setInt('${robot.id}.port', robot.port);
    await prefs.setString('${robot.id}.topic', robot.topic);
  }

  static Future<void> saveCustomRobots(List<Robot> robots) async {
    final prefs = await SharedPreferences.getInstance();
    final custom = robots
        .where((r) => r.id != 'R01' && r.id != 'R02')
        .map((r) => jsonEncode(r.toJson()))
        .toList();
    await prefs.setStringList(_customRobotsKey, custom);
  }
  
  static Future<void> removeRobot(
    String id,
    List<Robot> remainingRobots,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$id.name');
    await prefs.remove('$id.speed');
    await prefs.remove('$id.safe');
    await prefs.remove('$id.broker');
    await prefs.remove('$id.port');
    await prefs.remove('$id.topic');
    await saveCustomRobots(remainingRobots);
  }
}
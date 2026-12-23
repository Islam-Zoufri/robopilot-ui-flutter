import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'robot_controller.dart';

/// Niveau de batterie de chaque robot, heure par heure, pour aujourd’hui.
class BatteryLog {
  static const _key = 'battery_log';
  static final Map<String, Map<int, int>> levels = {};
  static String _day = '';
  static Timer? _timer;

  static String get _today => DateTime.now().toIso8601String().substring(0, 10);

  static Future<void> start(RobotController controller) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      final json = jsonDecode(saved) as Map<String, dynamic>;
      if (json['day'] == _today) {
        _day = _today;
        (json['levels'] as Map<String, dynamic>).forEach((id, hours) {
          levels[id] = (hours as Map<String, dynamic>)
              .map((h, v) => MapEntry(int.parse(h), v as int));
        });
      }
    }
    record(controller);
    _timer?.cancel();
    _timer = Timer.periodic(
        const Duration(seconds: 30), (_) => record(controller));
  }

  static void record(RobotController controller) {
    if (_day != _today) {
      levels.clear();
      _day = _today;
    }
    final hour = DateTime.now().hour;
    for (final r in controller.robots) {
      levels.putIfAbsent(r.id, () => {})[hour] = r.battery;
    }
    _save();
  }

  static Future<void> _save() async {
    final data = jsonEncode({
      'day': _day,
      'levels': levels.map(
          (id, hours) => MapEntry(id, hours.map((h, v) => MapEntry('$h', v)))),
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, data);
  }
}
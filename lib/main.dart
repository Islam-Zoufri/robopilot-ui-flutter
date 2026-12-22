import 'package:flutter/material.dart';

import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/remote_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/statistics_screen.dart';
import 'state/robot_controller.dart';
import 'state/settings_storage.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = RobotController();
  await SettingsStorage.load(controller);
  final isDark = await SettingsStorage.loadDarkMode();
  runApp(RoboPilotApp(controller: controller, initialDark: isDark));
}

class RoboPilotApp extends StatefulWidget {
  const RoboPilotApp({
    super.key,
    required this.controller,
    required this.initialDark,
  });

  final RobotController controller;
  final bool initialDark;

  @override
  State<RoboPilotApp> createState() => _RoboPilotAppState();
}

class _RoboPilotAppState extends State<RoboPilotApp> {
  late bool _isDark = widget.initialDark;

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
    SettingsStorage.saveDarkMode(_isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoboPilot UI',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: MainShell(
        controller: widget.controller,
        isDark: _isDark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
    required this.isDark,
    required this.onToggleTheme,
  });

  final RobotController controller;
  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  RobotController get c => widget.controller;

  void _goTo(int tab) => setState(() => _tab = tab);

  Future<void> _drive(String robotId) async {
    setState(() => c.selectRobot(robotId));
    final tab = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => RemoteScreen(controller: c)),
    );
    if (mounted) setState(() => _tab = tab ?? _tab);
  }

  void _addRobot({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) {
    setState(() {
      final created = c.addRobot(
        name: name,
        startSpeed: startSpeed,
        safe: safe,
        broker: broker,
        port: port,
        topic: topic,
      );
      c.selectRobot(created.id);
    });
    SettingsStorage.saveCustomRobots(c.robots);
  }

  void _deleteRobot(String id) {
    setState(() => c.deleteRobot(id));
    SettingsStorage.removeRobot(id, c.robots);
  }

  @override
  Widget build(BuildContext context) {
    final screen = switch (_tab) {
      1 => HistoryScreen(controller: c, onClear: () => setState(c.clearHistory)),
      2 => SettingsScreen(controller: c, onBack: () => _goTo(0)),
      3 => StatisticsScreen(controller: c),
      _ => HomeScreen(
          controller: c,
          isDark: widget.isDark,
          onSelect: (id) => setState(() => c.selectRobot(id)),
          onDrive: _drive,
          onToggleTheme: widget.onToggleTheme,
          onToggleConnection: (id, isConnected) =>
              setState(() => c.setConnection(id, isConnected)),
          onAddRobot: _addRobot,
          onDeleteRobot: _deleteRobot,
        ),
    };

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _tab == 0 ? 960 : 720),
            child: screen,
          ),
        ),
      ),
      bottomNavigationBar: BottomBar(index: _tab, onTap: _goTo),
    );
  }
}
import 'package:flutter/material.dart';

import '../state/robot_controller.dart';
import '../state/settings_storage.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });

  final RobotController controller;
  final VoidCallback onBack;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _broker = TextEditingController();
  final _port = TextEditingController();
  final _topic = TextEditingController();

  late int _speed;
  late bool _safe;

  RobotController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void dispose() {
    _name.dispose();
    _broker.dispose();
    _port.dispose();
    _topic.dispose();
    super.dispose();
  }

  void _fill() {
    final robot = c.selectedRobot;
    _name.text = robot.name;
    _broker.text = robot.broker;
    _port.text = '${robot.port}';
    _topic.text = robot.topic;
    _speed = robot.speed;
    _safe = robot.safeMode;
  }

  void _persist(String message) {
    SettingsStorage.save(c.selectedRobot);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      c.saveSettings(
        name: _name.text,
        startSpeed: _speed,
        safe: _safe,
        broker: _broker.text,
        port: int.parse(_port.text.trim()),
        topic: _topic.text,
      );
      _fill();
    });
    _persist('Paramètres enregistrés');
  }

  void _reset() {
    setState(() {
      c.resetSettings();
      _fill();
    });
    _formKey.currentState!.validate();
    _persist('Réglages réinitialisés');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        ScreenHeader(
          title: 'Paramètres',
          onBack: widget.onBack,
        ),
        Expanded(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                TextFormField(
                  controller: _name,
                  validator: (v) => c.validateRobotName(
                    v,
                    excludeId: c.selectedRobotId,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Nom du robot (${c.selectedRobotId})',
                    suffixIcon: const Icon(Icons.edit_outlined, size: 20),
                    errorMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _broker,
                  validator: (v) =>
                      RobotController.validateNotEmpty(v, 'Broker MQTT'),
                  decoration: const InputDecoration(
                    labelText: 'Broker MQTT',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _port,
                  keyboardType: TextInputType.number,
                  validator: RobotController.validatePort,
                  decoration: const InputDecoration(
                    labelText: 'Port MQTT',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _topic,
                  validator: (v) =>
                      RobotController.validateNotEmpty(v, 'Topic MQTT'),
                  decoration: const InputDecoration(
                    labelText: 'Topic MQTT',
                  ),
                ),
                const SizedBox(height: 20),
                Panel(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Vitesse de départ',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$_speed %',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _speed.toDouble(),
                        max: 100,
                        onChanged: (v) => setState(() {
                          _speed = RobotController.limitSpeed(v.round(), _safe);
                        }),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '0 %',
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '100 %',
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.shield_outlined,
                          color: scheme.primary,
                        ),
                        title: const Text(
                          'Mode prudent',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: const Text('Limite la vitesse à 40 %'),
                        value: _safe,
                        onChanged: (v) => setState(() {
                          _safe = v;
                          _speed = RobotController.limitSpeed(_speed, v);
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Enregistrer'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _reset,
                  child: const Text('Réinitialiser'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
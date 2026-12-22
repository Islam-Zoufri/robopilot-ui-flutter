import 'package:flutter/material.dart';

import '../models/robot.dart';
import '../state/robot_controller.dart';
import '../theme.dart';
import '../widgets/robot_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.isDark,
    required this.onSelect,
    required this.onDrive,
    required this.onToggleTheme,
    required this.onToggleConnection,
    required this.onAddRobot,
    required this.onDeleteRobot,
  });

  final RobotController controller;
  final bool isDark;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onDrive;
  final VoidCallback onToggleTheme;
  final void Function(String id, bool isConnected) onToggleConnection;
  final void Function({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) onAddRobot;
  final ValueChanged<String> onDeleteRobot;

  Future<void> _showAddSheet(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nextId = controller.nextRobotId();
    final nameCtrl = TextEditingController();
    final brokerCtrl = TextEditingController(text: Robot.defaultBroker);
    final portCtrl = TextEditingController(text: '${Robot.defaultPort}');
    final topicCtrl = TextEditingController(text: 'robopilot/$nextId/cmd');
    var speed = 30;
    var safe = true;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Nouveau robot ($nextId)',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: nameCtrl,
                    validator: controller.validateRobotName,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: const InputDecoration(
                      labelText: 'Nom du robot',
                      errorMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: brokerCtrl,
                    validator: (v) =>
                        RobotController.validateNotEmpty(v, 'Broker MQTT'),
                    decoration: const InputDecoration(labelText: 'Broker MQTT'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: portCtrl,
                    keyboardType: TextInputType.number,
                    validator: RobotController.validatePort,
                    decoration: const InputDecoration(labelText: 'Port MQTT'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: topicCtrl,
                    validator: (v) =>
                        RobotController.validateNotEmpty(v, 'Topic MQTT'),
                    decoration: const InputDecoration(labelText: 'Topic MQTT'),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Vitesse de départ',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '$speed %',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  Slider(
                    value: speed.toDouble(),
                    max: 100,
                    onChanged: (v) => setSheetState(
                      () => speed = RobotController.limitSpeed(v.round(), safe),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mode prudent (max 40 %)'),
                    value: safe,
                    onChanged: (v) => setSheetState(() {
                      safe = v;
                      speed = RobotController.limitSpeed(speed, v);
                    }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            onAddRobot(
                              name: nameCtrl.text,
                              startSpeed: speed,
                              safe: safe,
                              broker: brokerCtrl.text,
                              port: int.parse(portCtrl.text.trim()),
                              topic: topicCtrl.text,
                            );
                            Navigator.pop(context);
                          },
                          child: const Text('Créer'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Robot robot) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer ${robot.name} ?'),
        content: Text(
          'Le robot ${robot.id} et son historique de commandes seront supprimés.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) onDeleteRobot(robot.id);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        Row(
          children: [
            Image.asset('assets/images/logo.png', width: 52, height: 52),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'RoboPilot UI',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Télécommande de robot mobile',
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: isDark ? 'Mode clair' : 'Mode sombre',
              onPressed: onToggleTheme,
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Mes robots',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _showAddSheet(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Ajouter'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final cards = [
              for (final robot in controller.robots)
                RobotCard(
                  robot: robot,
                  selected: robot.id == controller.selectedRobotId,
                  onSelect: () => onSelect(robot.id),
                  onDrive: () => onDrive(robot.id),
                  onToggleConnection: (value) =>
                      onToggleConnection(robot.id, value),
                  onDelete: controller.canDelete(robot.id)
                      ? () => _confirmDelete(context, robot)
                      : null,
                ),
            ];
            if (constraints.maxWidth >= 700) {
              final itemWidth = (constraints.maxWidth - 14) / 2;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final card in cards)
                    SizedBox(width: itemWidth, child: card),
                ],
              );
            }
            return Column(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(height: 14),
                  cards[i],
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
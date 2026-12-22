import 'package:flutter/material.dart';

import '../state/robot_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/history.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
    required this.onClear,
  });

  final RobotController controller;
  final VoidCallback onClear;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String selectedRobotId = 'ALL';

  RobotController get controller => widget.controller;

  Future<void> _clear(BuildContext context) async {
    if (await confirmClearHistory(context)) {
      widget.onClear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeFilter = selectedRobotId == 'ALL' ||
            controller.robots.any((r) => r.id == selectedRobotId)
        ? selectedRobotId
        : 'ALL';

    final filteredHistory = controller.history
        .where(
          (command) =>
              activeFilter == 'ALL' || command.robotId == activeFilter,
        )
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final allHistoryEmpty = controller.history.isEmpty;

    return Column(
      children: [
        ScreenHeader(
          title: 'Historique',
          trailing: allHistoryEmpty
              ? null
              : IconButton(
                  tooltip: 'Supprimer tout l’historique',
                  onPressed: () => _clear(context),
                  icon: Icon(Icons.delete_outline, color: scheme.error),
                ),
        ),
        Expanded(
          child: allHistoryEmpty
              ? _emptyState(scheme)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  children: [
                    DropdownButtonFormField<String>(
                      value: activeFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.smart_toy_outlined),
                        labelText: 'Filtrer par robot',
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: 'ALL',
                          child: Text('Tous les robots'),
                        ),
                        for (final robot in controller.robots)
                          DropdownMenuItem<String>(
                            value: robot.id,
                            child: Text(
                              '${robot.name} (${robot.id})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => selectedRobotId = value);
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Commandes enregistrées',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${filteredHistory.length} commande(s)',
                            style: TextStyle(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (filteredHistory.isEmpty)
                      _noFilteredCommands(scheme)
                    else
                      Panel(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < filteredHistory.length; i++) ...[
                              if (i > 0) const Divider(indent: 62),
                              HistoryTile(
                                command: filteredHistory[i],
                                robotName: controller
                                    .robotById(filteredHistory[i].robotId)
                                    .name,
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('clear-history'),
              onPressed: allHistoryEmpty ? null : () => _clear(context),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Supprimer tout l’historique'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                side: BorderSide(
                  color: allHistoryEmpty
                      ? scheme.outlineVariant
                      : AppColors.red.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _noFilteredCommands(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 56,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          const Text(
            'Aucune commande pour ce robot',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Sélectionne un autre robot pour consulter son historique.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(ColorScheme scheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 64,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            const Text(
              'Aucune commande pour le moment',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              'Les commandes des robots apparaîtront ici.',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
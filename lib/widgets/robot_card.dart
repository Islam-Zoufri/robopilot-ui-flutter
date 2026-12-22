import 'package:flutter/material.dart';

import '../models/robot.dart';
import '../state/robot_controller.dart';
import '../theme.dart';
import 'common.dart';

class RobotCard extends StatelessWidget {
  const RobotCard({
    super.key,
    required this.robot,
    required this.selected,
    required this.onSelect,
    required this.onDrive,
    required this.onToggleConnection,
    this.onDelete,
  });

  final Robot robot;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onDrive;
  final ValueChanged<bool> onToggleConnection;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final low = robot.battery <= RobotController.lowBattery;
    final statusColor = robot.isConnected ? AppColors.green : AppColors.red;

    return GestureDetector(
      onTap: onSelect,
      child: Panel(
        padding: const EdgeInsets.all(14),
        color: selected
            ? scheme.primaryContainer.withValues(alpha: 0.28)
            : scheme.surfaceContainerLow,
        borderColor: selected ? scheme.primary : scheme.outlineVariant,
        glow: selected,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Image.asset(
                    robotImage(robot.id),
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              robot.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (onDelete != null) ...[
                            IconButton(
                              tooltip: 'Supprimer ce robot',
                              onPressed: onDelete,
                              icon: Icon(
                                Icons.delete_outline,
                                color: scheme.error,
                                size: 20,
                              ),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (selected)
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: scheme.primary,
                              child: Icon(
                                Icons.check,
                                size: 15,
                                color: scheme.onPrimary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        robot.id,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
                        decoration: BoxDecoration(
                          color: robot.isConnected
                              ? AppColors.green.withValues(alpha: 0.12)
                              : scheme.surfaceContainerHighest
                                  .withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.circle, size: 9, color: statusColor),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                robot.isConnected ? 'Connecté' : 'Déconnecté',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: robot.isConnected
                                      ? AppColors.green
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 28,
                              child: Transform.scale(
                                scale: 0.78,
                                alignment: Alignment.centerRight,
                                child: Switch(
                                  value: robot.isConnected,
                                  onChanged: onToggleConnection,
                                  activeTrackColor: AppColors.green,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _metricChip(
                  context,
                  low ? Icons.battery_alert : Icons.battery_5_bar,
                  '${robot.battery} %',
                  iconColor: low ? AppColors.red : AppColors.green,
                ),
                _metricChip(
                  context,
                  Icons.speed_outlined,
                  'Vitesse : ${robot.speed} %',
                ),
                _metricChip(
                  context,
                  Icons.shield_outlined,
                  'Mode prudent : ${robot.safeMode ? 'Oui' : 'Non'}',
                ),
                _metricChip(
                  context,
                  Icons.hub_outlined,
                  '${robot.broker}:${robot.port}',
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: selected
                  ? FilledButton(
                      onPressed: onDrive,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Piloter'),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
                    )
                  : OutlinedButton(
                      onPressed: onDrive,
                      child: const Text('Piloter'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricChip(
    BuildContext context,
    IconData icon,
    String text, {
    Color? iconColor,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: iconColor ?? scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
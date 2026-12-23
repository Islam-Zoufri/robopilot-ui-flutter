import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/robot_command.dart';
import '../state/battery_log.dart';
import '../state/robot_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';

const _dirs = ['Avancer', 'Reculer', 'Gauche', 'Droite'];
const _colors = [AppColors.cyan, AppColors.blue, AppColors.green, AppColors.amber];

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key, required this.controller});

  final RobotController controller;

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String _robot = 'ALL';

  ColorScheme get scheme => Theme.of(context).colorScheme;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    BatteryLog.record(controller);

    final selected =
        controller.robots.any((r) => r.id == _robot) ? _robot : 'ALL';
    final robots = controller.robots
        .where((r) => selected == 'ALL' || r.id == selected);
    final all = controller.history
        .where((c) => selected == 'ALL' || c.robotId == selected)
        .toList();
    final moves = all.where((c) => !c.isStop).toList();
    final prudent = moves.where((c) => c.speed <= 40).length;
    final today = DateUtils.dateOnly(DateTime.now());
    final days = [
      for (var i = 6; i >= 0; i--) DateUtils.addDaysToDate(today, -i),
    ];

    return Column(
      children: [
        ScreenHeader(
          title: 'Statistiques',
          trailing: PopupMenuButton<String>(
            tooltip: 'Filtrer par robot',
            icon: const Icon(Icons.tune_rounded),
            initialValue: selected,
            onSelected: (v) => setState(() => _robot = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'ALL', child: Text('Tous les robots')),
              for (final r in controller.robots)
                PopupMenuItem(value: r.id, child: Text(r.name)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _section(
                Icons.bar_chart_rounded,
                'Activité des 7 derniers jours',
                'Nombre de commandes envoyées chaque jour.',
                _bars([
                  for (final d in days)
                    (
                      '${d.day}/${d.month}',
                      all.where((c) => DateUtils.isSameDay(c.timestamp, d)).length,
                    ),
                ]),
              ),
              _section(
                Icons.explore_rounded,
                'Répartition des directions',
                'Les directions que vous utilisez le plus.',
                Row(children: [
                  _donut([for (final d in _dirs) _count(moves, d)], _colors,
                      '${moves.length}'),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(children: [
                      for (var i = 0; i < _dirs.length; i++)
                        _legend('${_dirs[i]} : ${_count(moves, _dirs[i])}', _colors[i]),
                    ]),
                  ),
                ]),
              ),
              _section(
                Icons.shield_outlined,
                'Conduite prudente',
                'Part des déplacements envoyés à 40 % ou moins.',
                Row(children: [
                  _donut(
                    [prudent, moves.length - prudent],
                    const [AppColors.green, AppColors.red],
                    moves.isEmpty ? '—' : '${(100 * prudent / moves.length).round()} %',
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(children: [
                      _legend('$prudent à 40 % ou moins', AppColors.green),
                      _legend('${moves.length - prudent} au-dessus de 40 %', AppColors.red),
                    ]),
                  ),
                ]),
              ),
              _section(
                Icons.equalizer_rounded,
                'Histogramme des vitesses (%)',
                'Nombre de déplacements par tranche de vitesse.',
                _bars([
                  for (final r in const [(0, 20), (21, 40), (41, 70), (71, 100)])
                    (
                      '${r.$1}–${r.$2}',
                      moves.where((c) => c.speed >= r.$1 && c.speed <= r.$2).length,
                    ),
                ]),
              ),
              _section(
                Icons.battery_charging_full_rounded,
                'Batterie sur 24 heures (simulée)',
                'Niveau heure par heure ; rouge à 20 % ou moins.',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final r in robots) ...[
                      Text('${r.name} · ${r.battery} %'),
                      const SizedBox(height: 8),
                      _battery(BatteryLog.levels[r.id] ?? const {}),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _count(List<RobotCommand> list, String d) =>
      list.where((c) => c.direction == d).length;

  List<BoxShadow> _shadow(Color color, double alpha) => [
        BoxShadow(
          color: color.withValues(alpha: alpha),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  Widget _section(IconData icon, String title, String description, Widget child) =>
      Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: _shadow(scheme.shadow, 0.10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(description,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            child,
          ],
        ),
      );

  Widget _legend(String text, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ]),
      );

  Widget _bars(List<(String, int)> data) {
    final top = math.max(1, data.map((e) => e.$2).reduce(math.max));
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final e in data)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${e.$2}', style: const TextStyle(fontSize: 12)),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    width: 18,
                    height: 4 + 88 * e.$2 / top,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      gradient: const LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [AppColors.blue, AppColors.cyan],
                      ),
                      boxShadow: _shadow(AppColors.cyan, 0.25),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(e.$1, style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _battery(Map<int, int> hours) => Column(
        children: [
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var h = 0; h < 24; h++)
                  Expanded(
                    child: Tooltip(
                      message: hours[h] == null
                          ? '$h h : aucune donnée'
                          : '$h h : ${hours[h]} %',
                      triggerMode: TooltipTriggerMode.tap,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        height: hours[h] == null ? 2 : 4 + 76 * hours[h]! / 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: hours[h] == null
                              ? scheme.outlineVariant
                              : hours[h]! <= 20
                                  ? AppColors.red
                                  : AppColors.green,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0 h'),
              Text('6 h'),
              Text('12 h'),
              Text('18 h'),
              Text('23 h'),
            ],
          ),
        ],
      );

  Widget _donut(List<int> values, List<Color> colors, String label) => SizedBox(
        width: 118,
        height: 118,
        child: CustomPaint(
          painter: _DonutPainter(values, colors, scheme.surfaceContainerHighest),
          child: Center(
            child: Text(label,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
        ),
      );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.values, this.colors, this.track);

  final List<int> values;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(7);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11;
    canvas.drawOval(rect, paint..color = track);
    final total = values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = 2 * math.pi * values[i] / total;
      canvas.drawArc(rect, start, sweep, false, paint..color = colors[i]);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) => true;
}
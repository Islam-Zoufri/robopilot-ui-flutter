import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/robot.dart';
import '../models/robot_command.dart';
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
  int _period = 0; // 0 : tout, 1 : aujourd’hui, 2 : 7 jours
  String _robot = 'ALL';

  ColorScheme get scheme => Theme.of(context).colorScheme;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final selected =
        controller.robots.any((r) => r.id == _robot) ? _robot : 'ALL';
    final today = DateUtils.dateOnly(DateTime.now());
    final start = DateUtils.addDaysToDate(today, _period == 1 ? 0 : -6);
    final robots = controller.robots
        .where((r) => selected == 'ALL' || r.id == selected)
        .toList();
    final all = controller.history
        .where((c) =>
            (selected == 'ALL' || c.robotId == selected) &&
            (_period == 0 || !c.timestamp.isBefore(start)))
        .toList();
    final moves = all.where((c) => !c.isStop).toList();

    return DefaultTabController(
      length: 3,
      child: Column(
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
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Tout')),
              ButtonSegment(value: 1, label: Text('Aujourd’hui')),
              ButtonSegment(value: 2, label: Text('7 jours')),
            ],
            selected: {_period},
            onSelectionChanged: (v) => setState(() => _period = v.first),
          ),
          const TabBar(tabs: [
            Tab(icon: Icon(Icons.dashboard_rounded), text: 'Aperçu'),
            Tab(icon: Icon(Icons.route_rounded), text: 'Conduite'),
            Tab(icon: Icon(Icons.smart_toy_rounded), text: 'Flotte'),
          ]),
          Expanded(
            child: TabBarView(
              children: [
                _overview(all, moves, today,
                    selected == 'ALL' ? 'Toute la flotte' : robots.first.name),
                _driving(moves),
                _fleet(robots, all),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ONGLETS

  Widget _overview(List<RobotCommand> all, List<RobotCommand> moves,
      DateTime today, String name) {
    var favorite = '—';
    var best = 0;
    for (final d in _dirs) {
      if (_count(moves, d) > best) {
        best = _count(moves, d);
        favorite = d;
      }
    }
    final last = all.isEmpty ? null : all.first;

    return _page([
      _hero(name, all.length, favorite),
      Row(children: [
        _metric('Déplacements', moves.length, Icons.navigation_rounded, AppColors.cyan),
        const SizedBox(width: 12),
        _metric('Arrêts', all.length - moves.length,
            Icons.stop_circle_outlined, AppColors.red),
      ]),
      const SizedBox(height: 12),
      if (_period != 1)
        _section(Icons.bar_chart_rounded, 'Activité des 7 derniers jours', _bars([
          for (var i = 6; i >= 0; i--)
            (
              '${DateUtils.addDaysToDate(today, -i).day}/${DateUtils.addDaysToDate(today, -i).month}',
              all.where((c) => DateUtils.isSameDay(
                  c.timestamp, DateUtils.addDaysToDate(today, -i))).length,
            ),
        ])),
      _section(Icons.schedule_rounded, 'Heures de pilotage', _heatmap(all)),
      _section(
        Icons.history_rounded,
        'Dernière activité',
        Text(last == null
            ? 'Aucune commande enregistrée.'
            : '${last.label} · ${last.timestamp.day}/${last.timestamp.month} à ${last.time}'),
      ),
    ]);
  }

  Widget _driving(List<RobotCommand> moves) {
    final prudent = moves.where((c) => c.speed <= 40).length;
    final average = moves.isEmpty
        ? 0
        : (moves.fold<int>(0, (s, c) => s + c.speed) / moves.length).round();
    final speeds =
        moves.take(20).map((c) => c.speed / 100).toList().reversed.toList();

    return _page([
      _section(Icons.explore_rounded, 'Répartition des directions', Row(children: [
        _donut([for (final d in _dirs) _count(moves, d)], _colors, '${moves.length}'),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < _dirs.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Icon(Icons.circle, size: 10, color: _colors[i]),
                    const SizedBox(width: 8),
                    Text('${_dirs[i]} : ${_count(moves, _dirs[i])}'),
                  ]),
                ),
            ],
          ),
        ),
      ])),
      _section(Icons.shield_outlined, 'Conduite prudente (≤ 40 %)', Row(children: [
        _donut(
          [prudent, moves.length - prudent],
          const [AppColors.green, AppColors.amber],
          moves.isEmpty ? '—' : '${(100 * prudent / moves.length).round()} %',
        ),
        const SizedBox(width: 18),
        Expanded(child: Text('$prudent sur ${moves.length} déplacements')),
      ])),
      _section(
        Icons.show_chart_rounded,
        'Vitesses récentes · moyenne $average %',
        speeds.isEmpty
            ? const Text('Pas encore de données de vitesse.')
            : SizedBox(
                height: 120,
                child: CustomPaint(painter: _LinePainter(speeds)),
              ),
      ),
      _section(Icons.equalizer_rounded, 'Histogramme des vitesses (%)', _bars([
        for (final r in const [(0, 20), (21, 40), (41, 70), (71, 100)])
          (
            '${r.$1}–${r.$2}',
            moves.where((c) => c.speed >= r.$1 && c.speed <= r.$2).length,
          ),
      ])),
    ]);
  }

  Widget _fleet(List<Robot> robots, List<RobotCommand> all) => _page([
        _section(Icons.battery_charging_full_rounded, 'Batteries (simulées)', Column(
          children: [
            for (final r in robots)
              ListTileTheme(
                contentPadding: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(children: [
                    _donut(
                      [r.battery, 100 - r.battery],
                      [
                        r.battery <= 20 ? AppColors.red : AppColors.green,
                        scheme.surfaceContainerHighest,
                      ],
                      '${r.battery} %',
                      size: 76,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(r.battery <= 20
                          ? '${r.name} · batterie faible'
                          : r.name),
                    ),
                  ]),
                ),
              ),
          ],
        )),
        _section(Icons.leaderboard_rounded, 'Commandes par robot', Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final r in robots) ...[
              Text('${r.name} : ${all.where((c) => c.robotId == r.id).length}'),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: all.isEmpty
                    ? 0
                    : all.where((c) => c.robotId == r.id).length / all.length,
                minHeight: 9,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 14),
            ],
          ],
        )),
      ]);

  // COMPOSANTS

  int _count(List<RobotCommand> list, String d) =>
      list.where((c) => c.direction == d).length;

  Widget _page(List<Widget> children) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: children,
      );

  List<BoxShadow> _shadow(Color color, double alpha) => [
        BoxShadow(
          color: color.withValues(alpha: alpha),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  BoxDecoration get _cardStyle => BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
        boxShadow: _shadow(scheme.shadow, 0.10),
      );

  Widget _section(IconData icon, String title, Widget child) =>
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 450),
        builder: (_, t, content) => Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: content),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: _cardStyle,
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
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      );

  Widget _hero(String name, int total, String favorite) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(colors: [AppColors.blue, AppColors.cyan]),
          boxShadow: _shadow(AppColors.cyan, 0.30),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white, fontSize: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name),
              Text('$total',
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900)),
              const Text('Commandes enregistrées'),
              const Divider(height: 22, color: Colors.white38),
              Text('Direction favorite : $favorite'),
            ],
          ),
        ),
      );

  Widget _metric(String label, int value, IconData icon, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardStyle,
          child: Column(children: [
            Icon(icon, color: color),
            Text('$value',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Text(label),
          ]),
        ),
      );

  Widget _bars(List<(String, int)> data) {
    final top = math.max(1, data.map((e) => e.$2).reduce(math.max));
    return SizedBox(
      height: 150,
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

  Widget _heatmap(List<RobotCommand> all) {
    final hours = [
      for (var h = 0; h < 24; h++) all.where((c) => c.timestamp.hour == h).length,
    ];
    final top = math.max(1, hours.reduce(math.max));
    return GridView.count(
      crossAxisCount: 6,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      childAspectRatio: 1.35,
      children: [
        for (var h = 0; h < 24; h++)
          Tooltip(
            message: '$h h : ${hours[h]} commande(s)',
            triggerMode: TooltipTriggerMode.tap,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Color.lerp(scheme.surfaceContainerHighest,
                    scheme.primaryContainer, hours[h] / top),
                border: Border.all(
                    color: hours[h] > 0 ? scheme.primary : Colors.transparent),
              ),
              child: Text('${h}h', style: const TextStyle(fontSize: 12)),
            ),
          ),
      ],
    );
  }

  Widget _donut(List<int> values, List<Color> colors, String label,
          {double size = 118}) =>
      SizedBox(
        width: size,
        height: size,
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

class _LinePainter extends CustomPainter {
  _LinePainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    double x(int i) => values.length == 1
        ? size.width / 2
        : 4 + (size.width - 8) * i / (values.length - 1);
    double y(int i) => 4 + (size.height - 8) * (1 - values[i]);
    final line = Path()..moveTo(x(0), y(0));
    for (var i = 1; i < values.length; i++) {
      line.lineTo(x(i), y(i));
    }
    final fill = Path.from(line)
      ..lineTo(x(values.length - 1), size.height)
      ..lineTo(x(0), size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = AppColors.cyan.withValues(alpha: 0.15));
    canvas.drawPath(
      line,
      Paint()
        ..color = AppColors.cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    for (var i = 0; i < values.length; i++) {
      canvas.drawCircle(Offset(x(i), y(i)), 3, Paint()..color = AppColors.cyan);
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) => true;
}
import 'package:flutter/material.dart';

import '../widgets/voice_button.dart';
import '../widgets/mission_panel.dart';
import '../state/robot_controller.dart';
import '../state/settings_storage.dart';
import '../theme.dart';
import '../widgets/command_icon.dart';
import '../widgets/common.dart';
import '../widgets/direction_pad.dart';

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({
    super.key,
    required this.controller,
  });

  final RobotController controller;

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  RobotController get c => widget.controller;
  bool _missionRunning = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomBar(
        index: 0,
        onTap: (i) => Navigator.pop(context, i),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                _header(),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      children: _content(constraints.maxWidth >= 700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final connected = c.selectedRobot.isConnected;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 6),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Retour',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              'Télécommande',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          FilledButton.icon(
            key: const Key('connection'),
            onPressed: () => setState(c.toggleConnection),
            icon: Icon(
              connected ? Icons.wifi_off_rounded : Icons.wifi_rounded,
              size: 16,
            ),
            label: Text(connected ? 'Déconnecter' : 'Connecter'),
            style: FilledButton.styleFrom(
              backgroundColor: connected
                  ? AppColors.red.withValues(alpha: 0.14)
                  : AppColors.green.withValues(alpha: 0.16),
              foregroundColor: connected ? AppColors.red : AppColors.green,
              elevation: 0,
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(bool wide) {
    if (!c.selectedRobot.isConnected) {
      return [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _disconnected(),
            ),
          ),
        ),
      ];
    }

    if (!wide) {
      return [
        ..._controls(),
        const SizedBox(height: 14),
        ..._log(),
      ];
    }

    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _controls(),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: _log(),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _controls() {
    final scheme = Theme.of(context).colorScheme;
    final robot = c.selectedRobot;
    final low = robot.battery <= RobotController.lowBattery;
    final empty = c.isBatteryEmpty;

    return [
      Text(
        '${robot.name} (${robot.id})',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Panel(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    empty
                        ? Icons.battery_0_bar
                        : low
                            ? Icons.battery_alert
                            : Icons.battery_5_bar,
                    color: low ? AppColors.red : AppColors.green,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Batterie',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          '${robot.battery} %',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Panel(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: scheme.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Mode prudent',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: 0.8,
                    alignment: Alignment.centerRight,
                    child: Switch(
                      value: c.safeMode,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (v) {
                        setState(() => c.setSafeMode(v));
                        SettingsStorage.save(robot);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      if (empty) ...[
        const SizedBox(height: 12),
        Panel(
          color: scheme.errorContainer,
          borderColor: scheme.error.withValues(alpha: 0.4),
          child: Row(
            children: [
              Icon(Icons.battery_0_bar, size: 30, color: scheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Batterie épuisée : robot arrêté. Appuyez sur Connecter pour simuler une recharge à 100 %.',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ] else if (low) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.amber.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.amber, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Batterie faible (20 % ou moins)',
                  style: TextStyle(
                    color: AppColors.amber,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 22),
      if (c.selectedRobot.isConnected && !c.isBatteryEmpty)
        VoiceButton(
          key: const ValueKey('voice'),
          onDirection: (d) => setState(() {
            if (!_missionRunning) c.move(d);
          }),
          onStop: () => setState(c.stop),
          onResume: () => setState(c.resume),
        ),
      DirectionPad(
        enabled: c.canMove,
        onDirection: (d) => setState(() {
          if (!_missionRunning) c.move(d);
        }),
        onStop: c.canMove ? () => setState(c.stop) : null,
      ),
      if (c.selectedRobot.isConnected && !c.isBatteryEmpty)
        MissionPanel(
          key: const ValueKey('mission'),
          controller: c,
          onRunningChanged: (v) => _missionRunning = v,
          onChanged: () => setState(() {}),
        ),
      if (c.isStopped && !empty) ...[
        const SizedBox(height: 14),
        Center(
          child: FilledButton.tonalIcon(
            onPressed: () => setState(c.resume),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Reprendre le pilotage'),
          ),
        ),
      ],
      const SizedBox(height: 22),
      Panel(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vitesse',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${c.speed} %',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: c.speed.toDouble(),
              max: 100,
              onChanged: empty
                  ? null
                  : (v) => setState(() => c.setSpeed(v.round())),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '0 %',
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
                Text(
                  '100 %',
                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            if (c.safeMode) ...[
              const SizedBox(height: 6),
              Text(
                'Mode prudent : vitesse limitée à 40 %',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _log() {
    final scheme = Theme.of(context).colorScheme;
    final last = c.lastCommand;
    final commands = c.recentHistory;

    return [
      Panel(
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        borderColor: scheme.primary.withValues(alpha: 0.25),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            if (last != null) ...[
              CommandIcon(last.direction),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dernière commande',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    last == null
                        ? 'Aucune commande'
                        : last.isStop
                            ? 'STOP • ${last.time}'
                            : '${last.direction} à ${last.speed} % • ${last.time}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Panel(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                const Text(
                  '10 dernières commandes',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (commands.isEmpty)
              Text(
                'Aucune commande',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            for (var i = 0; i < commands.length; i++) ...[
              if (i > 0) const Divider(height: 14),
              Row(
                children: [
                  SizedBox(
                    width: 26,
                    child: Text(
                      '${i + 1}.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      commands[i].label,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(
                    commands[i].shortTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _disconnected() {
    final scheme = Theme.of(context).colorScheme;
    final robot = c.selectedRobot;
    final empty = c.isBatteryEmpty;

    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.circle, color: AppColors.red, size: 10),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              '${robot.name} – Déconnecté',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              robot.id == 'R02'
                  ? 'assets/images/rover_off.png'
                  : robotImage(robot.id),
              height: 108,
            ),
            const Positioned(
              right: 54,
              top: 0,
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.red,
                child: Icon(Icons.wifi_off, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Panel(
        child: Row(
          children: [
            Icon(
              empty ? Icons.battery_0_bar : Icons.battery_5_bar,
              color: empty ? AppColors.red : AppColors.green,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Niveau de batterie',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${robot.battery} %',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: empty ? AppColors.red : AppColors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Panel(
        color: scheme.errorContainer,
        borderColor: scheme.error.withValues(alpha: 0.35),
        child: Column(
          children: [
            Icon(
              empty ? Icons.battery_alert : Icons.warning_amber_rounded,
              size: 36,
              color: scheme.onErrorContainer,
            ),
            const SizedBox(height: 8),
            Text(
              empty ? 'Batterie épuisée !' : 'Robot déconnecté !',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              empty
                  ? 'Le robot a été automatiquement déconnecté à 0 %. Appuyez sur Connecter pour simuler une recharge à 100 %.'
                  : 'Les commandes sont désactivées jusqu’à reconnexion. Le niveau de batterie est conservé.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onErrorContainer,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      DirectionPad(
        enabled: false,
        onDirection: (_) {},
        onStop: null,
      ),
      const SizedBox(height: 16),
      Text(
        empty
            ? 'Connectez le robot pour rétablir son fonctionnement.'
            : 'Veuillez vérifier la connexion du robot.',
        textAlign: TextAlign.center,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
    ];
  }
}
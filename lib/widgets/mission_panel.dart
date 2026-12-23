import 'dart:async';

import 'package:flutter/material.dart';

import '../state/robot_controller.dart';

class MissionPanel extends StatefulWidget {
  const MissionPanel({
    super.key,
    required this.controller,
    required this.onRunningChanged,
    required this.onChanged,
  });

  final RobotController controller;
  final ValueChanged<bool> onRunningChanged;
  final VoidCallback onChanged; // rafraîchit la télécommande

  @override
  State<MissionPanel> createState() => _MissionPanelState();
}

class _MissionPanelState extends State<MissionPanel> {
  final List<(String, int)> _steps = []; // (direction, durée en secondes)
  int _seconds = 1;
  int _current = 0;
  bool _running = false;
  Timer? _timer;
  String _message = '';

  RobotController get c => widget.controller;

  void _start() {
    if (!c.canMove || _steps.isEmpty) return;
    _running = true;
    _current = 0;
    _message = 'Mission en cours';
    widget.onRunningChanged(true);
    _runStep();
  }

  void _runStep() {
    if (!mounted || !_running) return;
    if (_current >= _steps.length) {
      _finish('Mission terminée');
      c.stop(); // arrête le robot
      c.resume(); // débloque la télécommande
      widget.onChanged();
      return;
    }
    final (direction, seconds) = _steps[_current];
    if (!c.move(direction)) {
      _finish('Mission interrompue');
      widget.onChanged();
      return;
    }
    widget.onChanged();
    _timer = Timer(Duration(seconds: seconds), () {
      _current++;
      _runStep();
    });
  }

  void _finish(String message) {
    _timer?.cancel();
    _running = false;
    _message = message;
    widget.onRunningChanged(false);
  }

  // STOP (bouton ou voix) reconstruit l'écran : la mission est annulée
  // tout de suite, même si l'on appuie ensuite sur Reprendre.
  @override
  void didUpdateWidget(MissionPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_running && !c.canMove) _finish('Mission interrompue');
  }

  // Quitter la télécommande pendant une mission envoie STOP.
  @override
  void dispose() {
    if (_running) {
      _finish('');
      c.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Text('Mission programmée',
                style: TextStyle(fontWeight: FontWeight.w700)),
            Wrap(
              spacing: 6,
              children: [
                for (final d in ['Avancer', 'Reculer', 'Gauche', 'Droite'])
                  ActionChip(
                    label: Text('+ $d'),
                    onPressed: _running || _steps.length >= 10
                        ? null
                        : () => setState(() => _steps.add((d, _seconds))),
                  ),
              ],
            ),
            Row(
              children: [
                Text('Durée : $_seconds s'),
                Expanded(
                  child: Slider(
                    value: _seconds.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    onChanged: _running
                        ? null
                        : (v) => setState(() => _seconds = v.round()),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              children: [
                for (var i = 0; i < _steps.length; i++)
                  InputChip(
                    selected: _running && i == _current,
                    label: Text('${i + 1}. ${_steps[i].$1} ${_steps[i].$2} s'),
                    onDeleted: _running
                        ? null
                        : () => setState(() => _steps.removeAt(i)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed:
                  !_running && c.canMove && _steps.isNotEmpty ? _start : null,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Lancer la mission'),
            ),
            Text(_message),
          ],
        ),
      ),
    );
  }
}

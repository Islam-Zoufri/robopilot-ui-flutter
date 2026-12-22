import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

class DirectionPad extends StatelessWidget {
  const DirectionPad({
    super.key,
    required this.enabled,
    required this.onDirection,
    required this.onStop,
  });

  final bool enabled;
  final ValueChanged<String> onDirection;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Container(
        width: 248,
        height: 248,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.surfaceContainerHigh,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 10,
              child: _arrow(context, 'Avancer', Icons.keyboard_arrow_up_rounded),
            ),
            Positioned(
              bottom: 10,
              child: _arrow(context, 'Reculer', Icons.keyboard_arrow_down_rounded),
            ),
            Positioned(
              left: 10,
              child: _arrow(context, 'Gauche', Icons.keyboard_arrow_left_rounded),
            ),
            Positioned(
              right: 10,
              child: _arrow(context, 'Droite', Icons.keyboard_arrow_right_rounded),
            ),
            _stopButton(context),
          ],
        ),
      ),
    );
  }

  Widget _arrow(BuildContext context, String direction, IconData icon) {
    final scheme = Theme.of(context).colorScheme;

    return IconButton(
      key: Key(direction),
      tooltip: direction,
      onPressed: enabled
          ? () {
              HapticFeedback.lightImpact();
              onDirection(direction);
            }
          : null,
      icon: Icon(icon, size: 36),
      style: IconButton.styleFrom(
        fixedSize: const Size(64, 64),
        foregroundColor: scheme.onSurface,
        disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.3),
        backgroundColor: scheme.surface,
        disabledBackgroundColor: scheme.surface.withValues(alpha: 0.45),
        shape: const CircleBorder(),
        side: BorderSide(
          color: enabled
              ? scheme.outlineVariant
              : scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _stopButton(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 96,
      height: 96,
      child: FilledButton(
        key: const Key('stop'),
        onPressed: onStop == null
            ? null
            : () {
                HapticFeedback.heavyImpact();
                onStop!();
              },
        style: FilledButton.styleFrom(
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          disabledBackgroundColor: scheme.surfaceContainerHighest,
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          elevation: 2,
        ),
        child: const Text(
          'STOP',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
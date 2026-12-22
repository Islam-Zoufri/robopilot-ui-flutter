import 'package:flutter/material.dart';

import '../theme.dart';

class CommandIcon extends StatelessWidget {
  const CommandIcon(this.direction, {super.key, this.size = 20, this.color});

  final String direction;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color defaultColor) = switch (direction) {
      'Avancer' => (Icons.arrow_upward_rounded, AppColors.green),
      'Reculer' => (Icons.arrow_downward_rounded, AppColors.red),
      'Gauche' => (Icons.arrow_back_rounded, AppColors.blue),
      'Droite' => (Icons.arrow_forward_rounded, AppColors.blue),
      _ => (Icons.stop_rounded, AppColors.red),
    };

    if (color != null) {
      return Icon(icon, size: size, color: color);
    }

    return Container(
      width: size + 16,
      height: size + 16,
      decoration: BoxDecoration(
        color: defaultColor.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size, color: defaultColor),
    );
  }
}
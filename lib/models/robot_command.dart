/// Une commande simulée enregistrée dans le journal.
class RobotCommand {
  const RobotCommand({
    required this.robotId,
    required this.direction,
    required this.speed,
    required this.timestamp,
  });

  final String robotId;
  final String direction; // Avancer, Reculer, Gauche, Droite, STOP
  final int speed;
  final DateTime timestamp;

  bool get isStop => direction == 'STOP';

  /// Exemple : « Avancer – 30 % » ou « STOP ».
  String get label => isStop ? 'STOP' : '$direction – $speed %';

  /// Heure au format HH:mm:ss.
  String get time => '$shortTime:${_two(timestamp.second)}';

  /// Heure au format HH:mm.
  String get shortTime => '${_two(timestamp.hour)}:${_two(timestamp.minute)}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}

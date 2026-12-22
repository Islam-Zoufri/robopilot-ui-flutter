import '../models/robot.dart';
import '../models/robot_command.dart';
import '../services/mqtt_service.dart';

class RobotController {
  RobotController({DateTime Function()? clock, MqttService? mqtt})
      : _clock = clock ?? DateTime.now,
        _mqtt = mqtt ?? MqttService() {
    speed = selectedRobot.speed;
    safeMode = selectedRobot.safeMode;
  }

  /// Nombre de commandes affichées dans le journal.
  static const int recentLimit = 10;

  static const int safeLimit = 40;
  static const int lowBattery = 20;
  static const int minNameLength = 3;
  static const int maxNameLength = 30;

  final DateTime Function() _clock;
  final MqttService _mqtt;

  final List<Robot> robots = [
    defaultRobot('R01'),
    defaultRobot('R02'),
  ];

  static Robot defaultRobot(String id) => id == 'R01'
      ? Robot(
          id: 'R01',
          name: 'LIMO Mini',
          battery: 85,
          isConnected: true,
          speed: 30,
          safeMode: true,
        )
      : Robot(
          id: 'R02',
          name: 'Rover Test',
          battery: 55,
          isConnected: false,
          speed: 20,
          safeMode: false,
        );

  String selectedRobotId = 'R01';

  bool isStopped = false;

  late int speed;
  late bool safeMode;

  final List<RobotCommand> history = [];

  /// Nombre maximal de commandes conservées.
  static const int historyLimit = 200;

  /// Appelé après chaque changement de l'historique (pour le sauvegarder).
  void Function()? onHistoryChanged;

  // --------------------------------------------------
  // ROBOTS
  // --------------------------------------------------

  Robot robotById(String id) =>
      robots.firstWhere((r) => r.id == id);

  Robot get selectedRobot => robotById(selectedRobotId);

  List<RobotCommand> get selectedHistory =>
      history.where((c) => c.robotId == selectedRobotId).toList();

  List<RobotCommand> get recentHistory =>
      selectedHistory.take(recentLimit).toList();

  RobotCommand? get lastCommand =>
      selectedHistory.isEmpty ? null : selectedHistory.first;

  // --------------------------------------------------
  // ETAT DE LA BATTERIE ET DU ROBOT
  // --------------------------------------------------

  /// Batterie épuisée.
  bool get isBatteryEmpty => selectedRobot.battery <= 0;

  /// Vérifier si le robot peut recevoir une commande.
  bool get canMove =>
      selectedRobot.isConnected &&
      !isStopped &&
      !isBatteryEmpty;

  // --------------------------------------------------
  // VITESSE
  // --------------------------------------------------

  static int limitSpeed(int value, bool safe) =>
      value.clamp(0, safe ? safeLimit : 100);

  void setSpeed(int value) {
    speed = limitSpeed(value, safeMode);
    selectedRobot.speed = speed;
  }

  void setSafeMode(bool value) {
    safeMode = value;
    selectedRobot.safeMode = value;

    speed = limitSpeed(speed, value);
    selectedRobot.speed = limitSpeed(selectedRobot.speed, value);
  }

  // --------------------------------------------------
  // IDENTIFIANTS
  // --------------------------------------------------

  String nextRobotId() {
    var index = robots.length + 1;

    while (robots.any(
      (r) => r.id == 'R${index.toString().padLeft(2, '0')}',
    )) {
      index++;
    }

    return 'R${index.toString().padLeft(2, '0')}';
  }

  // --------------------------------------------------
  // AJOUTER UN ROBOT
  // --------------------------------------------------

  Robot addRobot({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) {
    _checkName(name);

    final id = nextRobotId();

    final robot = Robot(
      id: id,
      name: name.trim(),
      battery: 100,
      isConnected: true,
      speed: limitSpeed(startSpeed, safe),
      safeMode: safe,
      broker: broker.trim().isEmpty
          ? Robot.defaultBroker
          : broker.trim(),
      port: port,
      topic: topic.trim().isEmpty
          ? 'robopilot/$id/cmd'
          : topic.trim(),
    );

    robots.add(robot);

    return robot;
  }

  // --------------------------------------------------
  // SUPPRIMER UN ROBOT
  // --------------------------------------------------

  bool canDelete(String id) =>
      id != 'R01' && id != 'R02';

  void deleteRobot(String id) {
    if (!canDelete(id)) return;

    robots.removeWhere((r) => r.id == id);
    history.removeWhere((c) => c.robotId == id);
    onHistoryChanged?.call();

    if (selectedRobotId == id) {
      selectedRobotId = robots.first.id;

      isStopped = false;
      safeMode = selectedRobot.safeMode;
      speed = limitSpeed(selectedRobot.speed, safeMode);
    }
  }

  // --------------------------------------------------
  // SELECTIONNER UN ROBOT
  // --------------------------------------------------

  void selectRobot(String id) {
    if (id == selectedRobotId) return;

    selectedRobotId = id;

    isStopped = false;
    safeMode = selectedRobot.safeMode;
    speed = limitSpeed(selectedRobot.speed, safeMode);
  }

  // --------------------------------------------------
  // COMMANDES DE DEPLACEMENT
  // --------------------------------------------------

  bool move(String direction) {
    if (!canMove) return false;

    final command = _record(direction, speed);

    // Diminuer la batterie de 1 %.
    selectedRobot.battery =
        (selectedRobot.battery - 1).clamp(0, 100);

    // Publier la commande MQTT.
    _mqtt.publishCommand(selectedRobot, command);

    // Batterie épuisée : arrêt automatique.
    if (isBatteryEmpty) {
      _mqtt.publishCommand(
        selectedRobot,
        _command('STOP', 0),
      );

      // Déconnexion automatique.
      selectedRobot.isConnected = false;

      // Le robot passe à l'état arrêté.
      isStopped = true;
    }

    return true;
  }

  // --------------------------------------------------
  // STOP ET REPRISE
  // --------------------------------------------------

  void stop() {
    if (!canMove) return;

    isStopped = true;

    final command = _record('STOP', 0);

    _mqtt.publishCommand(selectedRobot, command);
  }

  void resume() {
    if (isBatteryEmpty || !selectedRobot.isConnected) return;

    isStopped = false;
  }

  // --------------------------------------------------
  // CONNEXION ET DECONNEXION
  // --------------------------------------------------

  /// Connecter ou déconnecter le robot sélectionné.
  void toggleConnection() {
    final robot = selectedRobot;

    if (robot.isConnected) {
      // Déconnexion manuelle.
      // La batterie reste inchangée.
      if (robot.id == selectedRobotId) stop();
      robot.isConnected = false;
    } else {
      // Reconnexion.
      _reconnect(robot);
    }
  }

  /// Modifier la connexion d'un robot par son identifiant.
  void setConnection(String id, bool value) {
    final robot = robotById(id);

    if (value) {
      _reconnect(robot);
    } else {
    
      // Déconnexion manuelle : conserver la batterie.
      if (robot.id == selectedRobotId) stop();
      robot.isConnected = false;
    }
  }

  /// Logique de reconnexion.
  void _reconnect(Robot robot) {
    // Recharger uniquement si la batterie est épuisée.
    if (robot.battery <= 0) {
      robot.battery = 100;
    }

    robot.isConnected = true;

    // Réinitialiser STOP pour le robot sélectionné.
    if (robot.id == selectedRobotId) {
      isStopped = false;
    }
  }

  // --------------------------------------------------
  // PARAMETRES
  // --------------------------------------------------

  void saveSettings({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) {
    _checkName(name, excludeId: selectedRobotId);

    _applySettings(
      name: name,
      startSpeed: startSpeed,
      safe: safe,
      broker: broker,
      port: port,
      topic: topic,
    );
  }

  void _applySettings({
    required String name,
    required int startSpeed,
    required bool safe,
    required String broker,
    required int port,
    required String topic,
  }) {
    selectedRobot
      ..name = name.trim()
      ..speed = limitSpeed(startSpeed, safe)
      ..safeMode = safe
      ..broker = broker.trim().isEmpty
          ? Robot.defaultBroker
          : broker.trim()
      ..port = port
      ..topic = topic.trim().isEmpty
          ? 'robopilot/${selectedRobot.id}/cmd'
          : topic.trim();

    safeMode = safe;
    speed = selectedRobot.speed;
  }

  void resetSettings() {
    final initial = defaultRobot(selectedRobotId);

    final restoreName = !canDelete(selectedRobotId) &&
        validateRobotName(
              initial.name,
              excludeId: selectedRobotId,
            ) ==
            null;

    _applySettings(
      name: restoreName ? initial.name : selectedRobot.name,
      startSpeed: initial.speed,
      safe: initial.safeMode,
      broker: Robot.defaultBroker,
      port: Robot.defaultPort,
      topic: 'robopilot/$selectedRobotId/cmd',
    );
  }

  // --------------------------------------------------
  // HISTORIQUE
  // --------------------------------------------------

  void clearHistory() {
    history.clear();
    onHistoryChanged?.call();
  }

  // --------------------------------------------------
  // VALIDATION DES NOMS
  // --------------------------------------------------

  static String? validateName(
    String? value, {
    Iterable<String> existingNames = const [],
  }) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Le nom est obligatoire';
    }

    if (name.length < minNameLength) {
      return 'Au moins $minNameLength caractères';
    }

    if (name.length > maxNameLength) {
      return 'Au maximum $maxNameLength caractères';
    }

    if (RegExp(r'^[\d\s]+$').hasMatch(name)) {
      return 'Le nom ne peut pas contenir uniquement des chiffres';
    }

    final lower = name.toLowerCase();

    if (existingNames.any(
      (n) => n.trim().toLowerCase() == lower,
    )) {
      return 'Ce nom est déjà utilisé par un autre robot';
    }

    return null;
  }

  String? validateRobotName(
    String? value, {
    String? excludeId,
  }) =>
      validateName(
        value,
        existingNames: robots
            .where((r) => r.id != excludeId)
            .map((r) => r.name),
      );

  void _checkName(String name, {String? excludeId}) {
    final error = validateRobotName(
      name,
      excludeId: excludeId,
    );

    if (error != null) {
      throw ArgumentError.value(name, 'name', error);
    }
  }

  // --------------------------------------------------
  // VALIDATION MQTT
  // --------------------------------------------------

  static String? validatePort(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');

    if (parsed == null || parsed < 1 || parsed > 65535) {
      return 'Port invalide (1–65535)';
    }

    return null;
  }

  static String? validateNotEmpty(
    String? value,
    String label,
  ) {
    if ((value?.trim() ?? '').isEmpty) {
      return '$label obligatoire';
    }

    return null;
  }

  // --------------------------------------------------
  // CREATION DES COMMANDES
  // --------------------------------------------------

  RobotCommand _command(
    String direction,
    int commandSpeed,
  ) =>
      RobotCommand(
        robotId: selectedRobotId,
        direction: direction,
        speed: commandSpeed,
        timestamp: _clock(),
      );

  RobotCommand _record(
    String direction,
    int commandSpeed,
  ) {
    final command = _command(direction, commandSpeed);

    history.insert(0, command);
    if (history.length > historyLimit) {
      history.removeRange(historyLimit, history.length);
    }
    onHistoryChanged?.call();

    return command;
  }
}
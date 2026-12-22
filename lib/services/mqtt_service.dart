import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';

import '../models/robot.dart';
import '../models/robot_command.dart';
import 'mqtt_client_io.dart' if (dart.library.js_interop) 'mqtt_client_web.dart'
    as mqtt_factory;

class MqttService {
  MqttClient? _client;
  String? _activeKey;

  Future<void> _queue = Future.value();

  /// Les envois sont mis en file : un second message ne doit pas interrompre
  /// la connexion ouverte par le premier.
  Future<void> publishCommand(Robot robot, RobotCommand command) =>
      _queue = _queue.then((_) => _publish(robot, command));

  Future<void> _publish(Robot robot, RobotCommand command) async {
    final broker = robot.broker.trim();
    final topic = robot.topic.trim();
    if (broker.isEmpty || topic.isEmpty) return;

    try {
      final key = '$broker:${robot.port}';
      if (_client == null ||
          _activeKey != key ||
          _client!.connectionStatus?.state != MqttConnectionState.connected) {
        _client?.disconnect();
        final clientId =
            'robopilot_${robot.id}_${DateTime.now().millisecondsSinceEpoch}';
        _client = mqtt_factory.createMqttClient(broker, clientId, robot.port);
        _activeKey = key;
        await _client!.connect();
      }

      if (_client?.connectionStatus?.state == MqttConnectionState.connected) {
        final payload = jsonEncode({
          'robotId': command.robotId,
          'direction': command.direction,
          'speed': command.speed,
          'timestamp': command.timestamp.toIso8601String(),
        });
        final builder = MqttClientPayloadBuilder()..addString(payload);
        _client!.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
      }
    } catch (_) {}
  }

  void dispose() {
    _client?.disconnect();
    _client = null;
    _activeKey = null;
  }
}

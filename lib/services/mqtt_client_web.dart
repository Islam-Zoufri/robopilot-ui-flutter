import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';

MqttClient createMqttClient(String broker, String clientId, int port) {
  final hasScheme = broker.startsWith('ws://') || broker.startsWith('wss://');
  final scheme = (port == 8084 || port == 8884 || port == 443) ? 'wss' : 'ws';
  final url = hasScheme ? broker : '$scheme://$broker/mqtt';
  final client = MqttBrowserClient.withPort(url, clientId, port);
  client.logging(on: false);
  client.keepAlivePeriod = 20;
  client.websocketProtocols = MqttClientConstants.protocolsSingleDefault;
  return client;
}

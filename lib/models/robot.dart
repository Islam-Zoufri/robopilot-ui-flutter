class Robot {
  Robot({
    required this.id,
    required this.name,
    required this.battery,
    required this.isConnected,
    required this.speed,
    required this.safeMode,
    this.broker = defaultBroker,
    this.port = defaultPort,
    String? topic,
  }) : topic = topic ?? 'robopilot/$id/cmd';

  static const String defaultBroker = 'broker.emqx.io';
  static const int defaultPort = 1883;

  final String id;
  String name;
  int battery;
  bool isConnected;
  int speed;
  bool safeMode;
  String broker;
  int port;
  String topic;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'battery': battery,
        'isConnected': isConnected,
        'speed': speed,
        'safeMode': safeMode,
        'broker': broker,
        'port': port,
        'topic': topic,
      };

  factory Robot.fromJson(Map<String, dynamic> json) => Robot(
        id: json['id'] as String,
        name: json['name'] as String,
        battery: json['battery'] as int? ?? 100,
        isConnected: json['isConnected'] as bool? ?? true,
        speed: json['speed'] as int? ?? 30,
        safeMode: json['safeMode'] as bool? ?? true,
        broker: json['broker'] as String? ?? defaultBroker,
        port: json['port'] as int? ?? defaultPort,
        topic: json['topic'] as String?,
      );
}

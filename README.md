# RoboPilot 🚀

**RoboPilot** is a cross-platform Flutter application designed to monitor and control mobile robots through a modern and intuitive interface.

The application provides a centralized dashboard for robot management, remote control, command tracking, and configuration, with MQTT communication support.

## ✨ Features

### 🤖 Robot Management
- Manage multiple robots from a single application.
- Add, configure, and delete robots.
- Select the active robot.
- Monitor robot connection status and battery level.

### 🎮 Remote Control
- Control the selected robot using an interactive direction pad.
- Adjust movement speed.
- Start, stop, and resume robot operations.
- Enable Safe Mode to limit the maximum speed.

### 📡 MQTT Communication
- MQTT communication using configurable broker settings.
- Configure the broker address, port, and command topic for each robot.
- Publish robot control commands through MQTT.

### 🎙️ Voice Control
- Control the robot using voice commands.
- French speech recognition support.

### 📊 Statistics & History
- View the history of robot commands.
- Filter command history by robot.
- Visualize robot activity and command statistics.
- Monitor battery levels across the robot fleet.

### ⚙️ Settings & Customization
- Configure robot parameters.
- Save robot settings locally.
- Switch between light and dark themes.
- Reset robot configuration.

## 🛠️ Technologies Used

- **Flutter & Dart** – Cross-platform application development.
- **MQTT** – Communication protocol for robot commands.
- **mqtt_client** – MQTT client implementation.
- **shared_preferences** – Local settings storage.
- **speech_to_text** – Voice command recognition.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (stable channel).
- Dart SDK (included with Flutter).
- Android device or emulator, or Google Chrome.
- Git.

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/Islam-Zoufri/robopilot-ui-flutter.git
   cd robopilot-ui-flutter
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the application:

   ```bash
   flutter run
   ```

To run the application in Chrome:

```bash
flutter run -d chrome
```

## 📁 Project Structure

```text
lib/
├── main.dart
├── models/
│   ├── robot.dart
│   └── robot_command.dart
├── screens/
│   ├── home_screen.dart
│   ├── remote_screen.dart
│   ├── history_screen.dart
│   ├── statistics_screen.dart
│   ├── settings_screen.dart
│   └── about_screen.dart
├── services/
│   ├── mqtt_service.dart
│   ├── mqtt_client_io.dart
│   └── mqtt_client_web.dart
├── state/
│   ├── robot_controller.dart
│   └── settings_storage.dart
├── widgets/
└── theme.dart

assets/
└── images/
```

## 🔌 MQTT Configuration

Each robot has its own MQTT configuration:

- Broker address
- Port
- Command topic

These parameters can be configured from the application's Settings screen.

Make sure to use a valid MQTT broker and configure the appropriate topic before testing communication with a real robot.

## 🗺️ Future Improvements

- Real-time robot telemetry and sensor monitoring.
- Integration with physical mobile robots.
- Advanced monitoring and visualization.
- Additional robot communication and control capabilities.

## 👥 Project

Developed as a collaborative engineering project using Flutter and MQTT.

**Repository:** [RoboPilot UI - GitHub](https://github.com/Islam-Zoufri/robopilot-ui-flutter)
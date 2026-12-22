import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceButton extends StatefulWidget {
  const VoiceButton({
    super.key,
    required this.onDirection,
    required this.onStop,
    required this.onResume,
  });

  final ValueChanged<String> onDirection;
  final VoidCallback onStop;
  final VoidCallback onResume;

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  final SpeechToText _speech = SpeechToText();
  String _message = 'Appuyez et dites une commande';
  bool _done = false; // une seule action par écoute
  Timer? _timer;

  Future<void> _listen() async {
    final available = await _speech.initialize();
    if (!mounted) return;
    if (!available) {
      setState(() => _message = 'Micro ou reconnaissance indisponible');
      return;
    }
    _timer?.cancel();
    _done = false;
    setState(() => _message = 'Je vous écoute…');
    await _speech.listen(
      listenOptions: SpeechListenOptions(localeId: 'fr_FR'),
      onResult: (result) =>
          _handle(result.recognizedWords.toLowerCase(), result.finalResult),
    );
  }

  void _handle(String text, bool isFinal) {
    if (!mounted || _done) return;
    setState(() => _message = 'Entendu : $text');
    _timer?.cancel();

    // STOP est exécuté sans attendre la fin de la phrase.
    if (text.contains('stop') || text.contains('arrête')) {
      _done = true;
      widget.onStop();
      _speech.stop();
      return;
    }
    // Sans résultat « final », on agit après une courte pause.
    if (isFinal) {
      _execute(text);
    } else {
      _timer = Timer(const Duration(milliseconds: 900), () => _execute(text));
    }
  }

  void _execute(String text) {
    if (!mounted || _done) return;

    // Reprendre débloque les commandes, sans faire bouger le robot.
    if (text.trim() == 'reprendre' || text.trim() == 'reprends') {
      _done = true;
      _speech.stop();
      widget.onResume();
      setState(() => _message = 'Pilotage repris');
      return;
    }

    const words = {
      'avance': 'Avancer',
      'recule': 'Reculer',
      'gauche': 'Gauche',
      'droite': 'Droite',
    };
    final found = [
      for (final e in words.entries)
        if (text.contains(e.key)) e.value,
    ];
    // Phrase ambiguë ou négative : on n'envoie rien.
    if (found.length == 1 && !text.split(' ').contains('pas')) {
      _done = true;
      _speech.stop();
      widget.onDirection(found.first);
      setState(() => _message = 'Envoyé : ${found.first}');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          FilledButton.icon(
            onPressed: _listen,
            icon: const Icon(Icons.mic),
            label: const Text('Commande vocale'),
          ),
          Text(_message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
        ],
      );
}
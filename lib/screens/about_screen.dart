import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _pages = PageController();
  int _page = 0;
  bool _stopTested = false;
  final Set<int> _checked = {};

  static const _checks = [
    'La zone autour du robot est dégagée',
    'Le premier essai se fait roues dans le vide',
    'Le broker, le port et le topic sont vérifiés',
    'Le mode prudent est activé',
    'Je sais où est le bouton STOP',
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = [
      _slide(Icons.smart_toy, 'Bienvenue à bord', [
        const Text('Faites glisser pour préparer votre pilotage.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
        const SizedBox(height: 24),
        const Icon(Icons.swipe_left, size: 48),
      ]),
      _slide(Icons.mic, 'Parlez à votre robot', [
        for (final v in ['« Avance »', '« Recule »', '« Gauche »', '« Droite »', '« Stop »', '« Reprendre »'])
          Padding(
            padding: const EdgeInsets.all(4),
            child: Chip(label: Text(v, style: const TextStyle(fontSize: 17))),
          ),
      ]),
      _slide(Icons.pan_tool, 'Le réflexe STOP', [
        const Text('Entraînez-vous : maintenez le bouton.\nRien n’est envoyé au robot.',
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        GestureDetector(
          onLongPress: () => setState(() => _stopTested = true),
          child: CircleAvatar(
            radius: 70,
            backgroundColor: _stopTested ? AppColors.green : AppColors.red,
            child: Text(_stopTested ? 'Bravo !' : 'STOP',
                style: const TextStyle(
                    fontSize: 26, color: Colors.white, fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 16),
        const Text('En pilotage réel, un simple appui suffit.',
            textAlign: TextAlign.center),
      ]),
      _slide(Icons.checklist, 'Prêt à piloter ?', [
        LinearProgressIndicator(
          value: _checked.length / _checks.length,
          minHeight: 10,
          color: AppColors.green,
          borderRadius: BorderRadius.circular(5),
        ),
        for (var i = 0; i < _checks.length; i++)
          CheckboxListTile(
            value: _checked.contains(i),
            title: Text(_checks[i]),
            onChanged: (v) => setState(
                () => v == true ? _checked.add(i) : _checked.remove(i)),
          ),
        if (_checked.length == _checks.length)
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('C’est parti'),
          ),
        const SizedBox(height: 12),
        const Text('ENIAD Berkane · Robotique et Objets Connectés',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
      ]),
    ];

    return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(
                title: 'Guide RoboPilot',
                onBack: () => Navigator.pop(context),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: slides,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < slides.length; i++)
                    IconButton(
                      tooltip: 'Page ${i + 1}',
                      onPressed: () => _pages.animateToPage(i,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut),
                      icon: Icon(Icons.circle,
                          size: i == _page ? 14 : 8,
                          color: i == _page ? AppColors.cyan : Colors.grey),
                    ),
                ],
              ),
            ],
          ),
        ),
    );
  }

  Widget _slide(IconData icon, String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.all(16),
        child: Panel(
          padding: EdgeInsets.zero,
          child: Material(
            type: MaterialType.transparency,
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 22),
                Column(children: children),
              ],
            ),
          ),
        ),
      );
}
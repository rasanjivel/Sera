import 'package:flutter/material.dart';
import 'conversation_screen.dart';
import 'subtitles_screen.dart';
import 'alert_screen.dart';
import 'sign_screen.dart';
import 'visual_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <_Item>[
      _Item('Conversation', 'Voix ⇄ Texte', Icons.forum_rounded,
          const ConversationScreen()),
      _Item('Sous-titres cours', 'Texte en direct', Icons.subtitles_rounded,
          const SubtitlesScreen()),
      _Item('Alertes', 'Sons → vibration', Icons.notifications_active_rounded,
          const AlertScreen()),
      _Item('Langue des signes', 'Alphabet des doigts',
          Icons.sign_language_rounded, const SignScreen()),
      _Item('Communication visuelle', 'Pictogrammes', Icons.image_rounded,
          const VisualScreen()),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('SERA',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 4)),
        centerTitle: true,
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final i in items)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => i.page)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(i.icon,
                          size: 52,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 10),
                      Text(i.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(i.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Item {
  final String title, subtitle;
  final IconData icon;
  final Widget page;
  _Item(this.title, this.subtitle, this.icon, this.page);
}

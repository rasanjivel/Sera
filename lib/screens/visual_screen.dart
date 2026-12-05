import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';

class _Picto {
  final String label;
  final IconData icon;
  final Color color;
  const _Picto(this.label, this.icon, this.color);
}

const _pictos = <_Picto>[
  _Picto('Bonjour', Icons.waving_hand, Colors.orange),
  _Picto('Merci', Icons.favorite, Colors.pink),
  _Picto('Oui', Icons.check_circle, Colors.green),
  _Picto('Non', Icons.cancel, Colors.red),
  _Picto('Aide-moi', Icons.sos, Colors.redAccent),
  _Picto('J\'ai faim', Icons.restaurant, Colors.brown),
  _Picto('J\'ai soif', Icons.water_drop, Colors.blue),
  _Picto('Toilettes', Icons.wc, Colors.teal),
  _Picto('J\'ai mal', Icons.healing, Colors.deepOrange),
  _Picto('Médecin', Icons.local_hospital, Colors.red),
  _Picto('Répétez, s\'il vous plaît', Icons.replay, Colors.indigo),
  _Picto('Parlez doucement', Icons.slow_motion_video, Colors.purple),
  _Picto('Écrivez-le', Icons.edit, Colors.blueGrey),
  _Picto('Je suis sourd(e)', Icons.hearing_disabled, Colors.amber),
  _Picto('Combien ?', Icons.attach_money, Colors.lightGreen),
  _Picto('Où ?', Icons.place, Colors.cyan),
];

/// Tableau de pictogrammes : un appui affiche le message en plein écran
/// et le prononce à voix haute.
class VisualScreen extends StatefulWidget {
  const VisualScreen({super.key});
  @override
  State<VisualScreen> createState() => _VisualScreenState();
}

class _VisualScreenState extends State<VisualScreen> {
  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _tts.setLanguage('fr-FR');
  }

  void _show(_Picto p) {
    _tts.speak(p.label);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: p.color,
          body: SafeArea(
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(p.icon, size: 180, color: Colors.white),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(p.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: Colors.white)),
                    ),
                    const Text('Touchez pour fermer',
                        style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Communication visuelle')),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10),
        itemCount: _pictos.length,
        itemBuilder: (_, i) {
          final p = _pictos[i];
          return Material(
            color: p.color.withValues(alpha: .15),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _show(p),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(p.icon, size: 40, color: p.color),
                    const SizedBox(height: 6),
                    Text(p.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

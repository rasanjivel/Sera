import 'package:material_ui/material_ui.dart';

/// Épellation en langue des signes (alphabet dactylologique).
/// Ajoutez assets/signs/a.png ... z.png pour afficher les gestes ;
/// sans image, la lettre est affichée en grand.
class SignScreen extends StatefulWidget {
  const SignScreen({super.key});
  @override
  State<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends State<SignScreen> {
  final _ctrl = TextEditingController(text: 'bonjour');

  static const _map = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ç': 'c',
  };

  List<String> _letters(String t) => t
      .toLowerCase()
      .split('')
      .map((c) => _map[c] ?? c)
      .where((c) => RegExp(r'[a-z ]').hasMatch(c))
      .toList();

  @override
  Widget build(BuildContext context) {
    final letters = _letters(_ctrl.text);
    return Scaffold(
      appBar: AppBar(title: const Text('Langue des signes')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _ctrl,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                  labelText: 'Mot ou phrase à épeler',
                  border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final l in letters)
                      l == ' '
                          ? const SizedBox(width: 30, height: 120)
                          : _LetterCard(l),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LetterCard extends StatelessWidget {
  final String letter;
  const _LetterCard(this.letter);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 90,
      height: 120,
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Image.asset(
                'assets/signs/$letter.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Center(
                  child: Icon(Icons.sign_language_rounded,
                      size: 44, color: cs.primary),
                ),
              ),
            ),
          ),
          Text(letter.toUpperCase(),
              style:
                  const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

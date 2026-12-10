import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'welcome_screen.dart';

/// Page ouverte par le bouton « Toro-lanana » : présente SERA.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.onStart, this.onLogin});

  /// Par défaut : ouvre l'inscription.
  final VoidCallback? onStart;

  /// Par défaut : ouvre la connexion.
  final VoidCallback? onLogin;

  static const _features = <_Feature>[
    _Feature(
      Icons.closed_caption_rounded,
      'Soratra mivantana',
      'Ny feo re dia avadika ho soratra eo no ho eo, mba tsy hisy resaka '
          'lasa maina.',
    ),
    _Feature(
      Icons.front_hand_rounded,
      'Fiteny amin’ny tanana',
      'Mianara sy mampiasa famantarana amin’ny tanana mba hifandraisana '
          'mora kokoa.',
    ),
    _Feature(
      Icons.notifications_active_rounded,
      'Fampitandremana hita maso',
      'Jiro sy hozohozona no mampitandrina anao rehefa misy feo manandanja: '
          'lakolosy, fanairana, antso.',
    ),
    _Feature(
      Icons.forum_rounded,
      'Resaka tsotra',
      'Miresaka amin’ny namana sy ny fianakaviana amin’ny alalan’ny soratra '
          'sy sary.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SeraAuthShell(
      title: 'Inona no atao hoe SERA?',
      subtitle: 'SERA, mifandray tsy misy sakana.',
      headerBackground: 'assets/images/about_image.png',
      builder: (context, anim) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SeraStagger(
            animation: anim,
            index: 0,
            child: const Text.rich(
              TextSpan(
                style: TextStyle(color: kSeraInk, fontSize: 15, height: 1.55),
                children: [
                  TextSpan(
                    text: 'SERA',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: kSeraBlueDeep,
                    ),
                  ),
                  TextSpan(
                    text: ' dia fampiharana finday natao ho an’ny olona '
                        'marenina sy sarotra sofina. Manampy azy hahatakatra '
                        'sy hiresaka amin’ny hafa izy, na aiza na aiza, '
                        'tsy misy sakana.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SeraStagger(
            animation: anim,
            index: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F7FB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kSeraBlue.withValues(alpha: 0.5)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.favorite_rounded, color: kSeraBlueDeep, size: 22),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Ny tanjonay: tsy hisy olona ho irery noho ny '
                      'tsy fandrenesana. Ny fifandraisana no mampiray antsika.',
                      style: TextStyle(
                        color: kSeraInk,
                        fontSize: 13.5,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SeraStagger(
            animation: anim,
            index: 2,
            child: const Text(
              'SERA?',
              style: TextStyle(
                color: kSeraInk,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < _features.length; i++) ...[
            SeraStagger(
              animation: anim,
              index: 3 + i,
              child: _FeatureCard(feature: _features[i]),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 14),
          SeraStagger(
            animation: anim,
            index: 7,
            child: SeraButton(
              label: 'Hanomboka',
              onTap: onStart ??
                  () => Navigator.of(context)
                      .push(seraRoute(const SignUpScreen())),
            ),
          ),
          const SizedBox(height: 12),
          SeraStagger(
            animation: anim,
            index: 8,
            child: SeraButton(
              label: 'Efa manana kaonty aho',
              background: kSeraGrey,
              foreground: kSeraInk,
              onTap: onLogin ??
                  () =>
                      Navigator.of(context).push(seraRoute(const LoginScreen())),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature {
  const _Feature(this.icon, this.title, this.text);

  final IconData icon;
  final String title;
  final String text;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});

  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kSeraGrey, width: 1.4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kSeraBlueDeep.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(feature.icon, color: kSeraBlueDeep, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: const TextStyle(
                    color: kSeraInk,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  feature.text,
                  style: const TextStyle(
                    color: kSeraMuted,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ANIMATION D'EN-TÊTE : ondes sonores qui pulsent autour de l'icône
// ---------------------------------------------------------------------------

class _PulseHero extends StatefulWidget {
  const _PulseHero();

  @override
  State<_PulseHero> createState() => _PulseHeroState();
}

class _PulseHeroState extends State<_PulseHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 190,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final float = math.sin(_c.value * 2 * math.pi) * 2;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, float),
                child: Container(
                  width: 180,
                  height: 190,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.asset(
                    'assets/images/about_image.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.add_photo_alternate_rounded,
                        color: kSeraBlueDeep,
                        size: 38,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// POINT D'ENTRÉE : relie WelcomeScreen (inchangé) aux nouvelles pages
// ---------------------------------------------------------------------------

class SeraEntry extends StatelessWidget {
  const SeraEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return WelcomeScreen(
      onToroLanana: () =>
          Navigator.of(context).push(seraRoute(const AboutScreen())),
      onMiditra: () =>
          Navigator.of(context).push(seraRoute(const LoginScreen())),
    );
  }
}
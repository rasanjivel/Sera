import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sera/screens/home_screen.dart';

import '../services/sera_app_api.dart';
import '../services/sera_auth_api.dart';
import 'home_screen.dart';

const String kLogoAsset = 'assets/images/logo_S.png';
const String kHeroImageAsset = 'assets/images/about_image.png';

const Color _kBlueDeep = Color(0xFF2A6592);
const Color _kPaper = Color(0xFFFFFFFF);
const Color _kInk = Color(0xFF111111);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    this.onToroLanana,
    this.onInscription,
    this.onMiditra,
    this.onTerms,
  });

  final VoidCallback? onToroLanana;

  final VoidCallback? onInscription;

  final VoidCallback? onMiditra;

  /// Clic sur les conditions d'utilisation.
  final VoidCallback? onTerms;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timeline;
  late final AnimationController _loop;

  // Chronologie (0 → 1 sur 4,8 s)
  late final _logoIn = _iv(0.00, 0.25); // splash : logo apparaît
  late final _move = _iv(0.40, 0.70, Curves.easeInOutCubic); // transition
  late final _imgFade = _iv(0.55, 0.80);
  late final _imgScale = Tween<double>(begin: 0.55, end: 1.0)
      .animate(_iv(0.55, 0.90, Curves.easeOutBack));
  late final _headIn = _iv(0.66, 0.90);
  late final _btn1In = _iv(0.74, 0.95);
  late final _btn2In = _iv(0.80, 0.98);
  late final _termsIn = _iv(0.88, 1.00);

  @override
  void initState() {
    super.initState();
    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
    )..forward();
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _timeline.dispose();
    _loop.dispose();
    super.dispose();
  }

  Animation<double> _iv(double s, double e, [Curve c = Curves.easeOutCubic]) =>
      _timeline.drive(CurveTween(curve: Interval(s, e, curve: c)));

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1200),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;

    const logoH = 56.0;
    const logoStartY = 0.0;
    final logoEndY = -1 + 2 * (safeTop + 22 + logoH / 2) / size.height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _kPaper,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // --- DÉGRADÉ : plein écran (splash) → moitié haute (accueil) ---
            AnimatedBuilder(
              animation: _move,
              builder: (context, _) {
                final p = _move.value;
                double l(double a, double b) => a + (b - a) * p;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: const [
                        Color(0xFF14518A),
                        _kPaper,
                        _kPaper,
                      ],
                      stops: [0.0, l(0.58, 0.30), l(1.0, 0.54)],
                    ),
                  ),
                );
              },
            ),

            // --- CONTENU ---
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final contentWidth =
                      math.max(0.0, math.min(constraints.maxWidth, 460.0) - 48);
                  final heroHeight = math.min(
                    300.0,
                    math.min(constraints.maxHeight * 0.32, contentWidth),
                  );
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                    height: 22 + logoH + 8), // place du logo

                                // ► IMAGE
                                SizedBox(
                                  height: heroHeight,
                                  child: LayoutBuilder(
                                    builder: (context, c) {
                                      final s = math.min(
                                        math.min(
                                            c.maxHeight, c.maxWidth * 0.98),
                                        420.0,
                                      );
                                      return Center(
                                        child: FadeTransition(
                                          opacity: _imgFade,
                                          child: ScaleTransition(
                                            scale: _imgScale,
                                            child:
                                                _HeroSlot(size: s, loop: _loop),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // ► TITRE
                                _Reveal(
                                  animation: _headIn,
                                  offset: const Offset(0, 0.35),
                                  child: const Column(
                                    children: [
                                      _HeadlineLine(
                                          'SERA, mifandray tsy misy sakana'),
                                      _HeadlineLine(
                                          'Ny fifandraisana no mampiray antsika'),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 26),

                                // ► BOUTONS
                                _Reveal(
                                  animation: _btn1In,
                                  offset: const Offset(0, 0.8),
                                  child: _BigButton(
                                    label: 'Toro-lanana',
                                    background: _kInk,
                                    foreground: Colors.white,
                                    onTap: widget.onToroLanana ??
                                        () => _snack('Toro-lanana'),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _Reveal(
                                  animation: _btn2In,
                                  offset: const Offset(0, 0.8),
                                  child: _BigButton(
                                    label: 'Mamoròna kaonty',
                                    background: _kBlueDeep,
                                    foreground: Colors.white,
                                    onTap: widget.onInscription ??
                                        () => Navigator.of(context).push(
                                            seraRoute(const SignUpScreen())),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _Reveal(
                                  animation: _btn2In,
                                  offset: const Offset(0, 0.8),
                                  child: _BigButton(
                                    label: 'Efa manana kaonty aho',
                                    background: const Color(0xFFEDEDEF),
                                    foreground: _kInk,
                                    onTap: widget.onMiditra ??
                                        () => _snack('Miditra'),
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // ► MENTIONS
                                FadeTransition(
                                  opacity: _termsIn,
                                  child: GestureDetector(
                                    onTap: widget.onTerms,
                                    child: const Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 18),
                                      child: Text(
                                        'Amin’ny fanohizana, manaiky ny Fepetra '
                                        'fampiasana sy ny Politikan’ny fiainana '
                                        'manokana ianao.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF8A8A8E),
                                          fontSize: 11,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                FadeTransition(
                                  opacity: _termsIn,
                                  child: const Text(
                                    'Tsy mbola manana kaonty ve ianao? '
                                    'Mamoròna kaonty vaovao.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _kBlueDeep,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // --- LOGO : centré (splash) → en haut (accueil) ---
            AnimatedBuilder(
              animation: Listenable.merge([_logoIn, _move]),
              builder: (context, child) {
                final p = _move.value;
                final y = logoStartY + (logoEndY - logoStartY) * p;
                final scale = 1.45 - 0.45 * p;
                return Align(
                  alignment: Alignment(0, y),
                  child: Opacity(
                    opacity: _logoIn.value.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: scale * (0.85 + 0.15 * _logoIn.value),
                      child: child,
                    ),
                  ),
                );
              },
              child: const _Brand(height: logoH),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// LOGO + NOM
// ---------------------------------------------------------------------------

class _Brand extends StatelessWidget {
  const _Brand({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          kLogoAsset,
          width: height,
          height: height,
          fit: BoxFit.contain,
          color: Colors.white,
          colorBlendMode: BlendMode.srcIn,
          errorBuilder: (_, __, ___) => Icon(
            Icons.image_not_supported_outlined,
            color: Colors.white,
            size: height * 0.7,
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'SERA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.8,
            fontFamily: 'sans-serif',
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// IMAGE : emplacement + flottement
// ---------------------------------------------------------------------------

class _HeroSlot extends StatelessWidget {
  const _HeroSlot({required this.size, required this.loop});

  final double size;
  final Animation<double> loop;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: loop,
      builder: (context, _) {
        final a = loop.value * 2 * math.pi;
        final dy = math.sin(a) * 8;
        final tilt = math.sin(a) * 0.02;
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, dy),
                child: Transform.rotate(
                  angle: tilt,
                  child: SizedBox(
                    width: size * 0.94,
                    height: size * 0.94,
                    child: Image.asset(
                      kHeroImageAsset,
                      fit: BoxFit.contain,
                      // Visuel par défaut tant que l'image n'est pas fournie
                      errorBuilder: (_, __, ___) => DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.95),
                              Colors.white.withValues(alpha: 0.35),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _kBlueDeep.withValues(alpha: 0.25),
                              blurRadius: 40,
                              offset: const Offset(0, 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// TITRE, BOUTONS, ANIMATIONS
// ---------------------------------------------------------------------------

class _HeadlineLine extends StatelessWidget {
  const _HeadlineLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: GoogleFonts.manrope(
          color: _kInk,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          height: 1.15,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SeraPressScale(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: foreground,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.child,
    this.offset = const Offset(0, 0.5),
  });

  final Animation<double> animation;
  final Widget child;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position:
            Tween<Offset>(begin: offset, end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }
}

// ===========================================================================
// sera_ui
// ===========================================================================

const String kSeraLogoAsset = 'assets/images/logo_S.png';

const Color kSeraBlueDark = Color(0xFF14518A);
const Color kSeraBlueDeep = Color(0xFF2A6592);
const Color kSeraBlue = Color(0xFF86B1C6);
const Color kSeraInk = Color(0xFF111111);
const Color kSeraGrey = Color(0xFFEDEDEF);
const Color kSeraMuted = Color(0xFF8A8A8E);

// ---------------------------------------------------------------------------
// TRANSITION DE PAGE (fondu + glissement doux)
// ---------------------------------------------------------------------------

Route<T> seraRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 520),
    reverseTransitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(
        parent: anim,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

void seraSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1800),
      ),
    );
}

// ---------------------------------------------------------------------------
// APPARITION EN CASCADE
// ---------------------------------------------------------------------------

class SeraStagger extends StatelessWidget {
  const SeraStagger({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
  });

  final Animation<double> animation;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final begin = (0.28 + index * 0.07).clamp(0.0, 0.8);
    final end = (begin + 0.32).clamp(0.0, 1.0);
    final a = animation.drive(
      CurveTween(curve: Interval(begin, end, curve: Curves.easeOutCubic)),
    );
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// FOND : dégradé bleu + bulles qui dérivent doucement
// ---------------------------------------------------------------------------

class SeraBackdrop extends StatefulWidget {
  const SeraBackdrop({super.key});

  @override
  State<SeraBackdrop> createState() => _SeraBackdropState();
}

class _SeraBackdropState extends State<SeraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final a = _c.value * 2 * math.pi;
        return IgnorePointer(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [kSeraBlueDark, kSeraBlueDeep, Colors.white],
                    stops: [0.0, 0.38, 0.62],
                  ),
                ),
              ),
              Align(
                alignment: Alignment(-0.9 + math.sin(a) * 0.25, -0.85),
                child: const _Blob(size: 220, alpha: 0.10),
              ),
              Align(
                alignment: Alignment(0.95 + math.cos(a) * 0.15, -0.55),
                child: const _Blob(size: 150, alpha: 0.08),
              ),
              Align(
                alignment: Alignment(0.2 + math.sin(a + 2) * 0.3, -0.95),
                child: const _Blob(size: 90, alpha: 0.12),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MARQUE (logo + SERA)
// ---------------------------------------------------------------------------

class SeraBrandMini extends StatelessWidget {
  const SeraBrandMini({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          kSeraLogoAsset,
          width: 36,
          height: 36,
          fit: BoxFit.contain,
          color: Colors.white,
          colorBlendMode: BlendMode.srcIn,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.image_not_supported_outlined,
            size: 24,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'SERA',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.6,
            fontFamily: 'sans-serif',
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// COQUE DE PAGE : fond + en-tête + feuille blanche qui monte
// ---------------------------------------------------------------------------

class SeraAuthShell extends StatefulWidget {
  const SeraAuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.builder,
    this.headerExtra,
    this.headerBackground,
  });

  final String title;
  final String subtitle;
  final Widget? headerExtra;
  final String? headerBackground;

  /// Reçoit l'animation d'entrée (0 → 1) pour [SeraStagger].
  final Widget Function(BuildContext context, Animation<double> entrance)
      builder;

  @override
  State<SeraAuthShell> createState() => _SeraAuthShellState();
}

class _SeraAuthShellState extends State<SeraAuthShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _in;

  late final _headIn = _iv(0.0, 0.45);
  late final _sheetIn = _iv(0.10, 0.60);

  @override
  void initState() {
    super.initState();
    _in = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  Animation<double> _iv(double s, double e, [Curve c = Curves.easeOutCubic]) =>
      _in.drive(CurveTween(curve: Interval(s, e, curve: c)));

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    final header = FadeTransition(
      opacity: _headIn,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, -0.2), end: Offset.zero)
            .animate(_headIn),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 22),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (widget.headerBackground != null)
                Positioned(
                  right: -34,
                  bottom: -28,
                  width: 230,
                  height: 230,
                  child: IgnorePointer(
                    child: Image.asset(
                      widget.headerBackground!,
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                    ),
                  ),
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.headerExtra != null) ...[
                    Center(child: widget.headerExtra!),
                    const SizedBox(height: 14),
                  ],
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const SeraBackdrop(),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 20, 12),
                    child: Row(
                      children: [
                        if (Navigator.of(context).canPop())
                          _BackCircle(
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                        const Spacer(),
                        const SeraBrandMini(),
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: keyboardOpen
                        ? const SizedBox(width: double.infinity)
                        : header,
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: SizedBox.expand(
                          child: FadeTransition(
                            opacity: _sheetIn,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.22),
                                end: Offset.zero,
                              ).animate(_sheetIn),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(32),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: kSeraBlueDark.withValues(
                                        alpha: 0.18,
                                      ),
                                      blurRadius: 30,
                                      offset: const Offset(0, -8),
                                    ),
                                  ],
                                ),
                                child: SingleChildScrollView(
                                  keyboardDismissBehavior:
                                      ScrollViewKeyboardDismissBehavior.onDrag,
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    24,
                                    28,
                                    24,
                                    24 + bottomPad,
                                  ),
                                  child: widget.builder(context, _in),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackCircle extends StatelessWidget {
  const _BackCircle({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SeraPressScale(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.18),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CHAMP DE SAISIE
// ---------------------------------------------------------------------------

class SeraField extends StatefulWidget {
  const SeraField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<SeraField> createState() => _SeraFieldState();
}

class _SeraFieldState extends State<SeraField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;
  late bool _hidden = widget.obscure;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    final iconColor = _focused ? kSeraBlueDeep : kSeraMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            color: _focused ? kSeraBlueDeep : kSeraInk,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          child: Text(widget.label),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          focusNode: _focus,
          obscureText: widget.obscure && _hidden,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          cursorColor: kSeraBlueDeep,
          style: const TextStyle(
            color: kSeraInk,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: kSeraMuted, fontSize: 14),
            filled: true,
            fillColor: _focused ? const Color(0xFFF1F7FB) : kSeraGrey,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            prefixIcon: Icon(widget.icon, color: iconColor, size: 20),
            suffixIcon: widget.obscure
                ? IconButton(
                    splashRadius: 20,
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (c, a) =>
                          ScaleTransition(scale: a, child: c),
                      child: Icon(
                        _hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        key: ValueKey(_hidden),
                        color: iconColor,
                        size: 20,
                      ),
                    ),
                  )
                : null,
            enabledBorder: _border(Colors.transparent),
            focusedBorder: _border(kSeraBlueDeep, 1.6),
            errorBorder: _border(const Color(0xFFE5484D)),
            focusedErrorBorder: _border(const Color(0xFFE5484D), 1.6),
            errorStyle: const TextStyle(fontSize: 11.5, height: 1.2),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// BOUTONS
// ---------------------------------------------------------------------------

class SeraButton extends StatelessWidget {
  const SeraButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
    this.background = kSeraInk,
    this.foreground = Colors.white,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return SeraPressScale(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: loading
              ? SizedBox(
                  key: const ValueKey('load'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(foreground),
                  ),
                )
              : Text(
                  label,
                  key: const ValueKey('label'),
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}

class SeraPressScale extends StatefulWidget {
  const SeraPressScale({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<SeraPressScale> createState() => _SeraPressScaleState();
}

class _SeraPressScaleState extends State<SeraPressScale> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Lien texte bicolore, ex. « Efa manana kaonty ? **Miditra** ».
class SeraSwitchLink extends StatelessWidget {
  const SeraSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SeraPressScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text.rich(
          TextSpan(
            text: '$question ',
            style: const TextStyle(color: kSeraMuted, fontSize: 13),
            children: [
              TextSpan(
                text: action,
                style: const TextStyle(
                  color: kSeraBlueDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// VALIDATION (connexion et inscription)
// ---------------------------------------------------------------------------

String? _validateEmail(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return 'Ampidiro ny adiresy mailakao.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
    return 'Adiresy mailaka tsy mety.';
  }
  return null;
}

// ===========================================================================
// login_screen
// ===========================================================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onSuccess, this.onSignUp});

  /// Appelé après une connexion réussie (ex. aller à l'accueil).
  final VoidCallback? onSuccess;

  /// Par défaut : ouvre la page d'inscription.
  final VoidCallback? onSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validatePassword(String? v) {
    if ((v ?? '').isEmpty) return 'Ampidiro ny teny miafinao.';
    if (v!.length < 6) return 'Farafahakeliny 6 ny isan’ny litera.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _loading = true);

    try {
      await const SeraAuthApi().login(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      if (widget.onSuccess != null) {
        widget.onSuccess!();
      } else {
        Navigator.of(context).pushReplacement(seraRoute(const HomeScreen()));
      }
    } on SeraApiException catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      seraSnack(context, error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      seraSnack(context, 'Tsy afaka mifandray amin’ny serveur.');
    }
  }

  void _goSignUp() {
    if (widget.onSignUp != null) {
      widget.onSignUp!();
    } else {
      Navigator.of(context).pushReplacement(seraRoute(const SignUpScreen()));
    }
  }

  Future<void> _forgotPassword() async {
    final emailCtrl = TextEditingController(text: _email.text.trim());
    final codeCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    var stepReset = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Fanavaozana teny miafina'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Adiresy mailaka'),
              ),
              if (stepReset) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'Kaody fanamarinana'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Teny miafina vaovao'),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Ajanony'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  if (!stepReset) {
                    final res = await const SeraAuthApi().forgotPassword(
                      email: emailCtrl.text.trim(),
                    );
                    if (!ctx.mounted) return;
                    if (res['resetCode'] is String) {
                      codeCtrl.text = res['resetCode'] as String;
                    }
                    setDialog(() => stepReset = true);
                    if (mounted) {
                      seraSnack(context, res['message']?.toString() ?? 'Kaody nalefa.');
                    }
                  } else {
                    final res = await const SeraAuthApi().forgotPassword(
                      email: emailCtrl.text.trim(),
                      code: codeCtrl.text.trim(),
                      newPassword: passCtrl.text,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      seraSnack(context, res['message']?.toString() ?? 'Voaova ny teny miafina.');
                    }
                  }
                } on SeraApiException catch (e) {
                  if (mounted) seraSnack(context, e.message);
                } catch (_) {
                  if (mounted) seraSnack(context, 'Tsy afaka mifandray amin’ny serveur.');
                }
              },
              child: Text(stepReset ? 'Ovay' : 'Alefaso'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SeraAuthShell(
      title: 'Miditra',
      subtitle: 'Tonga soa indray! Midira amin’ny kaontinao mba hanohizana.',
      builder: (context, anim) => Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SeraStagger(
              animation: anim,
              index: 0,
              child: SeraField(
                label: 'Adiresy mailaka',
                hint: 'anarana@mailaka.com',
                icon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
            ),
            const SizedBox(height: 16),
            SeraStagger(
              animation: anim,
              index: 1,
              child: SeraField(
                label: 'Teny miafina',
                hint: '••••••••',
                icon: Icons.lock_outline_rounded,
                controller: _password,
                obscure: true,
                textInputAction: TextInputAction.done,
                validator: _validatePassword,
                onSubmitted: (_) => _submit(),
              ),
            ),
            SeraStagger(
              animation: anim,
              index: 2,
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _forgotPassword,
                  child: const Text(
                    'Hadino ny teny miafina?',
                    style: TextStyle(
                      color: kSeraBlueDeep,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SeraStagger(
              animation: anim,
              index: 3,
              child: SeraButton(
                label: 'Miditra',
                loading: _loading,
                onTap: _submit,
              ),
            ),
            const SizedBox(height: 18),
            SeraStagger(
              animation: anim,
              index: 4,
              child: SeraSwitchLink(
                question: 'Tsy mbola manana kaonty ve ianao?',
                action: 'Mamoròna kaonty vaovao',
                onTap: _goSignUp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===========================================================================
// signup_screen
// ===========================================================================

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.onSuccess, this.onLogin});

  /// Appelé après une inscription réussie.
  final VoidCallback? onSuccess;

  /// Par défaut : ouvre la page de connexion.
  final VoidCallback? onLogin;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _accepted = false;
  bool _loading = false;
  int _score = 0;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  int _computeScore(String p) {
    var s = 0;
    if (p.length >= 6) s++;
    if (p.length >= 10) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'[0-9]').hasMatch(p) || RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      s++;
    }
    return s;
  }

  String? _validateName(String? v) {
    if ((v ?? '').trim().length < 2) return 'Ampidiro ny anaranao.';
    return null;
  }

  String? _validatePhone(String? v) {
    final t = (v ?? '').replaceAll(RegExp(r'[\s.-]'), '');
    if (t.isEmpty) return null; // facultatif
    if (!RegExp(r'^(\+?261|0)?3[2-9][0-9]{7}$').hasMatch(t)) {
      return 'Laharana finday tsy mety.';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if ((v ?? '').length < 6) return 'Farafahakeliny 6 ny isan’ny litera.';
    return null;
  }

  String? _validateConfirm(String? v) {
    if (v != _password.text) return 'Tsy mitovy ny teny miafina.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      return;
    }
    if (!_accepted) {
      HapticFeedback.mediumImpact();
      seraSnack(context, 'Ekeo aloha ny Fepetra fampiasana.');
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _loading = true);

    try {
      await const SeraAuthApi().register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text,
        password: _password.text,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      if (widget.onSuccess != null) {
        widget.onSuccess!();
      } else {
        seraSnack(context, 'Voaforona soa aman-tsara ny kaontinao!');
        _goLogin();
      }
    } on SeraApiException catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      seraSnack(context, error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      seraSnack(context, 'Tsy afaka mifandray amin’ny serveur.');
    }
  }

  void _goLogin() {
    if (widget.onLogin != null) {
      widget.onLogin!();
    } else {
      Navigator.of(context).pushReplacement(seraRoute(const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SeraAuthShell(
      title: 'Mamoròna kaonty',
      subtitle: 'Miaraha amin’ny SERA mba hifandray tsy misy sakana.',
      builder: (context, anim) => Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SeraStagger(
              animation: anim,
              index: 0,
              child: SeraField(
                label: 'Anarana feno',
                hint: 'Ohatra: Rakoto Jean',
                icon: Icons.person_outline_rounded,
                controller: _name,
                keyboardType: TextInputType.name,
                validator: _validateName,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 1,
              child: SeraField(
                label: 'Adiresy mailaka',
                hint: 'anarana@mailaka.com',
                icon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 2,
              child: SeraField(
                label: 'Laharana finday (tsy voatery)',
                hint: '034 00 000 00',
                icon: Icons.phone_outlined,
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: _validatePhone,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SeraField(
                    label: 'Teny miafina',
                    hint: '••••••••',
                    icon: Icons.lock_outline_rounded,
                    controller: _password,
                    obscure: true,
                    validator: _validatePassword,
                    onChanged: (v) => setState(() => _score = _computeScore(v)),
                  ),
                  _StrengthMeter(score: _score),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 4,
              child: SeraField(
                label: 'Avereno ny teny miafina',
                hint: '••••••••',
                icon: Icons.lock_reset_rounded,
                controller: _confirm,
                obscure: true,
                textInputAction: TextInputAction.done,
                validator: _validateConfirm,
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(height: 16),
            SeraStagger(
              animation: anim,
              index: 5,
              child: _TermsCheck(
                accepted: _accepted,
                onChanged: (v) => setState(() => _accepted = v),
              ),
            ),
            const SizedBox(height: 18),
            SeraStagger(
              animation: anim,
              index: 6,
              child: SeraButton(
                label: 'Mamoròna kaonty',
                loading: _loading,
                onTap: _submit,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 7,
              child: SeraSwitchLink(
                question: 'Efa manana kaonty ve ianao?',
                action: 'Miditra',
                onTap: _goLogin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// JAUGE DE FORCE DU MOT DE PASSE
// ---------------------------------------------------------------------------

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.score});

  final int score;

  static const _colors = [
    Color(0xFFE0E0E3),
    Color(0xFFE5484D),
    Color(0xFFF5A524),
    kSeraBlueDeep,
    Color(0xFF30A46C),
  ];
  static const _labels = ['', 'Malemy', 'Antonony', 'Tsara', 'Mahery'];

  @override
  Widget build(BuildContext context) {
    final color = _colors[score];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    height: 5,
                    margin: EdgeInsets.only(right: i == 3 ? 0 : 5),
                    decoration: BoxDecoration(
                      color: i < score ? color : _colors[0],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 64,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                _labels[score],
                key: ValueKey(score),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CASE À COCHER ANIMÉE
// ---------------------------------------------------------------------------

class _TermsCheck extends StatelessWidget {
  const _TermsCheck({required this.accepted, required this.onChanged});

  final bool accepted;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onChanged(!accepted);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: accepted ? kSeraInk : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: accepted ? kSeraInk : kSeraMuted,
                width: 1.6,
              ),
            ),
            child: AnimatedScale(
              scale: accepted ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.check_rounded,
                  size: 16, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2),
              child: Text(
                'Manaiky ny Fepetra fampiasana sy ny Politikan’ny '
                'fiainana manokana aho.',
                style: TextStyle(color: kSeraMuted, fontSize: 12, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// about_screen
// ===========================================================================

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
      headerExtra: const _PulseHero(),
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
              'Inona no azonao atao amin’ny SERA?',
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
                  () => Navigator.of(context)
                      .push(seraRoute(const LoginScreen())),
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
      width: 150,
      height: 120,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final float = math.sin(_c.value * 2 * math.pi) * 4;
          return Stack(
            alignment: Alignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Builder(builder: (context) {
                  final t = (_c.value + i / 3) % 1;
                  return Transform.scale(
                    scale: 0.5 + t * 0.9,
                    child: Opacity(
                      opacity: (1 - t) * 0.4,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  );
                }),
              Transform.translate(
                offset: Offset(0, float),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.hearing_rounded,
                    color: kSeraBlueDeep,
                    size: 38,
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

  Future<void> _showTerms(BuildContext context) async {
    String title = 'Fepetra fampiasana';
    String body =
        'Amin’ny fanohizana, manaiky ny Fepetra fampiasana sy ny Politikan’ny fiainana manokana ianao.';
    try {
      final about = await const SeraAppApi().about();
      if (about['termsTitle'] is String) title = about['termsTitle'] as String;
      if (about['termsBody'] is String) body = about['termsBody'] as String;
    } catch (_) {}
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hidio'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WelcomeScreen(
      onToroLanana: () =>
          Navigator.of(context).push(seraRoute(const AboutScreen())),
      onInscription: () =>
          Navigator.of(context).push(seraRoute(const SignUpScreen())),
      onMiditra: () =>
          Navigator.of(context).push(seraRoute(const LoginScreen())),
      onTerms: () => _showTerms(context),
    );
  }
}

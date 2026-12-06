import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/sera_app_api.dart';
import 'alert_screen.dart';
import 'conversation_screen.dart';
import 'notification_screen.dart';
import 'parametre_screen.dart';
import 'sign_screen.dart';
import 'subtitles_screen.dart' as subtitles;
import 'visual_screen.dart';

// ---------------------------------------------------------------------------
// STYLE
// ---------------------------------------------------------------------------

/// Logo sans fond (PNG transparent).
const String _kLogo = 'assets/images/logo_S.png';

/// Ancien logo, affiché tant que le PNG n'est pas ajouté au projet.
const String _kLogoFallback = 'assets/images/logo_S.jpg';

const Color _kBlueDark = Color(0xFF14518A);
const Color _kBlueDeep = Color(0xFF2A6592);
const Color _kBlueSera = Color(0xFF86B1C6);
const Color _kBlueSoft = Color(0xFFEAF3F8);
const Color _kInk = Color(0xFF0F2A43);
const Color _kMuted = Color(0xFF7C8A97);
const Color _kLine = Color(0xFFE3EAF0);

const double _kCardRadius = 28;
const double _kCardHeight = 236;

// ---------------------------------------------------------------------------
// DONNÉES : les 5 fonctionnalités de SERA
// ---------------------------------------------------------------------------

class _Feature {
  const _Feature({
    required this.title,
    required this.navLabel,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.image,
    required this.page,
    required this.tags,
    required this.colors,
  });

  final String title;
  final String navLabel;
  final String subtitle;
  final String description;
  final IconData icon;

  /// Image de fond de la carte (remplaçable par une vraie photo).
  final String image;
  final Widget page;
  final List<String> tags;

  /// Dégradé de secours si l'image est absente.
  final List<Color> colors;
}

const List<String> _filters = [
  'Rehetra',
  'Tiana',
  'Feo',
  'Soratra',
  'Fampandrenesana',
  'Sary',
];

final List<_Feature> _features = [
  _Feature(
    title: 'Resaka',
    navLabel: 'Feo',
    subtitle: 'Feo ⇄ Soratra',
    description:
        'Mitenena, dia soratan’ny SERA. Manorata, dia vakin’ny SERA mafy ho anao.',
    icon: Icons.record_voice_over_rounded,
    image: 'assets/images/conversation.jpg',
    page: const ConversationScreen(),
    tags: const ['Feo', 'Soratra'],
    colors: const [Color(0xFF14518A), Color(0xFF2F7DB0)],
  ),
  _Feature(
    title: 'Soratra mivantana',
    navLabel: 'Soratra',
    subtitle: 'Lahatsoratra mivantana',
    description:
        'Avadika ho lahatsoratra miseho avy hatrany ny teny re manodidina anao.',
    icon: Icons.subtitles_rounded,
    image: 'assets/images/sous-tittre.png',
    page: const subtitles.HomeScreen(),
    tags: const ['Soratra', 'Feo'],
    colors: const [Color(0xFF1B5E9A), Color(0xFF4A94C4)],
  ),
  _Feature(
    title: 'Fampandrenesana',
    navLabel: 'Fanairana',
    subtitle: 'Feo → hovitrovitra',
    description:
        'Lakolosy, fanairana, anjomara: mampandre anao amin’ny hovitrovitra sy jiro ny SERA.',
    icon: Icons.notifications_active_rounded,
    image: 'assets/images/alerte.jpg',
    page: const AlertScreen(),
    tags: const ['Fampandrenesana'],
    colors: const [Color(0xFF0F4676), Color(0xFF2A6592)],
  ),
  _Feature(
    title: 'Tenin’ny tanana',
    navLabel: 'Tan-tanana',
    subtitle: 'Abidia amin’ny rantsantanana',
    description:
        'Ianaro ny abidia amin’ny rantsantanana mba hanoratra teny amin’ny tanana.',
    icon: Icons.abc_rounded,
    image: 'assets/images/signs.jpg',
    page: const SignScreen(),
    tags: const ['Sary'],
    colors: const [Color(0xFF2A6592), Color(0xFF4F9AC4)],
  ),
  _Feature(
    title: 'Fifandraisana amin’ny sary',
    navLabel: 'Sary',
    subtitle: 'Sary famantarana',
    description:
        'Mifandraisa amin’ny alalan’ny sary famantarana rehefa tsy ampy ny teny.',
    icon: Icons.image_rounded,
    image: 'assets/images/comminication-vi.jpg',
    page: const VisualScreen(),
    tags: const ['Sary'],
    colors: const [Color(0xFF1A5C8E), Color(0xFF3F88B5)],
  ),
];

Route<void> _route(Widget page) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) {
      final c = CurvedAnimation(
        parent: anim,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: c,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(c),
          child: child,
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// ÉCRAN D'ACCUEIL
// ---------------------------------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _in;
  late final AnimationController _float;
  late final CurvedAnimation _topIn;
  late final CurvedAnimation _greetIn;
  late final CurvedAnimation _chipsIn;
  late final CurvedAnimation _navIn;

  String _filter = 'Rehetra';
  int _nav = 0;
  final Set<int> _fav = {};
  bool _hasUnreadNotifications = true;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _in = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..forward();
    _topIn = _interval(0.00, 0.40);
    _greetIn = _interval(0.12, 0.52);
    _chipsIn = _interval(0.24, 0.62);
    _navIn = _interval(0.55, 1.00);
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    try {
      final data = await const SeraAppApi().features();
      if (!mounted) return;
      final favs = data['favorites'];
      final unread = data['unreadNotifications'];
      setState(() {
        if (favs is List) {
          _fav
            ..clear()
            ..addAll(favs.whereType<num>().map((e) => e.toInt()));
        }
        if (unread is num) {
          _hasUnreadNotifications = unread.toInt() > 0;
        }
      });
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Charge les images à l'avance pour éviter tout clignotement.
    if (_precached) return;
    _precached = true;
    for (final f in _features) {
      precacheImage(AssetImage(f.image), context, onError: (_, __) {});
    }
  }

  @override
  void dispose() {
    _topIn.dispose();
    _greetIn.dispose();
    _chipsIn.dispose();
    _navIn.dispose();
    _in.dispose();
    _float.dispose();
    super.dispose();
  }

  CurvedAnimation _interval(double start, double end) => CurvedAnimation(
        parent: _in,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );

  Widget _reveal(Animation<double> a, Widget child) {
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  }

  List<int> get _visible => [
        for (var i = 0; i < _features.length; i++)
          if (_filter == 'Rehetra' ||
              (_filter == 'Tiana' && _fav.contains(i)) ||
              _features[i].tags.contains(_filter))
            i,
      ];

  void _open(int i) {
    HapticFeedback.selectionClick();
    setState(() => _nav = i);
    Navigator.of(context).push(_route(_features[i].page));
  }

  Future<void> _toggleFav(int i) async {
    HapticFeedback.lightImpact();
    setState(() {
      if (!_fav.remove(i)) _fav.add(i);
    });
    try {
      final data = await const SeraAppApi().favorites(featureId: i);
      final favs = data['favorites'];
      if (mounted && favs is List) {
        setState(() {
          _fav
            ..clear()
            ..addAll(favs.whereType<num>().map((e) => e.toInt()));
        });
      }
    } catch (_) {}
  }

  void _setFilter(String f) {
    HapticFeedback.selectionClick();
    setState(() => _filter = f);
  }

  Widget _chips() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = _filters[i];
          return _FilterChip(
            label: f,
            favorite: f == 'Tiana',
            selected: _filter == f,
            onTap: () => _setFilter(f),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    final visible = _visible;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _SoftBackdrop(),
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    children: [
                      // ► BARRE DU HAUT
                      _reveal(
                        _topIn,
                        _TopBar(
                          hasUnread: _hasUnreadNotifications,
                          onNotifications: () async {
                            await Navigator.of(context)
                                .push(_route(const NotificationScreen()));
                            _loadHomeData();
                          },
                          onSettings: () => Navigator.of(context)
                              .push(_route(const ParametreScreen())),
                        ),
                      ),

                      // ► CONTENU QUI DÉFILE
                      Expanded(
                        child: CustomScrollView(
                          physics: const BouncingScrollPhysics(),
                          slivers: [
                            SliverToBoxAdapter(
                              child: _reveal(_greetIn, const _Greeting()),
                            ),
                            SliverPersistentHeader(
                              pinned: true,
                              delegate: _ChipsHeader(
                                child: _reveal(_chipsIn, _chips()),
                              ),
                            ),
                            if (visible.isEmpty)
                              const SliverFillRemaining(
                                hasScrollBody: false,
                                child: _EmptyState(),
                              )
                            else
                              SliverPadding(
                                padding: EdgeInsets.fromLTRB(
                                  20,
                                  8,
                                  20,
                                  120 + bottomSafe,
                                ),
                                sliver: SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, order) {
                                      final i = visible[order];
                                      return _Stagger(
                                        key: ValueKey('$_filter-$i'),
                                        order: order,
                                        child: _FeatureCard(
                                          feature: _features[i],
                                          drift: _float,
                                          phase: i * 1.3,
                                          favorite: _fav.contains(i),
                                          onFavorite: () => _toggleFav(i),
                                          onOpen: () => _open(i),
                                        ),
                                      );
                                    },
                                    childCount: visible.length,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ► BARRE DU BAS FLOTTANTE
            Positioned(
              left: 20,
              right: 20,
              bottom: 14 + bottomSafe,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1.6),
                      end: Offset.zero,
                    ).animate(_navIn),
                    child: FadeTransition(
                      opacity: _navIn,
                      child: _BottomPill(selected: _nav, onTap: _open),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SALUTATION
// ---------------------------------------------------------------------------

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Salama',
            style: TextStyle(
              color: _kBlueDark,
              fontSize: 42,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.4,
              height: 1.1,
            ),
          ),
          SizedBox(height: 2),
          Text(
            'Tonga soa eto',
            style: TextStyle(
              color: _kInk,
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Inona no ilainao androany?',
            style: TextStyle(
              color: _kMuted,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// EN-TÊTE ÉPINGLÉ (puces de filtre)
// ---------------------------------------------------------------------------

class _ChipsHeader extends SliverPersistentHeaderDelegate {
  _ChipsHeader({required this.child});

  final Widget child;

  @override
  double get minExtent => 60;

  @override
  double get maxExtent => 60;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: overlapsContent
            ? Colors.white.withValues(alpha: 0.96)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: overlapsContent ? _kLine : Colors.transparent,
          ),
        ),
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _ChipsHeader oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// FOND DOUX
// ---------------------------------------------------------------------------

class _SoftBackdrop extends StatelessWidget {
  const _SoftBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_kBlueSoft, Colors.white],
            stops: [0.0, 0.38],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-1.1, -0.3),
              radius: 0.9,
              colors: [
                _kBlueSera.withValues(alpha: 0.22),
                _kBlueSera.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BARRE DU HAUT
// ---------------------------------------------------------------------------

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onNotifications,
    required this.onSettings,
    this.hasUnread = true,
  });

  final VoidCallback onNotifications;
  final VoidCallback onSettings;
  final bool hasUnread;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        children: [
          const _BrandMini(),
          const Spacer(),
          _CircleBtn(
            icon: Icons.notifications_none_rounded,
            label: 'Notifications',
            dot: hasUnread,
            onTap: onNotifications,
          ),
          const SizedBox(width: 10),
          _CircleBtn(
            icon: Icons.settings_outlined,
            label: 'Paramètres',
            onTap: onSettings,
          ),
        ],
      ),
    );
  }
}

class _BrandMini extends StatelessWidget {
  const _BrandMini();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          _kLogo,
          width: 36,
          height: 36,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Image.asset(
            _kLogoFallback,
            width: 36,
            height: 36,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.hearing_rounded,
              size: 24,
              color: _kBlueDeep,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'SERA',
          style: TextStyle(
            color: _kBlueDark,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
          ),
        ),
      ],
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.dot = false,
  });

  final IconData icon;

  /// Nom du bouton (info-bulle et lecteurs d'écran).
  final String label;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: _Press(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.9),
            border: Border.all(color: _kLine),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: _kInk),
              if (dot)
                Positioned(
                  top: 11,
                  right: 12,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _kBlueDeep,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.favorite = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool favorite;

  @override
  Widget build(BuildContext context) {
    return _Press(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? _kBlueDark : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? _kBlueDark : _kLine),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (favorite) ...[
              const _OutlinedHeart(size: 15),
              const SizedBox(width: 6),
            ],
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 260),
              style: TextStyle(
                color: selected ? Colors.white : _kInk,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CARTE DE FONCTIONNALITÉ (image en fond)
// ---------------------------------------------------------------------------

class _Stagger extends StatelessWidget {
  const _Stagger({super.key, required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + order * 110),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 36 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.feature,
    required this.drift,
    required this.phase,
    required this.favorite,
    required this.onFavorite,
    required this.onOpen,
  });

  final _Feature feature;
  final Animation<double> drift;
  final double phase;
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final base = feature.colors.first;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: _Press(
        onTap: onOpen,
        child: Container(
          height: _kCardHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_kCardRadius),
            boxShadow: [
              BoxShadow(
                color: base.withValues(alpha: 0.28),
                blurRadius: 26,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_kCardRadius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Image de fond, avec un très lent mouvement de zoom
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: drift,
                    builder: (context, child) {
                      final a = drift.value * 2 * math.pi + phase;
                      return Transform.translate(
                        offset: Offset(math.sin(a) * 6, math.cos(a) * 3),
                        child: Transform.scale(
                          scale: 1.10 + math.sin(a) * 0.03,
                          child: child,
                        ),
                      );
                    },
                    child: Image.asset(
                      feature.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: feature.colors,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Voile bleu pour garder le texte lisible
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        base.withValues(alpha: 0.88),
                        base.withValues(alpha: 0.50),
                        base.withValues(alpha: 0.05),
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        base.withValues(alpha: 0.55),
                      ],
                      stops: const [0.45, 1.0],
                    ),
                  ),
                ),

                // Contenu
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _GlassSquare(icon: feature.icon),
                          const Spacer(),
                          _HeartBtn(active: favorite, onTap: onFavorite),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        feature.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.only(right: 56),
                        child: Text(
                          feature.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _GlassPill(text: feature.subtitle),
                          const Spacer(),
                          _ArrowBtn(onTap: onOpen),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassSquare extends StatelessWidget {
  const _GlassSquare({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Icon(icon, size: 24, color: Colors.white),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ArrowBtn extends StatelessWidget {
  const _ArrowBtn({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.arrow_outward_rounded,
          size: 20,
          color: _kBlueDark,
        ),
      ),
    );
  }
}

class _HeartBtn extends StatelessWidget {
  const _HeartBtn({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: active ? 'Retirer des favoris' : 'Ajouter aux favoris',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? Colors.white : Colors.white.withValues(alpha: 0.20),
            border: Border.all(
              color: Colors.white.withValues(alpha: active ? 0 : 0.25),
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            transitionBuilder: (c, a) => ScaleTransition(
              scale: a.drive(CurveTween(curve: Curves.easeOutBack)),
              child: c,
            ),
            child: active
                ? const _OutlinedHeart(key: ValueKey(true), size: 21)
                : const Icon(
                    Icons.favorite_border_rounded,
                    key: ValueKey(false),
                    size: 19,
                    color: Colors.white,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Cœur « favori » : intérieur blanc, contour noir.
class _OutlinedHeart extends StatelessWidget {
  const _OutlinedHeart({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.favorite_rounded, size: size, color: Colors.white),
        Icon(Icons.favorite_border_rounded, size: size, color: Colors.black),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 100),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border_rounded, size: 52, color: _kBlueSera),
            SizedBox(height: 10),
            Text(
              'Aucun favori pour le moment',
              style: TextStyle(
                color: _kInk,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Touchez le ♥ d’une carte pour l’ajouter ici.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _kMuted, fontSize: 12.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BARRE DU BAS : verre dépoli, l'onglet actif s'élargit
// ---------------------------------------------------------------------------

class _BottomPill extends StatelessWidget {
  const _BottomPill({required this.selected, required this.onTap});

  final int selected;
  final ValueChanged<int> onTap;

  static const double _collapsed = 48;

  @override
  Widget build(BuildContext context) {
    final n = _features.length;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: _kBlueDark.withValues(alpha: 0.20),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 68,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final expanded = c.maxWidth - _collapsed * (n - 1);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < n; i++)
                      _NavItem(
                        icon: _features[i].icon,
                        label: _features[i].navLabel,
                        selected: selected == i,
                        width: selected == i ? expanded : _collapsed,
                        onTap: () => onTap(i),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Press(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        width: width,
        height: 48,
        decoration: BoxDecoration(
          color: selected ? _kBlueDark : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                left: 13,
                top: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      icon,
                      key: ValueKey(selected),
                      size: 22,
                      color: selected ? Colors.white : _kMuted,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 42,
                top: 0,
                bottom: 0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: selected ? 1 : 0,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// EFFET D'APPUI
// ---------------------------------------------------------------------------

class _Press extends StatefulWidget {
  const _Press({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_Press> createState() => _PressState();
}

class _PressState extends State<_Press> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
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
        scale: _down ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

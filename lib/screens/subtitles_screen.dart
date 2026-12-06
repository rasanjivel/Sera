import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../services/sera_app_api.dart';

// Palette volontairement sobre : noir, gris, blanc + un seul accent.
const _ink = Color(0xFF111111);
const _grey = Color(0xFF8A8A93);
const _line = Color(0xFFEDEDEF);
const _fill = Color(0xFFF4F4F5);
const _accent = Color(0xFFFF5A47);

// Tons neutres pour les miniatures (remplacés par de vraies images via imageUrl).
const _charcoal = <Color>[Color(0xFF4A4A50), Color(0xFF17171A)];
const _stone = <Color>[Color(0xFF9A9186), Color(0xFF4C463E)];
const _slate = <Color>[Color(0xFF8E98A1), Color(0xFF3F464D)];
const _sand = <Color>[Color(0xFFBDB4A8), Color(0xFF6E665B)];

// ───────────────────────── Données ─────────────────────────

class _Cat {
  final String label;
  final IconData icon;
  const _Cat(this.label, this.icon);
}

const _cats = <_Cat>[
  _Cat('Récentes', Icons.schedule),
  _Cat('Populaires', Icons.trending_up),
  _Cat('Actualité', Icons.newspaper),
  _Cat('Santé', Icons.favorite_border),
  _Cat('Éducation', Icons.school_outlined),
  _Cat('Sport', Icons.sports_soccer),
  _Cat('Culture', Icons.theater_comedy),
  _Cat('Société', Icons.groups_outlined),
  _Cat('Météo', Icons.cloud_outlined),
  _Cat('Enregistrées', Icons.bookmark_border),
];

class _Caption {
  final Duration start;
  final Duration end;
  final String text;
  const _Caption(this.start, this.end, this.text);
}

class _Video {
  final String id;
  final String title;
  final String cat;
  final String duration;
  final int minutesAgo;
  final int views;
  final IconData icon;
  final List<Color> colors;
  final bool featured;
  final String? imageUrl;
  final String? videoUrl;
  final List<_Caption> captions;
  const _Video(this.id, this.title, this.cat, this.duration, this.minutesAgo,
      this.views, this.icon, this.colors,
      {this.featured = false,
      this.imageUrl,
      this.videoUrl,
      this.captions = const []});
}

const _videos = <_Video>[
  _Video('seed-1', "Journal en langue des signes : l'essentiel de la semaine",
      'Actualité', '4:12', 35, 12400, Icons.newspaper, _charcoal,
      featured: true),
  _Video('seed-2', 'Nouveau service d\'urgence par SMS pour les sourds',
      'Société', '2:50', 120, 9800, Icons.sms_outlined, _stone,
      featured: true),
  _Video('seed-3', 'Campagne de vaccination : lieux et horaires', 'Santé',
      '3:20', 300, 15200, Icons.vaccines_outlined, _slate,
      featured: true),
  _Video('seed-4', 'Météo de la semaine : pluies et vents forts', 'Météo',
      '1:45', 60, 7300, Icons.thunderstorm_outlined, _slate),
  _Video('seed-5', 'Rentrée scolaire : les droits des élèves sourds',
      'Éducation', '5:30', 1500, 6100, Icons.school_outlined, _sand),
  _Video('seed-6', 'Football : le résumé du dernier match', 'Sport', '3:05',
      220, 21800, Icons.sports_soccer, _charcoal),
  _Video('seed-7', 'Festival de théâtre en langue des signes', 'Culture',
      '4:48', 2900, 5400, Icons.theater_comedy, _stone),
  _Video('seed-8', 'Élections locales : ce qu\'il faut savoir', 'Actualité',
      '6:40', 4300, 11700, Icons.how_to_vote_outlined, _slate),
  _Video('seed-9', 'Apprendre l\'alphabet signé en 5 minutes', 'Éducation',
      '5:00', 7200, 33500, Icons.sign_language, _sand),
  _Video('seed-10', 'Mal de dos : 5 exercices simples', 'Santé', '2:35', 8600,
      14100, Icons.self_improvement, _stone),
  _Video('seed-11', 'Accessibilité : sous-titres dans les mairies', 'Société',
      '3:55', 10000, 4200, Icons.account_balance_outlined, _charcoal),
  _Video('seed-12', 'Cyclone : consignes de sécurité à suivre', 'Météo', '2:10',
      12000, 28900, Icons.warning_amber_rounded, _slate),
];

String _ago(int m) {
  if (m < 60) return 'il y a $m min';
  if (m < 1440) return 'il y a ${m ~/ 60} h';
  return 'il y a ${m ~/ 1440} j';
}

String _views(int v) =>
    v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k vues' : '$v vues';

String _norm(String s) {
  const from = 'àâäéèêëîïôöùûüç';
  const to = 'aaaeeeeiioouuuc';
  var r = s.toLowerCase();
  for (var i = 0; i < from.length; i++) {
    r = r.replaceAll(from[i], to[i]);
  }
  return r;
}

// ───────────────────────── Écran d'accueil ─────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  final _focus = FocusNode();
  final _page = PageController(viewportFraction: .92);
  final Set<String> _saved = {};
  List<_Video> _apiVideos = [];

  String _cat = 'Récentes';
  String _query = '';
  int _featIndex = 0;

  bool get _searching => _query.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    try {
      final data = await const SeraAppApi().subtitleVideos(
        cat: _cat,
        query: _query,
      );
      final videos = data['videos'];
      if (!mounted || videos is! List) return;
      setState(() {
        _apiVideos = videos.whereType<Map>().map((video) {
          final colors = [
            video['colors'] is List
                ? Color((video['colors'] as List).first as int)
                : _charcoal.first,
            video['colors'] is List && (video['colors'] as List).length > 1
                ? Color((video['colors'] as List)[1] as int)
                : _charcoal.last,
          ];
          return _Video(
            video['id']?.toString() ?? 'video',
            video['title']?.toString() ?? '',
            video['cat']?.toString() ?? 'Actualité',
            video['duration']?.toString() ?? '0:00',
            (video['minutesAgo'] as num?)?.toInt() ?? 0,
            (video['views'] as num?)?.toInt() ?? 0,
            Icons.subtitles_rounded,
            colors,
            featured: video['featured'] == true,
            imageUrl: (video['thumbnailUrl'] ?? video['imageUrl'])?.toString(),
            videoUrl: video['videoUrl']?.toString(),
            captions: video['transcript'] is List
                ? (video['transcript'] as List)
                    .whereType<Map>()
                    .map((caption) {
                      final start = (caption['startMs'] as num?)?.toInt() ?? 0;
                      final end = (caption['endMs'] as num?)?.toInt() ?? start;
                      return _Caption(
                        Duration(milliseconds: start),
                        Duration(milliseconds: end),
                        caption['text']?.toString() ?? '',
                      );
                    })
                    .where((caption) => caption.text.isNotEmpty)
                    .toList()
                : const [],
          );
        }).toList();
        _saved
          ..clear()
          ..addAll((data['savedIds'] as List? ?? const []).whereType<String>());
      });
    } catch (_) {}
  }

  List<_Video> get _list {
    final q = _norm(_query.trim());
    var l = _apiVideos.isNotEmpty
        ? List<_Video>.from(_apiVideos)
        : List<_Video>.from(_videos);
    if (q.isNotEmpty) {
      return l.where((v) => _norm(v.title).contains(q)).toList();
    }
    if (_cat == 'Récentes') {
      l.sort((a, b) => a.minutesAgo.compareTo(b.minutesAgo));
    } else if (_cat == 'Populaires') {
      l.sort((a, b) => b.views.compareTo(a.views));
    } else if (_cat == 'Enregistrées') {
      l = l.where((v) => _saved.contains(v.id)).toList();
    } else {
      l = l.where((v) => v.cat == _cat).toList();
    }
    return l;
  }

  void _reloadApi() {
    _loadVideos();
  }

  void _toggleSave(_Video v) {
    setState(() {
      if (!_saved.remove(v.id)) _saved.add(v.id);
    });
    const SeraAppApi().subtitleSaved(id: v.id);
  }

  void _open(_Video v) {
    const SeraAppApi().subtitleVideoView(v.id);
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => _VideoPage(video: v),
        transitionsBuilder: (_, a, __, c) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
          child: SlideTransition(
            position: Tween(begin: const Offset(0, .06), end: Offset.zero)
                .animate(
                    CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: c,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focus.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    final featured = (_apiVideos.isNotEmpty ? _apiVideos : _videos)
        .where((v) => v.featured)
        .toList();
    final sectionTitle = _searching
        ? '${list.length} résultat${list.length > 1 ? 's' : ''}'
        : (_cat == 'Récentes' || _cat == 'Populaires'
            ? 'Vidéos ${_cat.toLowerCase()}'
            : _cat);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Retour à l’accueil',
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: IconButton.styleFrom(
                      backgroundColor: _fill,
                      foregroundColor: _ink,
                      fixedSize: const Size(44, 44),
                      side: const BorderSide(color: _line),
                      shape: const CircleBorder(),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _searchBar()),
                ],
              ),
            ),
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Align(
                          key: ValueKey(_searching),
                          alignment: Alignment.centerLeft,
                          child: Text(_searching ? 'Recherche' : 'Découvrir',
                              style: const TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.8,
                                  color: _ink)),
                        ),
                      ),
                    ),
                  ),
                  if (!_searching) ...[
                    SliverToBoxAdapter(child: _featured(featured)),
                    SliverToBoxAdapter(child: _heading('Catégories')),
                    SliverToBoxAdapter(child: _categories()),
                  ],
                  SliverToBoxAdapter(
                    child: _heading(sectionTitle,
                        action: (!_searching && _cat != 'Récentes')
                            ? 'Tout voir'
                            : null),
                  ),
                  if (list.isEmpty)
                    SliverToBoxAdapter(
                        child: _Empty(
                            text: _cat == 'Enregistrées' && !_searching
                                ? 'Aucune vidéo enregistrée'
                                : 'Aucune vidéo trouvée'))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 20,
                          childAspectRatio: .74,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => _Appear(
                            key: ValueKey('$_cat|$_query|${list[i].title}'),
                            index: i,
                            child: _VideoCard(
                              video: list[i],
                              saved: _saved.contains(list[i].title),
                              onTap: () => _open(list[i]),
                              onSave: () => _toggleSave(list[i]),
                            ),
                          ),
                          childCount: list.length,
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

  // ── barre de recherche (seul élément fixe en haut) ──
  Widget _searchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      height: 52,
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: _focus.hasFocus ? _ink : Colors.transparent, width: 1.4),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.search_rounded, color: _ink, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              onChanged: (v) {
                setState(() => _query = v);
                _reloadApi();
              },
              style: const TextStyle(fontSize: 15),
              decoration: const InputDecoration(
                hintText: 'Rechercher une vidéo, un sujet…',
                hintStyle: TextStyle(color: _grey, fontSize: 15),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: _query.isEmpty
                ? const SizedBox(width: 16, key: ValueKey('empty'))
                : IconButton(
                    key: const ValueKey('clear'),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => setState(() {
                      _query = '';
                      _searchCtrl.clear();
                    }),
                  ),
          ),
        ],
      ),
    );
  }

  // ── carrousel « à la une » ──
  Widget _featured(List<_Video> items) {
    return Column(
      children: [
        SizedBox(
          height: 250,
          child: PageView.builder(
            controller: _page,
            itemCount: items.length,
            onPageChanged: (i) => setState(() => _featIndex = i),
            itemBuilder: (_, i) =>
                _FeaturedCard(video: items[i], onTap: () => _open(items[i])),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < items.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _featIndex ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _featIndex ? _ink : const Color(0xFFD9D9DE),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _heading(String t, {String? action}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Align(
                key: ValueKey(t),
                alignment: Alignment.centerLeft,
                child: Text(t,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _ink)),
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: () => setState(() => _cat = 'Récentes'),
              child: Text(action,
                  style: const TextStyle(fontSize: 13, color: _grey)),
            ),
        ],
      ),
    );
  }

  // ── catégories ──
  Widget _categories() {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final c = _cats[i];
          final sel = _cat == c.label;
          return _Pressable(
            onTap: () {
              setState(() => _cat = c.label);
              _reloadApi();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              width: 84,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border:
                    Border.all(color: sel ? _ink : _line, width: sel ? 1.6 : 1),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: sel ? .10 : .04),
                      blurRadius: 12,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sel ? _ink : _fill,
                    ),
                    child: Icon(c.icon,
                        size: 21, color: sel ? Colors.white : _ink),
                  ),
                  const SizedBox(height: 8),
                  Text(c.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ───────────────────────── Cartes ─────────────────────────

class _FeaturedCard extends StatelessWidget {
  final _Video video;
  final VoidCallback onTap;
  const _FeaturedCard({required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Widget layer(double angle, double op) => Transform.rotate(
          angle: angle,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              color: video.colors.first.withValues(alpha: op),
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      child: _Pressable(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            layer(-.025, .25),
            layer(.02, .45),
            ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Thumb(video: video, iconSize: 120),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Color(0xB3000000)],
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  const Positioned(top: 14, right: 14, child: _CcBadge()),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('À LA UNE',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1)),
                        ),
                        const SizedBox(height: 8),
                        Text(video.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                height: 1.2)),
                        const SizedBox(height: 4),
                        Text(
                            'Vidéo sous-titrée · ${video.duration} · ${_ago(video.minutesAgo)}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ],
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

class _VideoCard extends StatelessWidget {
  final _Video video;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onSave;
  const _VideoCard({
    required this.video,
    required this.saved,
    required this.onTap,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Thumb(video: video, iconSize: 64),
                  const Positioned(top: 8, left: 8, child: _CcBadge()),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: onSave,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .92),
                            shape: BoxShape.circle),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (c, a) =>
                              ScaleTransition(scale: a, child: c),
                          child: Icon(
                              saved ? Icons.bookmark : Icons.bookmark_border,
                              key: ValueKey(saved),
                              size: 17,
                              color: _ink),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .9),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: _ink, size: 28),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(video.duration,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(video.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: _ink)),
          const SizedBox(height: 3),
          Text('${video.cat} · ${_ago(video.minutesAgo)}',
              style: const TextStyle(fontSize: 11.5, color: _grey)),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final _Video video;
  final double iconSize;
  const _Thumb({required this.video, required this.iconSize});

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: video.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
          child: Icon(video.icon, size: iconSize, color: Colors.white24)),
    );
    if (video.imageUrl == null) return fallback;
    return SizedBox.expand(
      child: Image.network(
        video.imageUrl!,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return fallback;
        },
      ),
    );
  }
}

class _CcBadge extends StatelessWidget {
  const _CcBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .92),
          borderRadius: BorderRadius.circular(7)),
      child: const Text('CC',
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w900, color: _ink)),
    );
  }
}

class _Empty extends StatelessWidget {
  final String text;
  const _Empty({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 56, color: Colors.black26),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: _grey)),
        ],
      ),
    );
  }
}

// ───────────────────────── Lecteur avec sous-titres ─────────────────────────

class _VideoPage extends StatefulWidget {
  final _Video video;
  const _VideoPage({required this.video});
  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  VideoPlayerController? _controller;
  bool _playing = false;
  bool _loading = false;
  bool _showCaptions = true;
  double _capSize = 18;
  String? _videoError;

  @override
  void initState() {
    super.initState();
    final videoUrl = widget.video.videoUrl;
    if (videoUrl != null && videoUrl.isNotEmpty) {
      _initializeVideo(videoUrl);
    }
  }

  Future<void> _initializeVideo(String videoUrl) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _videoError = null;
    });
    await _controller?.dispose();
    _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    _controller!.addListener(_handleVideo);
    try {
      await _controller!.initialize();
      await _controller!.setLooping(true);
      if (mounted) setState(() => _loading = false);
    } catch (_) {
      await _controller?.dispose();
      _controller = null;
      if (mounted) {
        setState(() {
          _loading = false;
          _videoError = 'Vidéo indisponible sur cet appareil.';
        });
      }
    }
  }

  void _handleVideo() {
    if (!mounted) return;
    final isPlaying = _controller?.value.isPlaying ?? false;
    if (isPlaying != _playing) {
      setState(() => _playing = isPlaying);
    } else if (_showCaptions) {
      setState(() {});
    }
  }

  Future<void> _togglePlaying() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_handleVideo);
    _controller?.dispose();
    super.dispose();
  }

  List<_Caption> get _captionList {
    if (widget.video.captions.isNotEmpty) return widget.video.captions;
    return const [
      _Caption(Duration.zero, Duration(seconds: 6),
          'Bonjour et bienvenue dans cette vidéo en langue des signes.'),
      _Caption(Duration(seconds: 6), Duration(seconds: 14),
          'Voici les informations essentielles du moment.'),
      _Caption(Duration(seconds: 14), Duration(seconds: 24),
          'Cette leçon est accompagnée de sous-titres.'),
    ];
  }

  _Caption? get _currentCaption {
    final position = _controller?.value.position ?? Duration.zero;
    for (final caption in _captionList) {
      if (position >= caption.start && position < caption.end) return caption;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.video;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _Pressable(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: _line),
                  ),
                  child: const Icon(Icons.arrow_back, size: 20, color: _ink),
                ),
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_controller?.value.isInitialized ?? false)
                      AspectRatio(
                        aspectRatio: _controller!.value.aspectRatio,
                        child: VideoPlayer(_controller!),
                      )
                    else
                      _Thumb(video: v, iconSize: 110),
                    if (_loading)
                      const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    else if (_videoError != null)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: .76),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _videoError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    else
                      Center(
                        child: GestureDetector(
                          onTap: _togglePlaying,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (c, a) =>
                                ScaleTransition(scale: a, child: c),
                            child: Container(
                              key: ValueKey(_playing),
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .92),
                                  shape: BoxShape.circle),
                              child: Icon(
                                  _playing
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 38,
                                  color: _ink),
                            ),
                          ),
                        ),
                      ),
                    if (_showCaptions)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 250),
                          opacity: _showCaptions ? 1 : 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: .72),
                                borderRadius: BorderRadius.circular(12)),
                            child: Text(_currentCaption?.text ?? '',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: _capSize * .75,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(v.title,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
            const SizedBox(height: 6),
            Text('${v.cat} · ${_ago(v.minutesAgo)} · ${_views(v.views)}',
                style: const TextStyle(color: _grey)),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _fill,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.closed_caption_outlined),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('Sous-titres',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Switch(
                        value: _showCaptions,
                        activeThumbColor: Colors.white,
                        activeTrackColor: _ink,
                        onChanged: (x) => setState(() => _showCaptions = x),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.text_fields),
                      Expanded(
                        child: Slider(
                          min: 14,
                          max: 32,
                          value: _capSize,
                          activeColor: _ink,
                          onChanged: (x) => setState(() => _capSize = x),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Transcription',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            for (var i = 0; i < _captionList.length; i++)
              _Appear(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(_captionList[i].text,
                      style: TextStyle(
                          fontSize: _capSize, height: 1.4, color: _ink)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Animations utilitaires ─────────────────────────

class _Appear extends StatelessWidget {
  final int index;
  final Widget child;
  const _Appear({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index.clamp(0, 8) * 70),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 22 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}

class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _Pressable({required this.child, required this.onTap});
  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? .97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

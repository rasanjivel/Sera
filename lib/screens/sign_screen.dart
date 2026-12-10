import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../services/sera_app_api.dart';

/// Modèle d'une publication vidéo en langue des signes.
class SignPost {
  final String id;
  final String author;
  final String title;
  final String language; // LSF, ASL, LSM...
  final int views;
  int likes;
  int comments;
  int shares;
  bool liked;
  final List<Color> colors;
  final bool aiGenerated;
  final String? videoUrl;
  final String? thumbnailUrl;

  SignPost({
    required this.id,
    required this.author,
    required this.title,
    required this.language,
    required this.views,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.colors,
    this.liked = false,
    this.aiGenerated = false,
    this.videoUrl,
    this.thumbnailUrl,
  });
}

class SignScreen extends StatefulWidget {
  const SignScreen({super.key});
  @override
  State<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends State<SignScreen> {
  final _searchCtrl = TextEditingController();
  bool _searching = false;
  String _query = '';

  final List<SignPost> _posts = [
    SignPost(
      id: 'sign-1',
      author: 'Léa Martin',
      title: 'Bonjour, je m\'appelle Léa : apprendre à se présenter',
      language: 'LSF',
      views: 32700,
      likes: 1600,
      comments: 143,
      shares: 81,
      colors: [const Color(0xFFE8A9CF), const Color(0xFF8E9BD6)],
    ),
    SignPost(
      id: 'sign-2',
      author: 'Sam Rivers',
      title: 'Les 10 signes essentiels au restaurant',
      language: 'ASL',
      views: 18400,
      likes: 940,
      comments: 67,
      shares: 40,
      colors: [const Color(0xFF9CC9E8), const Color(0xFF6C8EDB)],
    ),
    SignPost(
      id: 'sign-3',
      author: 'Aina Rakoto',
      title: 'Chanson signée : petits moments, grandes émotions',
      language: 'LSM',
      views: 54200,
      likes: 3100,
      comments: 320,
      shares: 210,
      colors: [const Color(0xFFF2B8A2), const Color(0xFFD97BA6)],
      aiGenerated: true,
    ),
    SignPost(
      id: 'sign-4',
      author: 'Julien Dupont',
      title: 'L\'alphabet dactylologique en 30 secondes',
      language: 'LSF',
      views: 77900,
      likes: 5200,
      comments: 410,
      shares: 530,
      colors: [const Color(0xFFB7E0C2), const Color(0xFF5FA8A0)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    try {
      final data = await const SeraAppApi().signs(refresh: true);
      final posts = data['posts'];
      if (!mounted || posts is! List) return;
      setState(() {
        _posts
          ..clear()
          ..addAll(posts.whereType<Map>().map((post) => SignPost(
                id: post['id']?.toString() ?? 'sign',
                author: post['author']?.toString() ?? 'Moi',
                title: post['title']?.toString() ?? '',
                language: post['language']?.toString() ?? 'LSF',
                views: (post['views'] as num?)?.toInt() ?? 0,
                likes: (post['likes'] as num?)?.toInt() ?? 0,
                comments: (post['comments'] as num?)?.toInt() ?? 0,
                shares: (post['shares'] as num?)?.toInt() ?? 0,
                liked: post['liked'] == true,
                aiGenerated: post['aiGenerated'] == true,
                videoUrl: post['videoUrl']?.toString(),
                thumbnailUrl: post['thumbnailUrl']?.toString(),
                colors: const [Color(0xFFD6B3F0), Color(0xFF8FA8E8)],
              )));
      });
    } catch (_) {}
  }

  List<SignPost> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _posts;
    return _posts
        .where((p) =>
            p.title.toLowerCase().contains(q) ||
            p.author.toLowerCase().contains(q) ||
            p.language.toLowerCase().contains(q))
        .toList();
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }

  void _openPublishSheet() {
    final titleCtrl = TextEditingController();
    String lang = 'LSF';
    XFile? selectedVideo;
    XFile? selectedThumbnail;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Publier une vidéo',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  const group = XTypeGroup(
                    label: 'Vidéos',
                    extensions: ['mp4', 'webm', 'mov', 'm4v', 'ogg', 'ogv'],
                  );
                  final file = await openFile(
                    acceptedTypeGroups: const [group],
                  );
                  if (file != null) {
                    setSheet(() => selectedVideo = file);
                  }
                },
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E2E8)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.video_call_rounded, size: 40),
                      const SizedBox(height: 6),
                      Text(selectedVideo == null
                          ? 'Choisir une vidéo'
                          : selectedVideo!.name),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  const group = XTypeGroup(
                    label: 'Miniatures',
                    extensions: ['jpg', 'jpeg', 'png', 'webp'],
                  );
                  final file = await openFile(
                    acceptedTypeGroups: const [group],
                  );
                  if (file != null) {
                    setSheet(() => selectedThumbnail = file);
                  }
                },
                child: Container(
                  height: 58,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E2E8)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.image_rounded),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(selectedThumbnail == null
                            ? 'Choisir une miniature'
                            : selectedThumbnail!.name),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Titre',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final l in ['LSF', 'ASL', 'LSM', 'BSL'])
                    ChoiceChip(
                      label: Text(l),
                      selected: lang == l,
                      onSelected: (_) => setSheet(() => lang = l),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    if (selectedVideo == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Choisissez une vidéo à publier.')),
                      );
                      return;
                    }

                    try {
                      final bytes = await selectedVideo!.readAsBytes();
                      String? thumbnailFilename;
                      String? thumbnailBase64;
                      if (selectedThumbnail != null) {
                        thumbnailFilename = selectedThumbnail!.name;
                        thumbnailBase64 = base64Encode(
                          await selectedThumbnail!.readAsBytes(),
                        );
                      }
                      final upload = await const SeraAppApi().signUpload(
                        filename: selectedVideo!.name,
                        base64: base64Encode(bytes),
                        thumbnailFilename: thumbnailFilename,
                        thumbnailBase64: thumbnailBase64,
                      );
                      await const SeraAppApi().signs(
                        title: title,
                        language: lang,
                        videoUrl: upload['videoUrl']?.toString(),
                        thumbnailUrl: upload['thumbnailUrl']?.toString(),
                      );
                      await _loadPosts();
                      if (ctx.mounted) Navigator.pop(ctx);
                    } catch (_) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                              content: Text('Impossible de publier la vidéo.')),
                        );
                      }
                    }
                  },
                  child: const Text('Publier'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openComments(SignPost post) {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (sheetContext, setSheet) {
            List<Map<dynamic, dynamic>> comments = const [];
            return SizedBox(
              height: 420,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Commentaires',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: FutureBuilder<Map<String, dynamic>>(
                      future: const SeraAppApi().signComments(postId: post.id),
                      builder: (context, snapshot) {
                        final data = snapshot.data?['comments'];
                        if (data is List) {
                          comments = data.whereType<Map>().toList();
                        }
                        if (comments.isEmpty) {
                          return const Center(child: Text('Aucun commentaire'));
                        }
                        return ListView.builder(
                          itemCount: comments.length,
                          itemBuilder: (_, index) {
                            final comment = comments[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title:
                                  Text(comment['author']?.toString() ?? 'Moi'),
                              subtitle: Text(comment['text']?.toString() ?? ''),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'Ajouter un commentaire',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send_rounded),
                        onPressed: () async {
                          final text = controller.text.trim();
                          if (text.isEmpty) return;
                          final result = await const SeraAppApi().signComments(
                            postId: post.id,
                            text: text,
                            author: 'Moi',
                          );
                          controller.clear();
                          final updated = result['post'];
                          if (updated is Map) {
                            post.comments =
                                (updated['comments'] as num?)?.toInt() ??
                                    post.comments + 1;
                          }
                          setSheet(() {});
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posts = _filtered;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: _searching
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Rechercher une vidéo, un auteur, une langue…',
                  filled: true,
                  fillColor: const Color(0xFFF1F1F4),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              )
            : const Text('Signes',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26)),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) {
                _query = '';
                _searchCtrl.clear();
              }
            }),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        onPressed: _openPublishSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Publier'),
      ),
      body: posts.isEmpty
          ? const Center(child: Text('Aucune vidéo trouvée'))
          : PageView.builder(
              scrollDirection: Axis.vertical,
              controller: PageController(viewportFraction: 0.92),
              itemCount: posts.length,
              itemBuilder: (_, i) => _PostCard(
                post: posts[i],
                fmt: _fmt,
                onLike: () async {
                  final p = posts[i];
                  setState(() {
                    p.liked = !p.liked;
                    p.likes += p.liked ? 1 : -1;
                  });
                  await const SeraAppApi().signInteraction(
                    posts[i].id,
                    'like',
                  );
                },
                onComments: () => _openComments(posts[i]),
                onShare: () async {
                  setState(() => posts[i].shares++);
                  await const SeraAppApi().signInteraction(
                    posts[i].id,
                    'share',
                  );
                },
              ),
            ),
    );
  }
}

class _PostCard extends StatefulWidget {
  final SignPost post;
  final String Function(int) fmt;
  final VoidCallback onLike;
  final VoidCallback onComments;
  final VoidCallback onShare;
  const _PostCard(
      {required this.post,
      required this.fmt,
      required this.onLike,
      required this.onComments,
      required this.onShare});

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  VideoPlayerController? _controller;
  bool _videoLoading = false;
  bool _videoError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(covariant _PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.videoUrl != widget.post.videoUrl) {
      _initializeVideo();
    }
  }

  void _handleVideoUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _initializeVideo() async {
    final videoUrl = widget.post.videoUrl;
    if (videoUrl == null || videoUrl.isEmpty) return;

    if (mounted) {
      setState(() {
        _videoLoading = true;
        _videoError = false;
      });
    }
    _controller?.removeListener(_handleVideoUpdate);
    await _controller?.dispose();
    final controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    controller.addListener(_handleVideoUpdate);
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (mounted) setState(() => _videoLoading = false);
    } catch (_) {
      controller.removeListener(_handleVideoUpdate);
      await controller.dispose();
      if (identical(_controller, controller)) _controller = null;
      if (mounted) {
        setState(() {
          _videoLoading = false;
          _videoError = true;
        });
      }
    }
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.removeListener(_handleVideoUpdate);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final fmt = widget.fmt;
    final onLike = widget.onLike;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 88),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_controller?.value.isInitialized ?? false)
              GestureDetector(
                onTap: _togglePlayback,
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!),
                ),
              )
            else if (post.thumbnailUrl != null && post.thumbnailUrl!.isNotEmpty)
              Image.network(
                post.thumbnailUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: post.colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.sign_language_rounded,
                        size: 120, color: Colors.white70),
                  ),
                ),
              )
            else
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: post.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.sign_language_rounded,
                      size: 120, color: Colors.white70),
                ),
              ),
            if (_videoLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            if (_videoError)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Vidéo indisponible',
                        style: TextStyle(color: Colors.white)),
                    IconButton(
                      onPressed: _initializeVideo,
                      icon: const Icon(Icons.refresh_rounded,
                          color: Colors.white, size: 32),
                      tooltip: 'Réessayer',
                    ),
                  ],
                ),
              ),
            if (_controller?.value.isInitialized ?? false)
              Center(
                child: IconButton.filled(
                  onPressed: _togglePlayback,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(64, 64),
                  ),
                  icon: Icon(
                    _controller!.value.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 36,
                  ),
                  tooltip: _controller!.value.isPlaying ? 'Pause' : 'Lire',
                ),
              ),
            // Dégradé sombre en bas pour la lisibilité
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0xCC000000)],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            // Auteur
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      child: Text(post.author[0],
                          style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Text(post.author,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
            // Infos + actions
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(post.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          height: 1.25)),
                  const SizedBox(height: 6),
                  Text('Langue : ${post.language}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (post.aiGenerated)
                          const _Pill(Icons.auto_awesome, 'Généré par IA'),
                        _Pill(Icons.play_arrow_rounded, fmt(post.views)),
                        _Pill(Icons.sign_language_rounded, post.language),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: GestureDetector(
                          onTap: onLike,
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  post.liked
                                      ? Icons.favorite_rounded
                                      : Icons.thumb_up_alt_outlined,
                                  size: 18,
                                  color: post.liked ? Colors.red : Colors.black,
                                ),
                                const SizedBox(width: 8),
                                Text(post.liked ? 'Aimé' : 'Like',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                          flex: 2,
                          child: _CountBtn(
                              Icons.chat_bubble_outline, fmt(post.comments),
                              onTap: widget.onComments)),
                      const SizedBox(width: 8),
                      Expanded(
                          flex: 2,
                          child: _CountBtn(
                              Icons.share_outlined, fmt(post.shares),
                              onTap: widget.onShare)),
                    ],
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

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Pill(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}

class _CountBtn extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  const _CountBtn(this.icon, this.text, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white54),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 6),
            Text(text,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../services/sera_app_api.dart';

const _ink = Color(0xFF1F2033);
const _grey = Color(0xFF8E8E99);

class _Notif {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String time;
  bool read;
  _Notif(this.id, this.icon, this.color, this.title, this.body, this.time,
      {this.read = false});
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});
  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<_Notif> _items = [
    _Notif(
        '1',
        Icons.system_update_alt_rounded,
        const Color(0xFF22C58B),
        'Mise à jour',
        'Une nouvelle version est disponible : nouveaux messages visuels et traduction en malagasy.',
        'Il y a 2 jours'),
    _Notif(
        '2',
        Icons.vibration,
        const Color(0xFF6C5CE7),
        'Alerte vibration',
        'Vos alertes par vibration et flash lumineux sont activées.',
        'Il y a 2 jours'),
    _Notif(
        '3',
        Icons.sign_language,
        const Color(0xFFFF6B57),
        'Nouvelle vidéo',
        'Une nouvelle vidéo en langue des signes a été publiée près de chez vous.',
        'Il y a 3 jours'),
    _Notif(
        '4',
        Icons.campaign_rounded,
        const Color(0xFFF59E0B),
        'Conseil',
        'Ajoutez un contact d\'urgence pour pouvoir le prévenir en un seul appui.',
        'Il y a 5 jours',
        read: true),
  ];

  var _listKey = GlobalKey<AnimatedListState>();
  int _listGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final data = await const SeraAppApi().notifications();
      final notifications = data['notifications'];
      if (!mounted || notifications is! List) return;
      setState(() {
        _items
          ..clear()
          ..addAll(notifications.whereType<Map>().map((item) {
            final title = item['title']?.toString() ?? '';
            final kind = item['kind']?.toString() ?? '';
            final lower = title.toLowerCase();
            final icon = kind == 'vibration' || lower.contains('alerte')
                ? Icons.vibration
                : kind == 'video' || lower.contains('vid')
                    ? Icons.sign_language
                    : kind == 'tip' || lower.contains('conseil')
                        ? Icons.campaign_rounded
                        : Icons.system_update_alt_rounded;
            final color = kind == 'vibration' || lower.contains('alerte')
                ? const Color(0xFF6C5CE7)
                : kind == 'video' || lower.contains('vid')
                    ? const Color(0xFFFF6B57)
                    : kind == 'tip' || lower.contains('conseil')
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFF22C58B);
            return _Notif(
              item['id']?.toString() ?? '',
              icon,
              color,
              title,
              item['message']?.toString() ?? '',
              item['time']?.toString() ?? '',
              read: item['read'] == true,
            );
          }));
        _listGeneration++;
        _listKey = GlobalKey<AnimatedListState>();
      });
    } catch (_) {}
  }

  Future<void> _remove(int index) async {
    final removed = _items.removeAt(index);
    _listKey.currentState?.removeItem(
      index,
      (ctx, anim) => SizeTransition(
        sizeFactor: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
        child: FadeTransition(
            opacity: anim, child: _NotifTile(item: removed, onMenu: (_) {})),
      ),
      duration: const Duration(milliseconds: 300),
    );
    setState(() {});
    try {
      await const SeraAppApi().notificationDelete(removed.id);
    } catch (_) {}
  }

  Future<void> _onMenu(int index, String action) async {
    if (action == 'read') {
      setState(() => _items[index].read = !_items[index].read);
      try {
        await const SeraAppApi().notificationUpdate(
          id: _items[index].id,
          read: _items[index].read,
        );
      } catch (_) {}
    } else {
      await _remove(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _ink),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text('NOTIFICATIONS',
            style: TextStyle(
                color: _ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: .3)),
      ),
      body: _items.isEmpty
          ? const _Empty()
          : KeyedSubtree(
              key: ValueKey(_listGeneration),
              child: AnimatedList(
                key: _listKey,
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 24),
                initialItemCount: _items.length,
                itemBuilder: (ctx, i, anim) {
                  if (i >= _items.length) return const SizedBox.shrink();
                  return _Appear(
                    index: i,
                    child: _NotifTile(
                      item: _items[i],
                      onMenu: (a) => _onMenu(i, a),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final _Notif item;
  final ValueChanged<String> onMenu;
  const _NotifTile({required this.item, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: item.color, width: 2),
                ),
                child: Icon(item.icon, size: 20, color: item.color),
              ),
              Positioned(
                right: -1,
                top: -1,
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 250),
                  scale: item.read ? 0 : 1,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            item.read ? FontWeight.w500 : FontWeight.w700,
                        color: _ink)),
                const SizedBox(height: 6),
                Text(item.body,
                    style: const TextStyle(
                        fontSize: 13.5, height: 1.4, color: _grey)),
                const SizedBox(height: 8),
                Text(item.time,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFFB3B3BC))),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: _ink),
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            onSelected: onMenu,
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'read',
                  child:
                      Text(item.read ? 'Marquer non lu' : 'Marquer comme lu')),
              const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Appear extends StatelessWidget {
  final int index;
  final Widget child;
  const _Appear({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index.clamp(0, 8) * 80),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 20 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_off_outlined,
              size: 64, color: Colors.black26),
          SizedBox(height: 8),
          Text('Aucune notification', style: TextStyle(color: _grey)),
        ],
      ),
    );
  }
}

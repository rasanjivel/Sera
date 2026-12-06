import 'package:material_ui/material_ui.dart';

import '../services/sera_app_api.dart';

const _ink = Color(0xFF111827);
const _grey = Color(0xFF6B7280);
const _blue = Color(0xFF2F54EB);
const _hl =
    Color(0xFFEAF1FF); // surbrillance au toucher (comme sur la maquette)

class _Item {
  final IconData icon;
  final String title;
  final String? value;
  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  const _Item(this.icon, this.title,
      {this.value, this.toggle, this.onToggle, this.onTap});
}

class ParametreScreen extends StatefulWidget {
  const ParametreScreen({super.key});
  @override
  State<ParametreScreen> createState() => _ParametreScreenState();
}

class _ParametreScreenState extends State<ParametreScreen> {
  // TODO : enregistrer ces valeurs (shared_preferences) et les appliquer
  // au thème / aux notifications de l'application.
  bool _vibration = true;
  bool _flash = true;
  bool _fullScreenAlert = true;
  bool _highContrast = false;
  bool _reduceMotion = false;
  bool _voiceOn = true;

  String _theme = 'Clair';
  String _vibIntensity = 'Moyenne';
  String _lang = 'Français';
  String _signLang = 'LSF';
  String _transLang = 'Malagasy';
  double _textScale = 1.0;
  double _voiceSpeed = 0.5;
  String _emergencyMsg =
      'Je suis sourd(e). Merci de m\'écrire ou de me montrer ce que vous voulez dire.';

  final List<Map<String, String>> _contacts = [
    {'name': 'Famille', 'tel': ''},
  ];

  bool _searching = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final settings = await const SeraAppApi().settings();
      final result = await const SeraAppApi().contacts();
      if (!mounted) return;
      setState(() {
        _vibration = settings['vibration'] as bool? ?? _vibration;
        _flash = settings['flash'] as bool? ?? _flash;
        _fullScreenAlert =
            settings['fullScreenAlert'] as bool? ?? _fullScreenAlert;
        _highContrast = settings['highContrast'] as bool? ?? _highContrast;
        _reduceMotion = settings['reduceMotion'] as bool? ?? _reduceMotion;
        _voiceOn = settings['voiceOn'] as bool? ?? _voiceOn;
        _theme = settings['theme'] as String? ?? _theme;
        _vibIntensity =
            settings['vibrationIntensity'] as String? ?? _vibIntensity;
        _lang = settings['language'] as String? ?? _lang;
        _signLang = settings['signLanguage'] as String? ?? _signLang;
        _transLang = settings['translationLanguage'] as String? ?? _transLang;
        _textScale = (settings['textScale'] as num?)?.toDouble() ?? _textScale;
        _voiceSpeed =
            (settings['voiceSpeed'] as num?)?.toDouble() ?? _voiceSpeed;
        _emergencyMsg =
            settings['emergencyMessage'] as String? ?? _emergencyMsg;
        final contacts = result['contacts'];
        if (contacts is List) {
          _contacts
            ..clear()
            ..addAll(contacts.whereType<Map>().map((item) => {
                  'name': item['name']?.toString() ?? '',
                  'tel': (item['phone'] ?? item['tel'] ?? '').toString(),
                }));
        }
      });
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      await const SeraAppApi().settings(values: {
        'vibration': _vibration,
        'flash': _flash,
        'fullScreenAlert': _fullScreenAlert,
        'highContrast': _highContrast,
        'reduceMotion': _reduceMotion,
        'voiceOn': _voiceOn,
        'theme': _theme,
        'vibrationIntensity': _vibIntensity,
        'language': _lang,
        'signLanguage': _signLang,
        'translationLanguage': _transLang,
        'textScale': _textScale,
        'voiceSpeed': _voiceSpeed,
        'emergencyMessage': _emergencyMsg,
      });
    } catch (_) {}
  }

  // ───────────── helpers ─────────────

  String _norm(String s) {
    const from = 'àâäéèêëîïôöùûüç';
    const to = 'aaaeeeeiioouuuc';
    var r = s.toLowerCase();
    for (var i = 0; i < from.length; i++) {
      r = r.replaceAll(from[i], to[i]);
    }
    return r;
  }

  String get _speedLabel => _voiceSpeed < .4
      ? 'Lente'
      : _voiceSpeed < .65
          ? 'Normale'
          : 'Rapide';

  Future<void> _pick(String title, List<String> options, String current,
      ValueChanged<String> onSelected) async {
    final res = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700, color: _ink)),
              const SizedBox(height: 8),
              for (final o in options)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(o, style: const TextStyle(fontSize: 16)),
                  trailing: o == current
                      ? const Icon(Icons.check_rounded, color: _blue)
                      : null,
                  onTap: () => Navigator.pop(ctx, o),
                ),
            ],
          ),
        ),
      ),
    );
    if (res != null) {
      setState(() => onSelected(res));
      await _save();
    }
  }

  Future<void> _sliderSheet({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String Function(double) label,
    required ValueChanged<double> onChanged,
    bool previewText = false,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        double v = value;
        return StatefulBuilder(
          builder: (ctx, setSheet) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(title,
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: _ink)),
                      ),
                      Text(label(v),
                          style: const TextStyle(
                              color: _blue, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  if (previewText) ...[
                    const SizedBox(height: 12),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 150),
                      style: TextStyle(fontSize: 16 * v, color: _ink),
                      child:
                          const Text('Exemple : Bonjour, comment allez-vous ?'),
                    ),
                  ],
                  Slider(
                    value: v,
                    min: min,
                    max: max,
                    divisions: divisions,
                    activeColor: _blue,
                    onChanged: (x) async {
                      setSheet(() => v = x);
                      setState(() => onChanged(x));
                      await _save();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _editMessage() async {
    final ctrl = TextEditingController(text: _emergencyMsg);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Message d\'urgence'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _blue),
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('Enregistrer')),
        ],
      ),
    );
    if (res != null && res.isNotEmpty) {
      setState(() => _emergencyMsg = res);
      await _save();
    }
  }

  Future<void> _contactsSheet() {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        final nameCtrl = TextEditingController();
        final telCtrl = TextEditingController();
        return StatefulBuilder(
          builder: (ctx, setSheet) => Padding(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Contacts d\'urgence',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _ink)),
                const SizedBox(height: 8),
                for (var i = 0; i < _contacts.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                        backgroundColor: _hl,
                        child: Icon(Icons.person, color: _blue)),
                    title: Text(_contacts[i]['name']!),
                    subtitle: Text(_contacts[i]['tel']!),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final id = 'contact-${i + 1}';
                        setSheet(() => _contacts.removeAt(i));
                        setState(() {});
                        await const SeraAppApi().contacts(id: id);
                        await _save();
                      },
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Nom', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: telCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      labelText: 'Téléphone / SMS',
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _blue),
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter'),
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      setSheet(() => _contacts.add({
                            'name': nameCtrl.text.trim(),
                            'tel': telCtrl.text.trim(),
                          }));
                      setState(() {});
                      await const SeraAppApi().contacts(
                        name: nameCtrl.text.trim(),
                        phone: telCtrl.text.trim(),
                      );
                      nameCtrl.clear();
                      telCtrl.clear();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ───────────── contenu ─────────────

  Map<String, List<_Item>> _sections() => {
        'Alertes': [
          _Item(Icons.vibration, 'Vibration', toggle: _vibration,
              onToggle: (v) async {
            setState(() => _vibration = v);
            await _save();
          }),
          _Item(Icons.tune, 'Intensité de vibration',
              value: _vibIntensity,
              onTap: () => _pick(
                  'Intensité de vibration',
                  ['Faible', 'Moyenne', 'Forte'],
                  _vibIntensity,
                  (v) => _vibIntensity = v)),
          _Item(Icons.flashlight_on_outlined, 'Flash lumineux', toggle: _flash,
              onToggle: (v) async {
            setState(() => _flash = v);
            await _save();
          }),
          _Item(Icons.notifications_active_outlined, 'Alerte plein écran',
              toggle: _fullScreenAlert, onToggle: (v) async {
            setState(() => _fullScreenAlert = v);
            await _save();
          }),
        ],
        'Affichage': [
          _Item(Icons.contrast, 'Thème',
              value: _theme,
              onTap: () => _pick('Thème', ['Clair', 'Sombre', 'Automatique'],
                  _theme, (v) => _theme = v)),
          _Item(Icons.text_fields, 'Taille du texte',
              value: '${(_textScale * 100).round()}%',
              onTap: () => _sliderSheet(
                    title: 'Taille du texte',
                    value: _textScale,
                    min: .8,
                    max: 1.6,
                    divisions: 8,
                    previewText: true,
                    label: (v) => '${(v * 100).round()}%',
                    onChanged: (v) => _textScale = v,
                  )),
          _Item(Icons.invert_colors, 'Contraste élevé', toggle: _highContrast,
              onToggle: (v) async {
            setState(() => _highContrast = v);
            await _save();
          }),
          _Item(Icons.slow_motion_video, 'Réduire les animations',
              toggle: _reduceMotion, onToggle: (v) async {
            setState(() => _reduceMotion = v);
            await _save();
          }),
        ],
        'Communication': [
          _Item(Icons.language, 'Langue de l\'application',
              value: _lang,
              onTap: () => _pick(
                  'Langue de l\'application',
                  ['Français', 'Malagasy', 'English'],
                  _lang,
                  (v) => _lang = v)),
          _Item(Icons.translate, 'Traduction affichée',
              value: _transLang,
              onTap: () => _pick(
                  'Traduction affichée',
                  ['Malagasy', 'English', 'Aucune'],
                  _transLang,
                  (v) => _transLang = v)),
          _Item(Icons.sign_language, 'Langue des signes',
              value: _signLang,
              onTap: () => _pick(
                  'Langue des signes',
                  ['LSF', 'LSM', 'ASL', 'BSL'],
                  _signLang,
                  (v) => _signLang = v)),
          _Item(Icons.record_voice_over, 'Lecture vocale', toggle: _voiceOn,
              onToggle: (v) async {
            setState(() => _voiceOn = v);
            await _save();
          }),
          _Item(Icons.speed, 'Vitesse de la voix',
              value: _speedLabel,
              onTap: () => _sliderSheet(
                    title: 'Vitesse de la voix',
                    value: _voiceSpeed,
                    min: .2,
                    max: .9,
                    divisions: 7,
                    label: (_) => _speedLabel,
                    onChanged: (v) => _voiceSpeed = v,
                  )),
        ],
        'Urgence': [
          _Item(Icons.contact_phone_outlined, 'Contacts d\'urgence',
              value: '${_contacts.length}', onTap: _contactsSheet),
          _Item(Icons.sos, 'Message d\'urgence', onTap: _editMessage),
        ],
      };

  @override
  Widget build(BuildContext context) {
    final q = _norm(_query.trim());
    final sections = <String, List<_Item>>{};
    _sections().forEach((k, items) {
      final f = q.isEmpty
          ? items
          : items.where((i) => _norm(i.title).contains(q)).toList();
      if (f.isNotEmpty) sections[k] = f;
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _ink),
          onPressed: () => Navigator.maybePop(context),
        ),
        titleSpacing: 0,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _searching
              ? TextField(
                  key: const ValueKey('s'),
                  autofocus: true,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                      hintText: 'Rechercher un réglage…',
                      border: InputBorder.none),
                )
              : const Text('Paramètres',
                  key: ValueKey('t'),
                  style: TextStyle(
                      color: _ink, fontSize: 24, fontWeight: FontWeight.w700)),
        ),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search, color: _ink),
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) _query = '';
            }),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: sections.isEmpty
          ? const Center(
              child:
                  Text('Aucun réglage trouvé', style: TextStyle(color: _grey)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                for (final e in sections.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 16, 0, 10),
                    child: Text(e.key,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: _ink)),
                  ),
                  _Card(items: e.value),
                ],
              ],
            ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<_Item> items;
  const _Card({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEDEDF1)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [for (final i in items) _Row(item: i)],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final _Item item;
  const _Row({required this.item});

  @override
  Widget build(BuildContext context) {
    final isToggle = item.toggle != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        highlightColor: _hl,
        splashColor: _hl,
        onTap: isToggle ? () => item.onToggle?.call(!item.toggle!) : item.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            children: [
              Icon(item.icon, size: 22, color: _ink),
              const SizedBox(width: 14),
              Expanded(
                child: Text(item.title,
                    style: const TextStyle(fontSize: 16, color: _ink)),
              ),
              if (item.value != null) ...[
                Text(item.value!,
                    style: const TextStyle(fontSize: 12, color: _grey)),
                const SizedBox(width: 6),
              ],
              if (isToggle)
                Switch(
                  value: item.toggle!,
                  activeThumbColor: Colors.white,
                  activeTrackColor: _blue,
                  onChanged: item.onToggle,
                )
              else
                const Icon(Icons.chevron_right, color: _ink),
            ],
          ),
        ),
      ),
    );
  }
}

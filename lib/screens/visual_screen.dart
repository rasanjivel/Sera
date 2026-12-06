import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../services/sera_app_api.dart';

// ───────────────────────── Données ─────────────────────────

class _Cat {
  final String id;
  final String label;
  final IconData icon;
  final Color color;
  const _Cat(this.id, this.label, this.icon, this.color);
}

const _cats = <_Cat>[
  _Cat('hello', 'Salutations', Icons.waving_hand, Color(0xFFF59E0B)),
  _Cat('answer', 'Réponses', Icons.check_circle, Color(0xFF22A06B)),
  _Cat('deaf', 'Surdité', Icons.hearing_disabled, Color(0xFF7C5CFC)),
  _Cat('urgent', 'Urgence', Icons.emergency, Color(0xFFEF4444)),
  _Cat('health', 'Santé', Icons.local_hospital, Color(0xFFE5484D)),
  _Cat('needs', 'Besoins', Icons.restaurant, Color(0xFF0EA5E9)),
  _Cat('move', 'Déplacement', Icons.directions_walk, Color(0xFF14B8A6)),
  _Cat('money', 'Argent', Icons.payments, Color(0xFF65A30D)),
  _Cat('feel', 'Émotions', Icons.mood, Color(0xFFEC4899)),
  _Cat('ask', 'Questions', Icons.help_outline, Color(0xFF6366F1)),
];

_Cat _catOf(String id) => _cats.firstWhere((c) => c.id == id);

class _P {
  final String fr;
  final String mg;
  final IconData icon;
  final String cat;
  const _P(this.fr, this.mg, this.icon, this.cat);
}

const _phrases = <_P>[
  // Salutations
  _P('Bonjour', 'Salama / Manao ahoana', Icons.waving_hand, 'hello'),
  _P('Au revoir', 'Veloma', Icons.back_hand, 'hello'),
  _P('Bonne nuit', 'Matory tsara', Icons.bedtime, 'hello'),
  _P('Merci', 'Misaotra', Icons.favorite, 'hello'),
  _P('Merci beaucoup', 'Misaotra betsaka', Icons.favorite_border, 'hello'),
  _P('S\'il vous plaît', 'Azafady', Icons.pan_tool, 'hello'),
  _P('Pardon', 'Mifona', Icons.sentiment_dissatisfied, 'hello'),
  _P('De rien', 'Tsy misy fisaorana', Icons.thumb_up, 'hello'),
  _P('Comment allez-vous ?', 'Manao ahoana ianao?', Icons.people, 'hello'),
  _P('Je vais bien', 'Tsara aho', Icons.mood, 'hello'),
  // Réponses
  _P('Oui', 'Eny', Icons.check_circle, 'answer'),
  _P('Non', 'Tsia', Icons.cancel, 'answer'),
  _P('Peut-être', 'Angamba', Icons.help_outline, 'answer'),
  _P('D\'accord', 'Ekena', Icons.thumb_up, 'answer'),
  _P('Je comprends', 'Azoko', Icons.lightbulb, 'answer'),
  _P('Je ne comprends pas', 'Tsy azoko', Icons.psychology_alt, 'answer'),
  _P('Je ne sais pas', 'Tsy fantatro', Icons.question_mark, 'answer'),
  _P('Attendez', 'Andraso kely', Icons.hourglass_top, 'answer'),
  _P('Pas de problème', 'Tsy maninona', Icons.sentiment_satisfied, 'answer'),
  // Surdité / communication
  _P('Je suis sourd(e)', 'Marenina aho', Icons.hearing_disabled, 'deaf'),
  _P('J\'entends mal', 'Tsy mandre tsara aho', Icons.hearing, 'deaf'),
  _P('Parlez doucement', 'Mitenena moramora azafady', Icons.volume_down,
      'deaf'),
  _P('Parlez plus fort', 'Mitenena mafy kokoa azafady', Icons.volume_up,
      'deaf'),
  _P('Répétez, s\'il vous plaît', 'Avereno azafady', Icons.replay, 'deaf'),
  _P('Écrivez-le', 'Soraty azafady', Icons.edit, 'deaf'),
  _P('Regardez-moi quand vous parlez', 'Jereo aho rehefa miresaka',
      Icons.visibility, 'deaf'),
  _P('Je lis sur les lèvres', 'Mamaky molotra aho', Icons.face, 'deaf'),
  _P('Parlez un par un', 'Miresaka tsirairay azafady', Icons.record_voice_over,
      'deaf'),
  _P('Savez-vous la langue des signes ?',
      'Mahay fiteny amin\'ny tanana ve ianao?', Icons.sign_language, 'deaf'),
  _P('Utilisez des gestes', 'Ampiasao ny tanana azafady', Icons.back_hand,
      'deaf'),
  _P('Montrez-moi', 'Asehoy ahy', Icons.touch_app, 'deaf'),
  _P('Envoyez-moi un SMS', 'Alefaso SMS aho', Icons.textsms, 'deaf'),
  _P('Y a-t-il un interprète ?', 'Misy mpandika teny ve?', Icons.translate,
      'deaf'),
  // Urgence
  _P('Aidez-moi !', 'Vonjeo aho!', Icons.sos, 'urgent'),
  _P('Appelez la police', 'Antsoy ny polisy', Icons.local_police, 'urgent'),
  _P('Appelez une ambulance', 'Antsoy ny ambulansy', Icons.emergency, 'urgent'),
  _P('Au feu !', 'Misy afo!', Icons.local_fire_department, 'urgent'),
  _P('Danger', 'Loza', Icons.warning, 'urgent'),
  _P('Je suis perdu(e)', 'Very lalana aho', Icons.not_listed_location,
      'urgent'),
  _P('Appelez ma famille', 'Antsoy ny fianakaviako', Icons.phone, 'urgent'),
  // Santé
  _P('J\'ai mal', 'Marary aho', Icons.healing, 'health'),
  _P('Médecin', 'Dokotera', Icons.local_hospital, 'health'),
  _P('Hôpital', 'Hopitaly', Icons.domain, 'health'),
  _P('Pharmacie', 'Farmasia', Icons.local_pharmacy, 'health'),
  _P('Médicament', 'Fanafody', Icons.medication, 'health'),
  _P('J\'ai de la fièvre', 'Voan\'ny tazo aho', Icons.thermostat, 'health'),
  _P('Mal à la tête', 'Marary ny loha', Icons.sentiment_very_dissatisfied,
      'health'),
  _P('Mal au ventre', 'Marary ny kibo', Icons.sentiment_dissatisfied, 'health'),
  _P('Mal aux dents', 'Marary ny nifiko', Icons.medical_services, 'health'),
  _P('Je ne me sens pas bien', 'Tsy salama aho', Icons.mood_bad, 'health'),
  // Besoins
  _P('J\'ai faim', 'Noana aho', Icons.restaurant, 'needs'),
  _P('J\'ai soif', 'Mangetaheta aho', Icons.water_drop, 'needs'),
  _P('Eau', 'Rano', Icons.local_drink, 'needs'),
  _P('Nourriture', 'Sakafo', Icons.fastfood, 'needs'),
  _P('Toilettes', 'Toilety', Icons.wc, 'needs'),
  _P('J\'ai froid', 'Mangatsiaka aho', Icons.ac_unit, 'needs'),
  _P('J\'ai chaud', 'Mafana aho', Icons.whatshot, 'needs'),
  _P('Je suis fatigué(e)', 'Reraka aho', Icons.battery_alert, 'needs'),
  _P('Je veux dormir', 'Te hatory aho', Icons.bedtime, 'needs'),
  // Déplacement
  _P('Où sont les toilettes ?', 'Aiza ny toilety?', Icons.wc, 'move'),
  _P('Je veux y aller', 'Te handeha any aho', Icons.directions_walk, 'move'),
  _P('Taxi', 'Taxi', Icons.local_taxi, 'move'),
  _P('Arrêtez ici', 'Mijanona eto azafady', Icons.front_hand, 'move'),
  _P('Tout droit', 'Mandeha mahitsy', Icons.arrow_upward, 'move'),
  _P('À gauche', 'Havia', Icons.turn_left, 'move'),
  _P('À droite', 'Havanana', Icons.turn_right, 'move'),
  _P('C\'est loin', 'Lavitra', Icons.route, 'move'),
  _P('C\'est près', 'Akaiky', Icons.near_me, 'move'),
  // Argent
  _P('Combien ?', 'Ohatrinona?', Icons.attach_money, 'money'),
  _P('C\'est trop cher', 'Lafo loatra', Icons.trending_up, 'money'),
  _P('Je veux payer', 'Te handoa aho', Icons.payments, 'money'),
  _P('Je n\'ai pas d\'argent', 'Tsy manana vola aho', Icons.money_off, 'money'),
  _P('Prix', 'Vidiny', Icons.sell, 'money'),
  // Émotions / famille
  _P('Je t\'aime', 'Tia anao aho', Icons.favorite, 'feel'),
  _P('Je suis content(e)', 'Faly aho', Icons.mood, 'feel'),
  _P('Je suis triste', 'Malahelo aho', Icons.sentiment_dissatisfied, 'feel'),
  _P('J\'ai peur', 'Matahotra aho', Icons.sentiment_very_dissatisfied, 'feel'),
  _P('Je suis en colère', 'Tezitra aho', Icons.mood_bad, 'feel'),
  _P('Désolé(e)', 'Miala tsiny', Icons.sentiment_neutral, 'feel'),
  _P('Maman', 'Reny', Icons.woman, 'feel'),
  _P('Papa', 'Ray', Icons.man, 'feel'),
  _P('Enfant', 'Ankizy', Icons.child_care, 'feel'),
  _P('Ami', 'Namana', Icons.handshake, 'feel'),
  // Questions
  _P('Quoi ?', 'Inona?', Icons.help_outline, 'ask'),
  _P('Qui ?', 'Iza?', Icons.person_search, 'ask'),
  _P('Où ?', 'Aiza?', Icons.place, 'ask'),
  _P('Pourquoi ?', 'Fa maninona?', Icons.live_help, 'ask'),
  _P('Quand ?', 'Rahoviana?', Icons.event, 'ask'),
  _P('Comment ?', 'Ahoana?', Icons.quiz, 'ask'),
  _P('Quelle heure est-il ?', 'Amin\'ny firy izao?', Icons.schedule, 'ask'),
  _P('Quel est votre nom ?', 'Iza no anaranao?', Icons.badge, 'ask'),
];

String _norm(String s) {
  const from = 'àâäéèêëîïôöùûüç';
  const to = 'aaaeeeeiioouuuc';
  var r = s.toLowerCase();
  for (var i = 0; i < from.length; i++) {
    r = r.replaceAll(from[i], to[i]);
  }
  return r;
}

// ───────────────────────── Écran principal ─────────────────────────

class VisualScreen extends StatefulWidget {
  const VisualScreen({super.key});
  @override
  State<VisualScreen> createState() => _VisualScreenState();
}

class _VisualScreenState extends State<VisualScreen> {
  final _tts = FlutterTts();
  final _searchCtrl = TextEditingController();

  String _query = '';
  String _cat = 'all';
  String _voice = 'mg';
  String? _speaking;
  String? _mgCode;
  bool _warnedMg = false;
  double _voiceSpeed = 0.45;
  bool _voiceOn = true;
  List<_P> _remotePhrases = List<_P>.from(_phrases);

  static final Map<String, IconData> _iconByFr = {
    for (final p in _phrases) p.fr: p.icon,
  };

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.linux) {
      _tts.setSpeechRate(_voiceSpeed);
      _tts.setCompletionHandler(_endSpeak);
      _tts.setCancelHandler(_endSpeak);
      _tts.setErrorHandler((_) => _endSpeak());
    }
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    try {
      final results = await Future.wait([
        const SeraAppApi().visualPhrases(),
        const SeraAppApi().settings(),
      ]);
      if (!mounted) return;
      final visualData = results[0];
      final settingsData = results[1];
      _applyServerPhrases(visualData['phrases']);
      if (settingsData['voiceSpeed'] is num) {
        _voiceSpeed = (settingsData['voiceSpeed'] as num).toDouble();
        if (!kIsWeb && defaultTargetPlatform != TargetPlatform.linux) {
          await _tts.setSpeechRate(_voiceSpeed);
        }
      }
      if (settingsData['voiceOn'] is bool) {
        _voiceOn = settingsData['voiceOn'] as bool;
      }
      if (settingsData['language'] is String) {
        final language = settingsData['language'] as String;
        setState(() {
          _voice = language == 'Malagasy'
              ? 'mg'
              : language == 'English'
                  ? 'fr'
                  : 'fr';
        });
      }
    } catch (_) {}
  }

  void _applyServerPhrases(Object? raw) {
    if (raw is! List) return;
    final parsed = <_P>[];
    for (final item in raw.whereType<Map>()) {
      final fr = item['fr']?.toString() ?? '';
      final mg = item['mg']?.toString() ?? '';
      final cat = item['cat']?.toString() ?? 'hello';
      if (fr.isEmpty) continue;
      final icon = _iconByFr[fr] ?? _catOf(cat).icon;
      parsed.add(_P(fr, mg, icon, cat));
    }
    if (!mounted) return;
    setState(() => _remotePhrases = parsed);
  }

  Future<void> _fetchFilteredFromBackend() async {
    try {
      final data = await const SeraAppApi().visualPhrases(
        query: _query.trim(),
        category: _cat,
      );
      _applyServerPhrases(data['phrases']);
    } catch (_) {}
  }

  void _endSpeak() {
    if (mounted) setState(() => _speaking = null);
  }

  Future<String> _resolveMg() async {
    if (_mgCode != null) return _mgCode!;
    for (final code in ['mg-MG', 'mg']) {
      try {
        final ok = await _tts.isLanguageAvailable(code);
        if (ok == true || ok == 1) return _mgCode = code;
      } catch (_) {}
    }
    return _mgCode = 'fr-FR'; // repli si le malagasy n'est pas installé
  }

  Future<void> _speak(String text, String lang) async {
    if (!_voiceOn || kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      try {
        await const SeraAppApi().visualSpeech(text, lang);
      } catch (_) {}
      return;
    }
    String code = 'fr-FR';
    if (lang == 'mg') {
      code = await _resolveMg();
      if (code == 'fr-FR' && !_warnedMg && mounted) {
        _warnedMg = true;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Voix malagasy non installée : lecture avec la voix française.'),
        ));
      }
    }
    await _tts.stop();
    await _tts.setLanguage(code);
    await _tts.setSpeechRate(_voiceSpeed);
    if (mounted) setState(() => _speaking = text);
    await _tts.speak(text);
    try {
      await const SeraAppApi().visualSpeech(text, lang);
    } catch (_) {}
  }

  void _say(_P p, [String? lang]) {
    final l = lang ?? _voice;
    _speak(l == 'mg' ? p.mg.split(' / ').first : p.fr, l);
  }

  List<_P> get _filtered {
    final q = _norm(_query.trim());
    return _remotePhrases.where((p) {
      final okCat = _cat == 'all' || p.cat == _cat;
      final okQ =
          q.isEmpty || _norm(p.fr).contains(q) || _norm(p.mg).contains(q);
      return okCat && okQ;
    }).toList();
  }

  void _open(_P p) {
    _say(p);
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, __, ___) => _DetailPage(
          phrase: p,
          voice: _voice,
          onSpeak: (l) => _say(p, l),
        ),
        transitionsBuilder: (_, anim, __, child) {
          final curved =
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
                scale: Tween(begin: .95, end: 1.0).animate(curved),
                child: child),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.linux) {
      _tts.stop();
    }
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Retour à l’accueil',
                    onPressed: () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2A6592),
                      fixedSize: const Size(44, 44),
                      side: const BorderSide(color: Color(0xFFE4EAF0)),
                      shape: const CircleBorder(),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Fifandraisana hita maso',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Text('Tsindrio ny hafatra mba hampisehoana sy henoina azy',
                  style: TextStyle(color: Colors.black54)),
            ),
            _buildSearch(),
            const SizedBox(height: 12),
            _buildChips(),
            const SizedBox(height: 12),
            _buildVoiceRow(list.length),
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOut,
                child: list.isEmpty
                    ? const _Empty(key: ValueKey('empty'))
                    : ListView.builder(
                        key: ValueKey('$_cat|$_query'),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final p = list[i];
                          return _Appear(
                            index: i,
                            child: _PhraseCard(
                              phrase: p,
                              voice: _voice,
                              speaking: _speaking != null &&
                                  (_speaking == p.fr ||
                                      _speaking == p.mg.split(' / ').first),
                              onTap: () => _open(p),
                              onSpeak: () => _say(p),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(.06),
                blurRadius: 16,
                offset: const Offset(0, 6)),
          ],
        ),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) {
            setState(() => _query = v);
            _fetchFilteredFromBackend();
          },
          decoration: InputDecoration(
            hintText: 'Mitadiava teny (malagasy na frantsay)…',
            hintStyle: const TextStyle(fontSize: 14, color: Colors.black38),
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: _query.isEmpty
                  ? const SizedBox.shrink(key: ValueKey('a'))
                  : IconButton(
                      key: const ValueKey('b'),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        setState(() {
                          _query = '';
                          _searchCtrl.clear();
                        });
                        _fetchFilteredFromBackend();
                      },
                    ),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildChips() {
    final items = <_Cat>[
      const _Cat('all', 'Tous', Icons.apps_rounded, Colors.black),
      ..._cats,
    ];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = items[i];
          final sel = _cat == c.id;
          return GestureDetector(
            onTap: () {
              setState(() => _cat = c.id);
              _fetchFilteredFromBackend();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: sel ? c.color : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border:
                    Border.all(color: sel ? c.color : const Color(0xFFE4E4EA)),
              ),
              child: Row(
                children: [
                  Icon(c.icon, size: 16, color: sel ? Colors.white : c.color),
                  const SizedBox(width: 6),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 260),
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : Colors.black87),
                    child: Text(c.label),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVoiceRow(int count) {
    final mg = _voice == 'mg';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text('$count messages',
                  key: ValueKey(count),
                  style: const TextStyle(
                      color: Colors.black54, fontWeight: FontWeight.w600)),
            ),
          ),
          const Icon(Icons.record_voice_over, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Container(
            width: 132,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE4E4EA)),
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  alignment: mg ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 66,
                    height: 36,
                    decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(20)),
                  ),
                ),
                Row(
                  children: [
                    for (final v in const [('fr', 'FR'), ('mg', 'MG')])
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _voice = v.$1),
                          child: Center(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _voice == v.$1
                                      ? Colors.white
                                      : Colors.black87),
                              child: Text(v.$2),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Carte de la liste ─────────────────────────

class _PhraseCard extends StatelessWidget {
  final _P phrase;
  final String voice;
  final bool speaking;
  final VoidCallback onTap;
  final VoidCallback onSpeak;
  const _PhraseCard({
    required this.phrase,
    required this.voice,
    required this.speaking,
    required this.onTap,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final cat = _catOf(phrase.cat);
    return _Pressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 14,
                offset: const Offset(0, 5)),
          ],
        ),
        child: Row(
          children: [
            Hero(
              tag: 'icon_${phrase.fr}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: .14),
                  ),
                  child: Icon(phrase.icon, size: 34, color: cat.color),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(voice == 'mg' ? phrase.mg : phrase.fr,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(voice == 'mg' ? phrase.fr : phrase.mg,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: cat.color)),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: cat.color.withOpacity(.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(cat.label,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: cat.color)),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onSpeak,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: speaking ? cat.color : const Color(0xFFF1F1F4),
                  shape: BoxShape.circle,
                ),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 250),
                  scale: speaking ? 1.2 : 1,
                  child: Icon(
                      speaking ? Icons.graphic_eq : Icons.volume_up_rounded,
                      color: speaking ? Colors.white : Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Page plein écran ─────────────────────────

class _DetailPage extends StatefulWidget {
  final _P phrase;
  final String voice;
  final void Function(String lang) onSpeak;
  const _DetailPage(
      {required this.phrase, required this.voice, required this.onSpeak});
  @override
  State<_DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<_DetailPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800))
    ..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.phrase;
    final cat = _catOf(p.cat);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [cat.color, Color.lerp(cat.color, Colors.black, .35)!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 260,
                height: 260,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, __) => Container(
                        width: 160 + 100 * _pulse.value,
                        height: 160 + 100 * _pulse.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white
                              .withOpacity(.22 * (1 - _pulse.value)),
                        ),
                      ),
                    ),
                    Hero(
                      tag: 'icon_${p.fr}',
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                        child: Icon(p.icon, size: 90, color: cat.color),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _Appear(
                index: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(widget.voice == 'mg' ? p.mg : p.fr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(height: 10),
              _Appear(
                index: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(widget.voice == 'mg' ? p.fr : p.mg,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70)),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Row(
                  children: [
                    Expanded(
                        child: _VoiceBtn(
                            label: 'Français',
                            color: cat.color,
                            onTap: () => widget.onSpeak('fr'))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _VoiceBtn(
                            label: 'Malagasy',
                            color: cat.color,
                            onTap: () => widget.onSpeak('mg'))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _VoiceBtn(
      {required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      onTap: onTap,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(30)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.volume_up_rounded, color: color),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Petits helpers d'animation ─────────────────────────

/// Apparition en fondu + glissement, décalée selon l'index.
class _Appear extends StatelessWidget {
  final int index;
  final Widget child;
  const _Appear({required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + index.clamp(0, 10) * 70),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: c),
      ),
      child: child,
    );
  }
}

/// Effet de rebond au toucher.
class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _Pressable({required this.child, required this.onTap});
  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => down = true),
      onTapUp: (_) => setState(() => down = false),
      onTapCancel: () => setState(() => down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: down ? .97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.black26),
          SizedBox(height: 8),
          Text('Aucun message trouvé',
              style: TextStyle(color: Colors.black45, fontSize: 16)),
        ],
      ),
    );
  }
}

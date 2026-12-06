import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../services/sera_app_api.dart';

// ---------- Couleurs ----------

const _bg = Colors.white;
const _ink = Color(0xFF111827);
const _muted = Color(0xFF6B7280);
const _accent = Color(0xFF4F46E5);
const _soft = Color(0xFFF3F4F6);

// ---------- Langues ----------

enum _Lang {
  fr(
    code: 'fr',
    tag: 'fr-FR',
    name: 'Français',
    empty: 'Touchez le micro et parlez…',
    listening: 'ÉCOUTE EN COURS…',
    paused: 'MICRO EN PAUSE',
    hint: 'Écrire pour parler…',
    noMic: 'Micro ou reconnaissance vocale indisponible.',
    noStt: 'Ce téléphone ne reconnaît pas la voix en français.',
    noTts: 'Pas de voix française : texte affiché seulement.',
  ),
  mg(
    code: 'mg',
    tag: 'mg-MG',
    name: 'Malagasy',
    empty: 'Tsindrio ny mikrô dia mitenena…',
    listening: 'MIHAINO…',
    paused: 'MIATO NY MIKRÔ',
    hint: 'Soraty izay tianao holazaina…',
    noMic: 'Tsy mandeha ny mikrô na ny famantarana feo.',
    noStt: 'Tsy mahay mamantatra teny malagasy ity finday ity.',
    noTts: 'Tsy misy feo malagasy: soratra ihany no aseho.',
  ),
  en(
    code: 'en',
    tag: 'en-US',
    name: 'English',
    empty: 'Tap the mic and speak…',
    listening: 'LISTENING…',
    paused: 'MIC PAUSED',
    hint: 'Type to speak…',
    noMic: 'Microphone or speech recognition unavailable.',
    noStt: 'This phone cannot recognise English speech.',
    noTts: 'No English voice: text shown only.',
  );

  const _Lang({
    required this.code,
    required this.tag,
    required this.name,
    required this.empty,
    required this.listening,
    required this.paused,
    required this.hint,
    required this.noMic,
    required this.noStt,
    required this.noTts,
  });

  final String code, tag, name, empty, listening, paused, hint;
  final String noMic, noStt, noTts;
}

class _Msg {
  final String text;
  final bool mine; // true = écrit par le malentendant (lu à voix haute)
  _Msg(this.text, this.mine);
}

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});
  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen>
    with SingleTickerProviderStateMixin {
  final _stt = SpeechToText();
  final _tts = FlutterTts();
  final _ctrl = TextEditingController();
  final List<_Msg> _msgs = [];

  // Le volume ne redessine que le micro, pas tout l'écran.
  final _level = ValueNotifier<double>(0);

  late final AnimationController _anim =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));

  Timer? _restart;
  List<LocaleName> _locales = [];
  _Lang _lang = _Lang.mg;
  bool _ready = false;
  bool _listening = false; // l'utilisateur veut écouter
  bool _typing = false;
  bool _speaking = false;
  String _partial = '';
  int _session = 0; // ignore les résultats d'une ancienne écoute
  double _fontSize = 28;
  double _minLevel = 0, _maxLevel = 1;
  double _voiceSpeed = 0.5;
  bool _voiceOn = true;

  @override
  void initState() {
    super.initState();
    _init();
    _loadHistoryAndSettings();
  }

  Future<void> _loadHistoryAndSettings() async {
    try {
      final results = await Future.wait([
        const SeraAppApi().conversationMessages(),
        const SeraAppApi().settings(),
      ]);
      if (!mounted) return;
      final convData = results[0];
      final settingsData = results[1];
      setState(() {
        final messages = convData['messages'];
        if (messages is List && _msgs.isEmpty) {
          _msgs.addAll(messages.whereType<Map>().map((m) => _Msg(
                m['text']?.toString() ?? '',
                m['spoken'] == true,
              )));
        }
        if (settingsData['voiceSpeed'] is num) {
          _voiceSpeed = (settingsData['voiceSpeed'] as num).toDouble();
        }
        if (settingsData['voiceOn'] is bool) {
          _voiceOn = settingsData['voiceOn'] as bool;
        }
        if (settingsData['language'] is String) {
          final l = settingsData['language'] as String;
          if (l == 'Malagasy') _lang = _Lang.mg;
          if (l == 'English') _lang = _Lang.en;
          if (l == 'Français') _lang = _Lang.fr;
        }
      });
    } catch (_) {}
  }

  Future<void> _init() async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      _ready = false;
      if (mounted) setState(() {});
      return;
    }

    final permission = await Permission.microphone.request();
    if (!permission.isGranted) {
      if (mounted) _snack(_lang.noMic);
      return;
    }

    try {
      _ready = await _stt.initialize(
        onStatus: (s) {
          if (s == 'done' || s == 'notListening') _scheduleRestart();
        },
        onError: (e) {
          // Un silence provoque aussi une "erreur" : on relance dans ce cas.
          if (e.errorMsg.contains('language')) {
            _stopListening();
            _snack(_lang.noStt);
          } else if (e.errorMsg.contains('permission')) {
            _stopListening();
            _snack(_lang.noMic);
          } else {
            _scheduleRestart();
          }
        },
      );
      if (_ready) _locales = await _stt.locales();
      if (!kIsWeb && defaultTargetPlatform != TargetPlatform.linux) {
        await _tts.awaitSpeakCompletion(true);
      }
    } catch (e) {
      debugPrint('Initialisation vocale : $e');
    }
    if (mounted) setState(() {});
  }

  // Identifiant exact utilisé par le téléphone (mg_MG, mg-MG, mg…).
  String? _sttLocale(_Lang lang) {
    // Liste vide : on essaie quand même avec le code standard.
    if (_locales.isEmpty) return lang.tag.replaceAll('-', '_');
    String? fallback;
    for (final l in _locales) {
      final id = l.localeId.replaceAll('_', '-');
      if (id == lang.tag) return l.localeId;
      if (id.split('-').first == lang.code) fallback ??= l.localeId;
    }
    return fallback;
  }

  // ---------- Écoute ----------

  Future<void> _toggleListen() async {
    HapticFeedback.mediumImpact();
    if (_listening) {
      await _stopListening();
      return;
    }
    if (!_ready) {
      final permission = await Permission.microphone.request();
      if (!permission.isGranted) {
        _snack(_lang.noMic);
        return;
      }
      await _init();
      if (!_ready) {
        _snack(_lang.noMic);
        return;
      }
    }
    // Sans ce contrôle, le téléphone transcrirait dans une autre langue.
    if (_sttLocale(_lang) == null) {
      _snack(_lang.noStt);
      return;
    }
    setState(() => _listening = true);
    _anim.repeat();
    await _startSession();
  }

  Future<void> _startSession() async {
    if (!mounted || !_listening || _speaking || _stt.isListening) return;
    setState(_commitPartial);
    final session = ++_session;
    try {
      await _stt.listen(
        listenOptions: SpeechListenOptions(
          partialResults: true,
          listenMode: ListenMode.dictation,
          localeId: _sttLocale(_lang),
          pauseFor: const Duration(seconds: 5),
        ),
        onSoundLevelChange: _onLevel,
        onResult: (r) {
          if (!mounted || session != _session) return;
          setState(() {
            _partial = r.recognizedWords;
            if (r.finalResult) _commitPartial();
          });
        },
      );
    } catch (e) {
      debugPrint('Écoute : $e');
      await _stopListening();
      _snack(_lang.noMic);
    }
  }

  // La reconnaissance s'arrête après une pause : on la relance.
  void _scheduleRestart() {
    if (!mounted || !_listening || _speaking) return;
    _restart?.cancel();
    _restart = Timer(const Duration(milliseconds: 600), _startSession);
  }

  Future<void> _stopListening() async {
    _restart?.cancel();
    _session++;
    if (mounted) {
      setState(() {
        _listening = false;
        _commitPartial();
      });
      _level.value = 0;
      _anim.stop();
    }
    await _stt.cancel();
  }

  void _commitPartial() {
    final t = _partial.trim();
    if (t.isNotEmpty) {
      _msgs.add(_Msg(t, false));
      const SeraAppApi()
          .conversationMessages(
            text: t,
            language: _lang.code,
          )
          .catchError((_) => <String, dynamic>{});
    }
    _partial = '';
  }

  // L'échelle du volume change selon l'appareil : on la normalise.
  void _onLevel(double v) {
    if (!mounted || !_listening) return;
    _minLevel = math.min(_minLevel, v);
    _maxLevel = math.max(_maxLevel, v);
    _level.value = (v - _minLevel) / (_maxLevel - _minLevel);
  }

  // ---------- Écrire pour parler ----------

  Future<void> _speak() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty || _speaking) return;
    if (!_voiceOn || kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      try {
        await const SeraAppApi().conversationMessages(
          text: t,
          language: _lang.code,
          spoken: true,
        );
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _msgs.add(_Msg(t, true));
        _typing = false;
      });
      _ctrl.clear();
      return;
    }
    final resume = _listening;
    _speaking = true; // évite que le micro transcrive la voix de synthèse
    try {
      if (resume) {
        _restart?.cancel();
        _session++;
        _commitPartial();
        await _stt.cancel();
      }
      if (!mounted) return;
      setState(() {
        _msgs.add(_Msg(t, true));
        _typing = false;
      });
      _ctrl.clear();

      const SeraAppApi()
          .conversationMessages(
            text: t,
            language: _lang.code,
            spoken: true,
          )
          .catchError((_) => <String, dynamic>{});

      final candidates = <String>{
        _lang.tag,
        _lang.tag.replaceAll('-', '_'),
        _lang.code,
      };
      String? voiceLocale;
      for (final candidate in candidates) {
        if (await _tts.isLanguageAvailable(candidate) == true) {
          voiceLocale = candidate;
          break;
        }
      }
      if (voiceLocale != null) {
        await _tts.setLanguage(voiceLocale);
        await _tts.setSpeechRate(_voiceSpeed);
        await _tts.speak(t);
      } else {
        _snack(_lang.noTts);
      }
    } catch (e) {
      debugPrint('Synthèse vocale : $e');
      _snack(_lang.noTts);
    } finally {
      _speaking = false;
      if (resume) _scheduleRestart();
    }
  }

  // ---------- Actions ----------

  Future<void> _changeLang(_Lang v) async {
    if (v == _lang) return;
    final resume = _listening;
    await _stopListening();
    if (!mounted) return;
    setState(() => _lang = v);
    if (resume) await _toggleListen();
  }

  void _changeFontSize() =>
      setState(() => _fontSize = _fontSize >= 36 ? 22 : _fontSize + 7);

  Future<void> _clear() async {
    setState(() {
      _msgs.clear();
      _partial = '';
    });
    try {
      await const SeraAppApi().conversationMessages(clear: true);
    } catch (_) {}
    if (_listening) {
      _session++;
      await _stt.cancel();
      _scheduleRestart();
    }
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  void dispose() {
    _restart?.cancel();
    _session++;
    _stt.cancel();
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.linux) {
      _tts.stop();
    }
    _anim.dispose();
    _level.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  // ---------- Interface ----------

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: _accent),
        ),
        child: Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: Column(
              children: [
                _topBar(),
                Expanded(child: _transcript()),
                const SizedBox(height: 20),
                _typing ? _inputBar() : _micArea(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          if (Navigator.of(context).canPop()) const BackButton(color: _muted),
          const SizedBox(width: 8),
          PopupMenuButton<_Lang>(
            initialValue: _lang,
            onSelected: _changeLang,
            itemBuilder: (_) => [
              for (final l in _Lang.values)
                PopupMenuItem(value: l, child: Text(l.name)),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                  color: _soft, borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_lang.name,
                      style: const TextStyle(
                          color: _ink, fontWeight: FontWeight.w600)),
                  const Icon(Icons.expand_more, color: _muted, size: 20),
                ],
              ),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _changeFontSize,
            icon: const Icon(Icons.format_size, color: _muted),
            tooltip: 'Taille du texte',
          ),
          IconButton(
            onPressed: _clear,
            icon: const Icon(Icons.delete_outline, color: _muted),
            tooltip: 'Effacer',
          ),
        ],
      ),
    );
  }

  Widget _transcript() {
    final empty = _msgs.isEmpty && _partial.isEmpty;
    return ShaderMask(
      // Le haut du texte s'efface, le bas reste bien net.
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Color(0x99000000), Colors.black],
        stops: [0.0, 0.3, 0.7],
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: Align(
        alignment: Alignment.bottomLeft,
        child: SingleChildScrollView(
          reverse: true, // suit automatiquement les derniers mots
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SizedBox(
            width: double.infinity,
            child: Text.rich(
              TextSpan(
                children: [
                  if (empty)
                    TextSpan(
                        text: _lang.empty,
                        style: const TextStyle(color: _muted)),
                  for (final m in _msgs)
                    TextSpan(
                        text: m.mine ? '\n${m.text}\n' : '${m.text} ',
                        style: m.mine ? const TextStyle(color: _accent) : null),
                  if (_partial.isNotEmpty) TextSpan(text: '$_partial…'),
                ],
              ),
              style: TextStyle(
                  color: _ink,
                  fontSize: _fontSize,
                  height: 1.3,
                  letterSpacing: -0.3),
            ),
          ),
        ),
      ),
    );
  }

  Widget _micArea() {
    return Column(
      children: [
        Text(
          _listening ? _lang.listening : _lang.paused,
          style: TextStyle(
              color: _listening ? _accent : _muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 2),
        ),
        const SizedBox(height: 12),
        Semantics(
          button: true,
          label: _listening ? 'Arrêter l\'écoute' : 'Écouter',
          child: GestureDetector(
            onTap: _toggleListen,
            child: SizedBox(
              width: 150,
              height: 150,
              child: AnimatedBuilder(
                animation: Listenable.merge([_anim, _level]),
                builder: (_, child) => CustomPaint(
                  painter: _OrbPainter(
                      _anim.value, _listening ? _level.value : 0, _listening),
                  child: child,
                ),
                child: Icon(_listening ? Icons.mic : Icons.mic_none,
                    color: Colors.white, size: 30),
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: () => setState(() => _typing = true),
          icon: const Icon(Icons.keyboard_outlined, color: _muted),
          tooltip: _lang.hint,
        ),
      ],
    );
  }

  Widget _inputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => setState(() => _typing = false),
            icon: const Icon(Icons.close, color: _muted),
            tooltip: 'Fermer',
          ),
          Expanded(
            child: TextField(
              controller: _ctrl,
              autofocus: true,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              style: const TextStyle(fontSize: 20, color: _ink),
              decoration: InputDecoration(
                hintText: _lang.hint,
                filled: true,
                fillColor: _soft,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none),
              ),
              onSubmitted: (_) => _speak(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: _speak,
            icon: const Icon(Icons.volume_up),
            tooltip: 'Parler',
          ),
        ],
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  final double t, level;
  final bool active;
  _OrbPainter(this.t, this.level, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final boost = level * 8;
    final paint = Paint();

    // Disques concentriques
    canvas.drawCircle(c, 56 + boost, paint..color = _accent.withAlpha(18));
    canvas.drawCircle(c, 44 + boost * .7, paint..color = _accent.withAlpha(40));
    canvas.drawCircle(c, 32 + boost * .4, paint..color = _accent);

    // Anneau de points qui ondule avec la voix
    paint.color = _accent.withAlpha(active ? 160 : 60);
    for (var ring = 0; ring < 4; ring++) {
      for (var i = 0; i < 90; i++) {
        final a = i / 90 * 2 * math.pi + ring * .035;
        final wave = math.sin(a * 5 + t * 2 * math.pi + ring) *
            (active ? 1 + level * 5 : .5);
        final r = 57 + ring * 3.5 + wave + boost * .5;
        canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r, .8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.t != t || old.level != level || old.active != active;
}

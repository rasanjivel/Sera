import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/sera_app_api.dart';

const _ink = Color(0xFF1F1F1F);
const _muted = Color(0xFF6F6F73);
const _page = Colors.white;
const _surface = Color(0xFFF7FAFC);
const _line = Color(0xFFE4EAF0);
const _accent = Color(0xFF2A6592);

// ---------- Textes de l'interface ----------

enum _Lang { mg, fr, en }

class _Ui {
  final String tag, title, intro, number, send, show, choose, cancel, save;
  final String numberHint, smsReady, smsError, noVoice, repeat, close;
  const _Ui({
    required this.tag,
    required this.title,
    required this.intro,
    required this.number,
    required this.send,
    required this.show,
    required this.choose,
    required this.cancel,
    required this.save,
    required this.numberHint,
    required this.smsReady,
    required this.smsError,
    required this.noVoice,
    required this.repeat,
    required this.close,
  });
}

const _ui = {
  _Lang.mg: _Ui(
    tag: 'mg-MG',
    title: 'Fanairana',
    intro:
        'Raha mila fanampiana ianao, dia iangaviana hisafidy izay mahazo anao.',
    number: 'Laharana',
    send: 'Alefaso ny fanairana',
    show: 'Aseho ny hafatra',
    choose: 'Misafidiana fanairana aloha.',
    cancel: 'Ajanony',
    save: 'Tehirizo',
    numberHint: 'Laharan\'ny olona atokisanao',
    smsReady: 'Tsindrio "Alefa" ao amin\'ny SMS mba handefasana azy.',
    smsError: 'Tsy afaka nanokatra ny SMS.',
    noVoice: 'Tsy misy feo malagasy ity finday ity.',
    repeat: 'Vakio indray',
    close: 'Hidio',
  ),
  _Lang.fr: _Ui(
    tag: 'fr-FR',
    title: 'Alerte',
    intro: 'Si vous avez besoin d\'aide, choisissez ce qui vous arrive.',
    number: 'Numéro',
    send: 'Envoyer l\'alerte',
    show: 'Montrer le message',
    choose: 'Choisissez d\'abord une alerte.',
    cancel: 'Annuler',
    save: 'Enregistrer',
    numberHint: 'Numéro d\'une personne de confiance',
    smsReady: 'Appuyez sur "Envoyer" dans les SMS pour la transmettre.',
    smsError: 'Impossible d\'ouvrir les SMS.',
    noVoice: 'Pas de voix française sur ce téléphone.',
    repeat: 'Répéter à voix haute',
    close: 'Fermer',
  ),
  _Lang.en: _Ui(
    tag: 'en-US',
    title: 'Alert',
    intro: 'If you need help, please choose what is happening to you.',
    number: 'Number',
    send: 'Send the alert',
    show: 'Show the message',
    choose: 'Choose an alert first.',
    cancel: 'Cancel',
    save: 'Save',
    numberHint: 'Number of someone you trust',
    smsReady: 'Press "Send" in your messaging app to deliver it.',
    smsError: 'Could not open the messaging app.',
    noVoice: 'No English voice on this phone.',
    repeat: 'Read again',
    close: 'Close',
  ),
};

// ---------- Alertes ----------

class _Text {
  final String title, description, message;
  const _Text(this.title, this.description, this.message);
}

class _Alert {
  final IconData icon;
  final Color color;
  final Map<_Lang, _Text> texts;
  const _Alert(this.icon, this.color, this.texts);
}

const _alerts = [
  _Alert(Icons.warning_amber_rounded, Color(0xFFD32F2F), {
    _Lang.mg: _Text('Loza', 'Misy loza manakaiky ahy',
        'Manana olana amin\'ny fandrenesana aho. Misy loza. Vonjeo aho azafady.'),
    _Lang.fr: _Text('Danger', 'Un danger près de moi',
        'Je suis malentendant. Il y a un danger. Aidez-moi, s\'il vous plaît.'),
    _Lang.en: _Text('Danger', 'There is danger near me',
        'I am hard of hearing. There is a danger. Please help me.'),
  }),
  _Alert(Icons.medical_services_rounded, Color(0xFF7B1FA2), {
    _Lang.mg: _Text('Aretina', 'Tsy salama aho, mila dokotera',
        'Manana olana amin\'ny fandrenesana aho. Tsy salama aho. Antsoy dokotera azafady.'),
    _Lang.fr: _Text('Maladie', 'Je me sens mal',
        'Je suis malentendant. Je me sens mal. Appelez un médecin, s\'il vous plaît.'),
    _Lang.en: _Text('Illness', 'I feel unwell',
        'I am hard of hearing. I feel unwell. Please call a doctor.'),
  }),
  _Alert(Icons.local_fire_department_rounded, Color(0xFFE65100), {
    _Lang.mg: _Text('Afo', 'Misy afo na setroka',
        'Manana olana amin\'ny fandrenesana aho. Misy afo mirehitra. Antsoy ny mpamonjy voina azafady.'),
    _Lang.fr: _Text('Incendie', 'Du feu ou de la fumée',
        'Je suis malentendant. Il y a un incendie. Appelez les pompiers, s\'il vous plaît.'),
    _Lang.en: _Text('Fire', 'Fire or smoke',
        'I am hard of hearing. There is a fire. Please call the fire brigade.'),
  }),
  _Alert(Icons.car_crash_rounded, Color(0xFF925F00), {
    _Lang.mg: _Text('Loza tsy nampoizina', 'Misy olona naratra',
        'Manana olana amin\'ny fandrenesana aho. Misy olona naratra. Antsoy ny vonjy aina azafady.'),
    _Lang.fr: _Text('Accident', 'Une personne est blessée',
        'Je suis malentendant. Il y a un accident. Appelez les secours, s\'il vous plaît.'),
    _Lang.en: _Text('Accident', 'Someone is injured',
        'I am hard of hearing. There is an accident. Please call for help.'),
  }),
  _Alert(Icons.local_police_rounded, Color(0xFF1565C0), {
    _Lang.mg: _Text('Fandriampahalemana', 'Tandindonin-doza na nisy nangalatra',
        'Manana olana amin\'ny fandrenesana aho. Tandindonin-doza aho. Antsoy ny polisy azafady.'),
    _Lang.fr: _Text('Sécurité', 'Je suis menacé ou volé',
        'Je suis malentendant. Je ne suis pas en sécurité. Appelez la police, s\'il vous plaît.'),
    _Lang.en: _Text('Security', 'I am threatened or robbed',
        'I am hard of hearing. I am not safe. Please call the police.'),
  }),
  _Alert(Icons.front_hand_rounded, Color(0xFF2E7D32), {
    _Lang.mg: _Text('Mila fanampiana', 'Very aho na mila fanampiana',
        'Manana olana amin\'ny fandrenesana aho. Mila fanampiana aho. Soraty amiko azafady.'),
    _Lang.fr: _Text('Besoin d\'aide', 'Je suis perdu ou bloqué',
        'Je suis malentendant. J\'ai besoin d\'aide. Écrivez-moi, s\'il vous plaît.'),
    _Lang.en: _Text('Need help', 'I am lost or stuck',
        'I am hard of hearing. I need help. Please write to me.'),
  }),
];

// ---------- Page ----------

class AlertScreen extends StatefulWidget {
  /// Numéro de la personne de confiance (facultatif).
  final String? contact;
  const AlertScreen({super.key, this.contact});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {
  // Gardé tant que l'application reste ouverte.
  static String? _savedNumber;

  _Lang _lang = _Lang.mg;
  _Alert? _selected;
  bool _sending = false;
  double _voiceSpeed = 0.45;
  bool _voiceOn = true;
  bool _vibrationOn = true;

  _Ui get t => _ui[_lang]!;
  String? get _number => _savedNumber ?? widget.contact;

  @override
  void initState() {
    super.initState();
    _loadAlertData();
  }

  Future<void> _loadAlertData() async {
    try {
      final results = await Future.wait([
        const SeraAppApi().alerts(),
        const SeraAppApi().settings(),
      ]);
      if (!mounted) return;
      final alertsData = results[0];
      final settingsData = results[1];
      setState(() {
        final phone = alertsData['defaultPhone']?.toString().trim();
        if (phone != null && phone.isNotEmpty) {
          _savedNumber = phone;
        }
        if (settingsData['voiceSpeed'] is num) {
          _voiceSpeed = (settingsData['voiceSpeed'] as num).toDouble();
        }
        if (settingsData['voiceOn'] is bool) {
          _voiceOn = settingsData['voiceOn'] as bool;
        }
        if (settingsData['vibration'] is bool) {
          _vibrationOn = settingsData['vibration'] as bool;
        }
      });
    } catch (_) {}
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<bool> _editNumber() async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _NumberDialog(ui: t, initial: _number ?? ''),
    );
    if (value == null || !mounted) return false;
    setState(() => _savedNumber = value);
    try {
      await const SeraAppApi().contacts(
        phone: value,
        updateDefaultPhone: true,
      );
    } catch (_) {}
    return true;
  }

  // Ouvre l'application SMS avec le message prêt à partir.
  Future<void> _send() async {
    final alert = _selected;
    if (alert == null) return _snack(t.choose);
    if (_sending) return;
    setState(() => _sending = true);
    try {
      if ((_number ?? '').trim().isEmpty && !await _editNumber()) return;
      if (_vibrationOn) HapticFeedback.heavyImpact();
      await const SeraAppApi().alerts(
        kind: alert.texts[_lang]!.title,
        language: _lang.name,
        phone: _number,
        message: alert.texts[_lang]!.message,
      );
      final body = Uri.encodeComponent(alert.texts[_lang]!.message);
      final opened = await launchUrl(Uri.parse('sms:${_number!}?body=$body'));
      _snack(opened ? t.smsReady : 'Fanairana voatahiry (${_number!}).');
    } catch (e) {
      debugPrint('SMS : $e');
      _snack(t.smsError);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _show() {
    final alert = _selected;
    if (alert == null) return _snack(t.choose);
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => _AlertDisplay(
              alert: alert,
              lang: _lang,
              voiceOn: _voiceOn,
              voiceSpeed: _voiceSpeed,
              vibrationOn: _vibrationOn,
            )));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _page,
        body: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  children: [
                    Center(child: _languageSwitch()),
                    const SizedBox(height: 28),
                    Text(
                      t.intro,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _list(),
                  ],
                ),
              ),
              _actions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          if (Navigator.of(context).canPop())
            const BackButton(color: _ink)
          else
            const SizedBox(width: 12),
          Expanded(
            child: Text(t.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: _ink)),
          ),
          OutlinedButton.icon(
            onPressed: _editNumber,
            style: OutlinedButton.styleFrom(
              foregroundColor: _accent,
              side: const BorderSide(color: _line),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            icon: const Icon(Icons.contact_phone_outlined, size: 18),
            label: Text(t.number),
          ),
        ],
      ),
    );
  }

  Widget _languageSwitch() {
    const names = {
      _Lang.mg: 'Malagasy',
      _Lang.fr: 'Français',
      _Lang.en: 'English',
    };
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _line),
      ),
      child: Wrap(
        children: [
          for (final l in _Lang.values)
            Semantics(
              button: true,
              selected: l == _lang,
              child: GestureDetector(
                onTap: () => setState(() => _lang = l),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: l == _lang ? _accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(names[l]!,
                      style: TextStyle(
                          color: l == _lang ? Colors.white : _muted,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _list() {
    return Material(
      color: Colors.white,
      elevation: 1,
      shadowColor: _ink.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: _line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < _alerts.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: _line),
            _row(_alerts[i]),
          ],
        ],
      ),
    );
  }

  Widget _row(_Alert a) {
    final text = a.texts[_lang]!;
    final selected = a == _selected;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selected = a);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          color: selected ? a.color.withValues(alpha: 0.08) : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text.title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(text.description,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.35,
                          color: _muted,
                        )),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected ? a.color : a.color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  selected ? Icons.check_rounded : a.icon,
                  color: selected ? Colors.white : a.color,
                  size: 23,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _send,
              style: FilledButton.styleFrom(
                backgroundColor: _selected?.color ?? _ink,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _selected?.color ?? _ink,
                disabledForegroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                t.send,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _show,
              style: OutlinedButton.styleFrom(
                foregroundColor: _ink,
                side: const BorderSide(color: _line),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.visibility_outlined),
              label: Text(t.show),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Saisie du numéro ----------

class _NumberDialog extends StatefulWidget {
  final _Ui ui;
  final String initial;
  const _NumberDialog({required this.ui, required this.initial});

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _ctrl = TextEditingController(text: widget.initial);

  // Au moins 3 chiffres, avec un "+" facultatif.
  bool get _valid =>
      RegExp(r'^\+?[0-9]{3,15}$').hasMatch(_ctrl.text.replaceAll(' ', ''));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.ui.number),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        keyboardType: TextInputType.phone,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(helperText: widget.ui.numberHint),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.ui.cancel)),
        FilledButton(
          onPressed: _valid
              ? () => Navigator.pop(context, _ctrl.text.replaceAll(' ', ''))
              : null,
          child: Text(widget.ui.save),
        ),
      ],
    );
  }
}

// ---------- Message en plein écran ----------

class _AlertDisplay extends StatefulWidget {
  final _Alert alert;
  final _Lang lang;
  final bool voiceOn;
  final double voiceSpeed;
  final bool vibrationOn;
  const _AlertDisplay({
    required this.alert,
    required this.lang,
    this.voiceOn = true,
    this.voiceSpeed = 0.45,
    this.vibrationOn = true,
  });

  @override
  State<_AlertDisplay> createState() => _AlertDisplayState();
}

class _AlertDisplayState extends State<_AlertDisplay> {
  final _tts = FlutterTts();
  bool _noVoice = false;

  @override
  void initState() {
    super.initState();
    if (widget.vibrationOn) HapticFeedback.vibrate();
    if (widget.voiceOn) {
      _speak();
    } else {
      _noVoice = true;
    }
  }

  Future<void> _speak() async {
    if (!widget.voiceOn ||
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.linux) {
      if (mounted) setState(() => _noVoice = true);
      return;
    }
    final tag = _ui[widget.lang]!.tag;
    try {
      await _tts.stop();
      final available = await _tts.isLanguageAvailable(tag);
      if (!mounted) return;
      if (available != true) {
        setState(() => _noVoice = true);
        return;
      }
      await _tts.setLanguage(tag);
      await _tts.setSpeechRate(widget.voiceSpeed);
      if (!mounted) return;
      await _tts.speak(widget.alert.texts[widget.lang]!.message);
    } catch (e) {
      debugPrint('Synthèse vocale : $e');
      if (mounted) setState(() => _noVoice = true);
    }
  }

  @override
  void dispose() {
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.linux) {
      _tts.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = _ui[widget.lang]!;
    final a = widget.alert;
    final text = a.texts[widget.lang]!;
    return Scaffold(
      backgroundColor: a.color,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Icon(a.icon, color: Colors.white, size: 88),
                        const SizedBox(height: 24),
                        Text(text.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                height: 1.35)),
                        if (_noVoice) ...[
                          const SizedBox(height: 24),
                          Text(ui.noVoice,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (!_noVoice)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _speak,
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _ink,
                        padding: const EdgeInsets.all(16)),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: Text(ui.repeat),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(ui.close,
                    style: const TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

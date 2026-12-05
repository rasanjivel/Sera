import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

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

class _ConversationScreenState extends State<ConversationScreen> {
  final _stt = SpeechToText();
  final _tts = FlutterTts();
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [];
  bool _ready = false, _listening = false;
  String _partial = '';
  String _locale = 'fr_FR';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    _ready = await _stt.initialize(
      onStatus: (s) {
        if ((s == 'done' || s == 'notListening') && mounted) {
          setState(() => _listening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => _listening = false);
      },
    );
    await _tts.setLanguage(_locale.replaceAll('_', '-'));
    if (mounted) setState(() {});
  }

  Future<void> _toggleListen() async {
    if (_listening) {
      await _stt.stop();
      setState(() => _listening = false);
      return;
    }
    if (!_ready) {
      _snack('Micro ou reconnaissance vocale indisponible.');
      return;
    }
    setState(() {
      _listening = true;
      _partial = '';
    });
    await _stt.listen(
      localeId: _locale,
      listenOptions: SpeechListenOptions(
          partialResults: true, listenMode: ListenMode.dictation),
      onResult: (r) {
        setState(() {
          _partial = r.recognizedWords;
          if (r.finalResult && _partial.isNotEmpty) {
            _msgs.add(_Msg(_partial, false));
            _partial = '';
            _scrollDown();
          }
        });
      },
    );
  }

  Future<void> _speak() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    setState(() => _msgs.add(_Msg(t, true)));
    _ctrl.clear();
    _scrollDown();
    await _tts.setLanguage(_locale.replaceAll('_', '-'));
    await _tts.speak(t);
  }

  void _scrollDown() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent + 120,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut);
        }
      });

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  void dispose() {
    _stt.stop();
    _tts.stop();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversation'),
        actions: [
          DropdownButton<String>(
            value: _locale,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'fr_FR', child: Text('FR')),
              DropdownMenuItem(value: 'en_US', child: Text('EN')),
            ],
            onChanged: (v) => setState(() => _locale = v!),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              children: [
                for (final m in _msgs)
                  Align(
                    alignment:
                        m.mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * .8),
                      decoration: BoxDecoration(
                        color: m.mine
                            ? cs.primaryContainer
                            : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(m.text, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                if (_partial.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(_partial,
                        style: TextStyle(
                            fontSize: 22,
                            fontStyle: FontStyle.italic,
                            color: cs.outline)),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  IconButton.filled(
                    iconSize: 32,
                    style: IconButton.styleFrom(
                        backgroundColor: _listening ? Colors.red : null),
                    onPressed: _toggleListen,
                    icon: Icon(_listening ? Icons.stop : Icons.mic),
                    tooltip: 'Écouter',
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: const TextStyle(fontSize: 20),
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                          hintText: 'Écrire pour parler…',
                          border: OutlineInputBorder()),
                      onSubmitted: (_) => _speak(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    iconSize: 32,
                    onPressed: _speak,
                    icon: const Icon(Icons.volume_up),
                    tooltip: 'Parler',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

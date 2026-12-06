import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../services/sera_app_api.dart';

/// Sous-titres en direct pour suivre un cours : écoute en continu,
/// texte agrandi, copie des notes.
class SubtitlesScreen extends StatefulWidget {
  const SubtitlesScreen({super.key});
  @override
  State<SubtitlesScreen> createState() => _SubtitlesScreenState();
}

class _SubtitlesScreenState extends State<SubtitlesScreen> {
  final _stt = SpeechToText();
  final _scroll = ScrollController();
  bool _ready = false, _running = false;
  String _locale = 'fr_FR';
  String _final = '';
  String _partial = '';
  double _size = 28;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _init();
  }

  Future<void> _init() async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.linux) {
      _ready = false;
      if (mounted) setState(() {});
      return;
    }

    try {
      _ready = await _stt.initialize(
        onStatus: (s) {
          // La reconnaissance s'arrête seule après un silence : on relance.
          if ((s == 'done' || s == 'notListening') && _running && mounted) {
            Future.delayed(const Duration(milliseconds: 300), _listen);
          }
        },
        onError: (_) {
          if (_running && mounted) {
            Future.delayed(const Duration(seconds: 1), _listen);
          }
        },
      );
    } catch (_) {
      _ready = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _listen() async {
    if (!_running || !_ready || _stt.isListening) return;
    await _stt.listen(
      localeId: _locale,
      listenFor: const Duration(minutes: 5),
      pauseFor: const Duration(seconds: 20),
      listenOptions: SpeechListenOptions(
          partialResults: true, listenMode: ListenMode.dictation),
      onResult: (r) {
        setState(() {
          _partial = r.recognizedWords;
          if (r.finalResult && _partial.isNotEmpty) {
            _final += '${_final.isEmpty ? '' : ' '}$_partial';
            const SeraAppApi().subtitleSegments(
              text: _partial,
              locale: _locale,
            );
            _partial = '';
          }
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            _scroll.jumpTo(_scroll.position.maxScrollExtent);
          }
        });
      },
    );
  }

  void _toggle() {
    if (!_ready) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('La reconnaissance vocale n’est pas disponible sur Linux.'),
        ),
      );
      return;
    }

    if (_running) {
      _running = false;
      _stt.stop();
    } else {
      _running = true;
      _listen();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _running = false;
    _stt.stop();
    WakelockPlus.disable();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sous-titres du cours'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Copier les notes',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: '$_final $_partial'));
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Notes copiées')));
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Effacer',
            onPressed: () => setState(() {
              _final = '';
              _partial = '';
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 12),
              const Icon(Icons.text_fields),
              Expanded(
                child: Slider(
                  min: 18,
                  max: 56,
                  value: _size,
                  onChanged: (v) => setState(() => _size = v),
                ),
              ),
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
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: _final),
                    TextSpan(
                        text: _partial.isEmpty ? '' : ' $_partial',
                        style: TextStyle(color: Theme.of(context).hintColor)),
                  ]),
                  style: TextStyle(fontSize: _size, height: 1.4),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _running ? Colors.red : null,
        onPressed: _toggle,
        icon: Icon(_running ? Icons.stop : Icons.mic),
        label: Text(_running ? 'Arrêter' : 'Démarrer le cours'),
      ),
    );
  }
}

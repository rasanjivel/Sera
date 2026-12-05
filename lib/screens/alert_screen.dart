import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:noise_meter/noise_meter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vibration/vibration.dart';

/// Surveille le niveau sonore ; un bruit fort (sonnette, klaxon, alarme,
/// appel) déclenche vibration + flash plein écran.
class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});
  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {
  final _meter = NoiseMeter();
  StreamSubscription<NoiseReading>? _sub;
  bool _active = false;
  bool _flash = false;
  double _db = 0;
  double _threshold = 75;
  DateTime _last = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> _start() async {
    final st = await Permission.microphone.request();
    if (!st.isGranted) {
      _snack('Autorisez le micro pour activer la surveillance.');
      return;
    }
    _sub = _meter.noise.listen((r) {
      setState(() => _db = r.meanDecibel);
      if (r.meanDecibel >= _threshold &&
          DateTime.now().difference(_last).inSeconds >= 3) {
        _last = DateTime.now();
        _trigger();
      }
    }, onError: (_) => _snack('Erreur du micro.'));
    setState(() => _active = true);
  }

  void _stop() {
    _sub?.cancel();
    _sub = null;
    setState(() => _active = false);
  }

  Future<void> _trigger() async {
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(pattern: [0, 500, 200, 500, 200, 500]);
    }
    for (var i = 0; i < 6 && mounted; i++) {
      setState(() => _flash = !_flash);
      await Future.delayed(const Duration(milliseconds: 250));
    }
    if (mounted) setState(() => _flash = false);
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _flash ? Colors.red : null,
      appBar: AppBar(title: const Text('Alertes sonores')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(_active ? Icons.hearing : Icons.hearing_disabled, size: 90),
            const SizedBox(height: 12),
            Text('${_db.toStringAsFixed(0)} dB',
                style:
                    const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            LinearProgressIndicator(
                value: (_db / 110).clamp(0.0, 1.0), minHeight: 12),
            const SizedBox(height: 24),
            Text('Seuil de détection : ${_threshold.toStringAsFixed(0)} dB'),
            Slider(
              min: 50,
              max: 100,
              value: _threshold,
              onChanged: (v) => setState(() => _threshold = v),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(60),
                  backgroundColor: _active ? Colors.red : null),
              onPressed: _active ? _stop : _start,
              icon: Icon(_active ? Icons.stop : Icons.play_arrow),
              label: Text(_active ? 'Arrêter la surveillance' : 'Activer'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              onPressed: _trigger,
              icon: const Icon(Icons.notifications_active),
              label: const Text('Tester l\'alerte'),
            ),
          ],
        ),
      ),
    );
  }
}

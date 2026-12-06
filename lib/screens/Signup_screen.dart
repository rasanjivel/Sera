import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/sera_auth_api.dart';
import 'welcome_screen.dart' hide LoginScreen, SignUpScreen;
import 'Login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, this.onSuccess, this.onLogin});

  /// Appelé après une inscription réussie.
  final VoidCallback? onSuccess;

  /// Par défaut : ouvre la page de connexion.
  final VoidCallback? onLogin;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _accepted = false;
  bool _loading = false;
  int _score = 0;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  int _computeScore(String p) {
    var s = 0;
    if (p.length >= 6) s++;
    if (p.length >= 10) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'[0-9]').hasMatch(p) || RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      s++;
    }
    return s;
  }

  String? _validateName(String? v) {
    if ((v ?? '').trim().length < 2) return 'Ampidiro ny anaranao.';
    return null;
  }

  String? _validateEmail(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Ampidiro ny adiresy mailakao.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Adiresy mailaka tsy mety.';
    }
    return null;
  }

  String? _validatePhone(String? v) {
    final t = (v ?? '').replaceAll(RegExp(r'[\s.-]'), '');
    if (t.isEmpty) return null; // facultatif
    if (!RegExp(r'^(\+?261|0)?3[2-9][0-9]{7}$').hasMatch(t)) {
      return 'Laharana finday tsy mety.';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if ((v ?? '').length < 6) return 'Farafahakeliny 6 ny isan’ny litera.';
    return null;
  }

  String? _validateConfirm(String? v) {
    if (v != _password.text) return 'Tsy mitovy ny teny miafina.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      return;
    }
    if (!_accepted) {
      HapticFeedback.mediumImpact();
      seraSnack(context, 'Ekeo aloha ny Fepetra fampiasana.');
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _loading = true);

    try {
      await const SeraAuthApi().register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text,
        password: _password.text,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      if (widget.onSuccess != null) {
        widget.onSuccess!();
      } else {
        seraSnack(context, 'Voaforona soa aman-tsara ny kaontinao!');
        _goLogin();
      }
    } on SeraApiException catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      seraSnack(context, error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      seraSnack(context, 'Tsy afaka mifandray amin’ny serveur.');
    }
  }

  void _goLogin() {
    if (widget.onLogin != null) {
      widget.onLogin!();
    } else {
      Navigator.of(context).pushReplacement(seraRoute(const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SeraAuthShell(
      title: 'Mamoròna kaonty',
      subtitle: 'Miaraha amin’ny SERA mba hifandray tsy misy sakana.',
      builder: (context, anim) => Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SeraStagger(
              animation: anim,
              index: 0,
              child: SeraField(
                label: 'Anarana feno',
                hint: 'Ohatra: Rakoto Jean',
                icon: Icons.person_outline_rounded,
                controller: _name,
                keyboardType: TextInputType.name,
                validator: _validateName,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 1,
              child: SeraField(
                label: 'Adiresy mailaka',
                hint: 'anarana@mailaka.com',
                icon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 2,
              child: SeraField(
                label: 'Laharana finday (tsy voatery)',
                hint: '034 00 000 00',
                icon: Icons.phone_outlined,
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: _validatePhone,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SeraField(
                    label: 'Teny miafina',
                    hint: '••••••••',
                    icon: Icons.lock_outline_rounded,
                    controller: _password,
                    obscure: true,
                    validator: _validatePassword,
                    onChanged: (v) => setState(() => _score = _computeScore(v)),
                  ),
                  _StrengthMeter(score: _score),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 4,
              child: SeraField(
                label: 'Avereno ny teny miafina',
                hint: '••••••••',
                icon: Icons.lock_reset_rounded,
                controller: _confirm,
                obscure: true,
                textInputAction: TextInputAction.done,
                validator: _validateConfirm,
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(height: 16),
            SeraStagger(
              animation: anim,
              index: 5,
              child: _TermsCheck(
                accepted: _accepted,
                onChanged: (v) => setState(() => _accepted = v),
              ),
            ),
            const SizedBox(height: 18),
            SeraStagger(
              animation: anim,
              index: 6,
              child: SeraButton(
                label: 'Mamoròna kaonty',
                loading: _loading,
                onTap: _submit,
              ),
            ),
            const SizedBox(height: 14),
            SeraStagger(
              animation: anim,
              index: 7,
              child: SeraSwitchLink(
                question: 'Efa manana kaonty ve ianao?',
                action: 'Miditra',
                onTap: _goLogin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// JAUGE DE FORCE DU MOT DE PASSE
// ---------------------------------------------------------------------------

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.score});

  final int score;

  static const _colors = [
    Color(0xFFE0E0E3),
    Color(0xFFE5484D),
    Color(0xFFF5A524),
    kSeraBlueDeep,
    Color(0xFF30A46C),
  ];
  static const _labels = ['', 'Malemy', 'Antonony', 'Tsara', 'Mahery'];

  @override
  Widget build(BuildContext context) {
    final color = _colors[score];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    height: 5,
                    margin: EdgeInsets.only(right: i == 3 ? 0 : 5),
                    decoration: BoxDecoration(
                      color: i < score ? color : _colors[0],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 64,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                _labels[score],
                key: ValueKey(score),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CASE À COCHER ANIMÉE
// ---------------------------------------------------------------------------

class _TermsCheck extends StatelessWidget {
  const _TermsCheck({required this.accepted, required this.onChanged});

  final bool accepted;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onChanged(!accepted);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: accepted ? kSeraInk : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: accepted ? kSeraInk : kSeraMuted,
                width: 1.6,
              ),
            ),
            child: AnimatedScale(
              scale: accepted ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.check_rounded,
                  size: 16, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2),
              child: Text(
                'Manaiky ny Fepetra fampiasana sy ny Politikan’ny '
                'fiainana manokana aho.',
                style: TextStyle(color: kSeraMuted, fontSize: 12, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

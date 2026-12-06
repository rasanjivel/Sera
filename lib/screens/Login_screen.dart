import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/sera_auth_api.dart';
import 'welcome_screen.dart' hide LoginScreen, SignUpScreen;
import 'Signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onSuccess, this.onSignUp});

  /// Appelé après une connexion réussie (ex. aller à l'accueil).
  final VoidCallback? onSuccess;

  /// Par défaut : ouvre la page d'inscription.
  final VoidCallback? onSignUp;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Ampidiro ny adiresy mailakao.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Adiresy mailaka tsy mety.';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if ((v ?? '').isEmpty) return 'Ampidiro ny teny miafinao.';
    if (v!.length < 6) return 'Farafahakeliny 6 ny isan’ny litera.';
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() => _loading = true);

    try {
      await const SeraAuthApi().login(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      if (widget.onSuccess != null) {
        widget.onSuccess!();
      } else {
        seraSnack(context, 'Tafiditra soa aman-tsara!');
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

  void _goSignUp() {
    if (widget.onSignUp != null) {
      widget.onSignUp!();
    } else {
      Navigator.of(context).pushReplacement(seraRoute(const SignUpScreen()));
    }
  }

  Future<void> _forgotPassword() async {
    final emailCtrl = TextEditingController(text: _email.text.trim());
    final codeCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    var stepReset = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Fanavaozana teny miafina'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Adiresy mailaka'),
              ),
              if (stepReset) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'Kaody fanamarinana'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Teny miafina vaovao'),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Ajanony'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  if (!stepReset) {
                    final res = await const SeraAuthApi().forgotPassword(
                      email: emailCtrl.text.trim(),
                    );
                    if (!ctx.mounted) return;
                    if (res['resetCode'] is String) {
                      codeCtrl.text = res['resetCode'] as String;
                    }
                    setDialog(() => stepReset = true);
                    if (mounted) {
                      seraSnack(context, res['message']?.toString() ?? 'Kaody nalefa.');
                    }
                  } else {
                    final res = await const SeraAuthApi().forgotPassword(
                      email: emailCtrl.text.trim(),
                      code: codeCtrl.text.trim(),
                      newPassword: passCtrl.text,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      seraSnack(context, res['message']?.toString() ?? 'Voaova ny teny miafina.');
                    }
                  }
                } on SeraApiException catch (e) {
                  if (mounted) seraSnack(context, e.message);
                } catch (_) {
                  if (mounted) seraSnack(context, 'Tsy afaka mifandray amin’ny serveur.');
                }
              },
              child: Text(stepReset ? 'Ovay' : 'Alefaso'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SeraAuthShell(
      title: 'Miditra',
      subtitle: 'Tonga soa indray! Midira amin’ny kaontinao mba hanohizana.',
      builder: (context, anim) => Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SeraStagger(
              animation: anim,
              index: 0,
              child: SeraField(
                label: 'Adiresy mailaka',
                hint: 'anarana@mailaka.com',
                icon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
            ),
            const SizedBox(height: 16),
            SeraStagger(
              animation: anim,
              index: 1,
              child: SeraField(
                label: 'Teny miafina',
                hint: '••••••••',
                icon: Icons.lock_outline_rounded,
                controller: _password,
                obscure: true,
                textInputAction: TextInputAction.done,
                validator: _validatePassword,
                onSubmitted: (_) => _submit(),
              ),
            ),
            SeraStagger(
              animation: anim,
              index: 2,
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _forgotPassword,
                  child: const Text(
                    'Hadino ny teny miafina?',
                    style: TextStyle(
                      color: kSeraBlueDeep,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SeraStagger(
              animation: anim,
              index: 3,
              child: SeraButton(
                label: 'Miditra',
                loading: _loading,
                onTap: _submit,
              ),
            ),
            const SizedBox(height: 18),
            SeraStagger(
              animation: anim,
              index: 4,
              child: SeraSwitchLink(
                question: 'Tsy mbola manana kaonty ve ianao?',
                action: 'Mamoròna kaonty vaovao',
                onTap: _goSignUp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:unipal_api/unipal_api.dart';

import '../i18n.dart';
import '../session.dart';
import '../widgets/mark.dart';
import '../widgets/ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;
  bool _hidden = true;

  Future<void> _submit() async {
    final s = context.s;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await SessionScope.of(context).login(_email.text.trim(), _password.text);
    } on ApiException catch (e) {
      setState(
        () => _error = switch (e.status) {
          422 => s.wrongCredentials,
          429 => s.tooManyAttempts,
          _ => s.signInFailed,
        },
      );
    } catch (_) {
      setState(() => _error = s.offline);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final session = SessionScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand header: the mark, the tagline, and the language switch.
            Container(
              color: scheme.primary,
              padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 12, 24, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Mark(size: 40, color: scheme.onPrimary),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => session.setLanguage(s.isAr ? 'en' : 'ar'),
                        style: TextButton.styleFrom(foregroundColor: scheme.onPrimary),
                        icon: const Icon(Icons.translate, size: 18),
                        label: Text(s.isAr ? 'English' : 'العربية'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                    s.tagline,
                    style: text.headlineMedium?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(s.welcomeBack, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(s.signInLine, style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      decoration: InputDecoration(labelText: s.email, prefixIcon: const Icon(Icons.mail_outline)),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _password,
                      obscureText: _hidden,
                      textDirection: TextDirection.ltr,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: s.password,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _hidden = !_hidden),
                          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        ),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: context.semantic.danger.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(_error!, style: TextStyle(color: context.semantic.danger)),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                      child: Text(_busy ? s.signingIn : s.signIn),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

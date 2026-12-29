import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_controller.dart';

String? _required(String? value) =>
    (value == null || value.trim().isEmpty) ? S.required : null;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.from});

  /// Where to go back after signing in.
  final String? from;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _needsCode = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    try {
      await ref
          .read(authProvider.notifier)
          .signIn(
            email: _email.text,
            password: _password.text,
            code: _code.text,
          );
    } catch (error) {
      if (mounted && '$error'.contains('code')) {
        setState(() => _needsCode = true);
      }
      rethrow;
    }
    if (mounted) context.go(widget.from ?? '/');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text(S.signIn)),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(Tokens.spaceMd),
        children: [
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: S.email),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            validator: _required,
          ),
          const SizedBox(height: Tokens.spaceMd),
          PasswordField(
            controller: _password,
            autofillHints: const [AutofillHints.password],
            validator: _required,
          ),
          if (_needsCode) ...[
            const SizedBox(height: Tokens.spaceMd),
            TextFormField(
              controller: _code,
              decoration: const InputDecoration(labelText: S.twoFactorCode),
              keyboardType: TextInputType.number,
            ),
          ],
          const SizedBox(height: Tokens.spaceMd),
          ActionButton(label: S.signIn, onPressed: _submit, progress: true),
          const SizedBox(height: Tokens.spaceSm),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ForgotPasswordScreen(email: _email.text),
              ),
            ),
            child: const Text(S.forgotPassword),
          ),
          TextButton(
            onPressed: () => context.pushReplacement(
              Uri(
                path: '/register',
                queryParameters: {'from': widget.from},
              ).toString(),
            ),
            child: const Text(S.register),
          ),
        ],
      ),
    ),
  );
}

/// Asks for the address alone, and says what happened.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  final String email;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sent = false);
    await ref.read(authRepositoryProvider).forgotPassword(_email.text.trim());
    if (mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(Tokens.spaceMd),
        children: [
          Text(
            S.forgotPassword,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: Tokens.spaceSm),
          const Text(S.forgotText),
          const SizedBox(height: Tokens.spaceMd),
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: S.email),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            validator: _required,
          ),
          const SizedBox(height: Tokens.spaceMd),
          ActionButton(label: S.sendLink, onPressed: _send, progress: true),
          FormMessage(_sent ? S.resetSent : null, isError: false),
        ],
      ),
    ),
  );
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.from});

  final String? from;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _marketing = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await ref
        .read(authProvider.notifier)
        .register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          phone: _phone.text,
          marketingConsent: _marketing,
        );
    if (mounted) context.go(widget.from ?? '/');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text(S.register)),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Tokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Tokens.spaceMd,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: S.name),
              validator: _required,
            ),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: S.email),
              keyboardType: TextInputType.emailAddress,
              validator: _required,
            ),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: S.phone),
              keyboardType: TextInputType.phone,
            ),
            PasswordField(
              controller: _password,
              helperText: S.passwordHint,
              validator: (value) =>
                  (value?.length ?? 0) < 12 ? S.passwordHint : null,
            ),
            CheckboxListTile(
              value: _marketing,
              onChanged: (value) => setState(() => _marketing = value ?? false),
              title: const OneLine(S.marketing),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
            ActionButton(label: S.register, onPressed: _submit, progress: true),
          ],
        ),
      ),
    ),
  );
}

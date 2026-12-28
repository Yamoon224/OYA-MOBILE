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
  String? _message;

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

  Future<void> _forgot() async {
    if (_email.text.isEmpty) {
      setState(() => _message = '${S.email} : ${S.required.toLowerCase()}');
      return;
    }
    await ref.read(authRepositoryProvider).forgotPassword(_email.text);
    if (mounted) setState(() => _message = S.resetSent);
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
          TextFormField(
            controller: _password,
            decoration: const InputDecoration(labelText: S.password),
            obscureText: true,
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
          ActionButton(label: S.signIn, onPressed: _submit),
          ActionButton(
            label: S.forgotPassword,
            onPressed: _forgot,
            secondary: true,
          ),
          FormMessage(_message, isError: false),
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
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(
                labelText: S.password,
                helperText: S.passwordHint,
              ),
              obscureText: true,
              validator: (value) =>
                  (value?.length ?? 0) < 12 ? S.passwordHint : null,
            ),
            CheckboxListTile(
              value: _marketing,
              onChanged: (value) => setState(() => _marketing = value ?? false),
              title: const Text(S.marketing),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            ActionButton(label: S.register, onPressed: _submit),
          ],
        ),
      ),
    ),
  );
}

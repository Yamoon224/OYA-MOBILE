import 'package:flutter/material.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/booking.dart';

/// Contact details of someone who books without an account.
class GuestForm extends StatefulWidget {
  const GuestForm({super.key, required this.onSubmit});

  final Future<void> Function(GuestContact) onSubmit;

  @override
  State<GuestForm> createState() => _GuestFormState();
}

class _GuestFormState extends State<GuestForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? S.required : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await widget.onSubmit(
      GuestContact(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Tokens.spaceSm,
      children: [
        Text(S.guestTitle, style: Theme.of(context).textTheme.titleMedium),
        const Text(S.guestHint),
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: S.name),
          autofillHints: const [AutofillHints.name],
          textCapitalization: TextCapitalization.words,
          validator: _required,
        ),
        TextFormField(
          controller: _email,
          decoration: const InputDecoration(labelText: S.email),
          autofillHints: const [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
          validator: _required,
        ),
        TextFormField(
          controller: _phone,
          decoration: const InputDecoration(labelText: S.guestPhone),
          autofillHints: const [AutofillHints.telephoneNumber],
          keyboardType: TextInputType.phone,
          validator: _required,
        ),
        ActionButton(label: S.guestSubmit, onPressed: _submit, progress: true),
      ],
    ),
  );
}

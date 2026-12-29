import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../theme/theme.dart';

/// Loading, error and data states of an asynchronous value.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    required this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () => const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      ),
    ),
    error: (error, _) => ErrorView(message: '$error', onRetry: onRetry),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Tokens.spaceLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(message, textAlign: TextAlign.center),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: Tokens.spaceMd),
            OutlinedButton(onPressed: onRetry, child: const Text(S.retry)),
          ],
        ],
      ),
    ),
  );
}

class Empty extends StatelessWidget {
  const Empty(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(Tokens.spaceLg),
      child: Text(message),
    ),
  );
}

/// A form message announced to screen readers.
class FormMessage extends StatelessWidget {
  const FormMessage(this.message, {super.key, this.isError = true});

  final String? message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Tokens.spaceSm),
        child: Text(
          message!,
          style: TextStyle(
            color: isError ? Theme.of(context).colorScheme.error : null,
          ),
        ),
      ),
    );
  }
}

/// A button that runs one action at a time and shows its failure below itself.
class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.progress = false,
  });

  /// A spinner while it runs. Not for an action that first asks to confirm.
  final bool progress;

  final String label;
  final Future<void> Function() onPressed;
  final bool secondary;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _busy = false;
  String? _error;

  Future<void> _run() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onPressed();
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = _busy ? null : _run;
    // Without this a slow network looks like a button that does nothing.
    final child = _busy && widget.progress
        ? Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Tokens.spaceSm,
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              Flexible(child: Text(widget.label)),
            ],
          )
        : Text(widget.label);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        widget.secondary
            ? OutlinedButton(onPressed: onPressed, child: child)
            : FilledButton(onPressed: onPressed, child: child),
        FormMessage(_error),
      ],
    );
  }
}

/// A password field with an eye to show or hide what is typed.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.helperText,
    this.validator,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: !_shown,
    autofillHints: widget.autofillHints,
    validator: widget.validator,
    decoration: InputDecoration(
      labelText: S.password,
      helperText: widget.helperText,
      suffixIcon: IconButton(
        tooltip: _shown ? S.hidePassword : S.showPassword,
        icon: Icon(_shown ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => _shown = !_shown),
      ),
    ),
  );
}

/// The label of a checkbox or a switch: it shrinks rather than break in two.
class OneLine extends StatelessWidget {
  const OneLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}

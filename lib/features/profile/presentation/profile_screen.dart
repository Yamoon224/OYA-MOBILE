import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme_mode.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/profile_repository.dart';

final preferencesProvider = FutureProvider.autoDispose<Preferences>(
  (ref) => ref.watch(profileRepositoryProvider).preferences(),
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text(S.profile)),
      body: user == null
          ? Column(
              children: [
                const _DarkThemeSwitch(),
                Expanded(
                  child: Center(
                    child: FilledButton(
                      onPressed: () => context.push('/login?from=%2Fprofile'),
                      child: const Text(S.signIn),
                    ),
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              key: ValueKey(user.id),
              padding: const EdgeInsets.all(Tokens.spaceMd),
              child: _Account(user),
            ),
    );
  }
}

class _Account extends ConsumerStatefulWidget {
  const _Account(this.user);

  final User user;

  @override
  ConsumerState<_Account> createState() => _AccountState();
}

class _AccountState extends ConsumerState<_Account> {
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone ?? '');
  late bool _marketing = widget.user.marketingConsent;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = await ref
        .read(profileRepositoryProvider)
        .update(
          name: _name.text,
          phone: _phone.text,
          marketingConsent: _marketing,
        );
    ref.read(authProvider.notifier).replace(user);
    if (mounted) setState(() => _message = S.saved);
  }

  Future<void> _export() async {
    final data = await ref.read(profileRepositoryProvider).export();
    await SharePlus.instance.share(ShareParams(text: data));
  }

  Future<void> _delete() async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteDialog(),
    );
    if (password == null || password.isEmpty) return;
    await ref.read(profileRepositoryProvider).delete(password);
    final auth = ref.read(authProvider.notifier);
    await ref.read(authRepositoryProvider).signOut();
    await auth.closed();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Tokens.spaceSm,
    children: [
      Text(widget.user.email),
      TextField(
        controller: _name,
        decoration: const InputDecoration(labelText: S.name),
      ),
      TextField(
        controller: _phone,
        decoration: const InputDecoration(labelText: S.phone),
      ),
      SwitchListTile(
        value: _marketing,
        onChanged: (value) => setState(() => _marketing = value),
        title: const OneLine(S.marketing),
      ),
      ActionButton(label: S.save, onPressed: _save),
      FormMessage(_message, isError: false),
      const Divider(),
      Text(S.notifications, style: Theme.of(context).textTheme.titleMedium),
      const _Notifications(),
      const Divider(),
      const _DarkThemeSwitch(),
      ActionButton(label: S.exportData, onPressed: _export, secondary: true),
      ActionButton(
        label: S.signOut,
        onPressed: () => ref.read(authProvider.notifier).signOut(),
        secondary: true,
      ),
      ActionButton(label: S.deleteAccount, onPressed: _delete, secondary: true),
    ],
  );
}

class _DarkThemeSwitch extends ConsumerWidget {
  const _DarkThemeSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    value: ref.watch(themeModeProvider) == ThemeMode.dark,
    onChanged: (dark) => ref.read(themeModeProvider.notifier).setDark(dark),
    title: const OneLine(S.darkTheme),
  );
}

class _Notifications extends ConsumerWidget {
  const _Notifications();

  Future<void> _set(
    WidgetRef ref,
    BuildContext context,
    Preferences value,
  ) async {
    try {
      await ref.read(profileRepositoryProvider).savePreferences(value);
      ref.invalidate(preferencesProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(preferencesProvider),
    onRetry: () => ref.invalidate(preferencesProvider),
    builder: (p) => Column(
      children: [
        SwitchListTile(
          value: p.push,
          onChanged: (v) =>
              _set(ref, context, (push: v, reminders: p.reminders)),
          title: const OneLine(S.push),
        ),
        SwitchListTile(
          value: p.reminders,
          onChanged: (v) => _set(ref, context, (push: p.push, reminders: v)),
          title: const OneLine(S.reminders),
        ),
      ],
    ),
  );
}

class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog();

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(S.deleteAccount),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(S.deleteWarning),
        PasswordField(controller: _password),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(S.keep),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _password.text),
        child: const Text(S.deleteAccount),
      ),
    ],
  );
}

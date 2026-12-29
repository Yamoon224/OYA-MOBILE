import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../catalog/presentation/resource_card.dart';
import 'favorites.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: const AppHeader(),
      body: user == null
          ? Center(
              child: FilledButton(
                onPressed: () => context.push('/login?from=%2Ffavorites'),
                child: const Text(S.signIn),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(favoritesProvider.future),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(Tokens.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SectionTitle(S.myFavorites),
                    AsyncView(
                      value: ref.watch(favoritesProvider),
                      onRetry: () => ref.invalidate(favoritesProvider),
                      builder: (list) => Column(
                        children: [
                          if (list.isEmpty) const Empty(S.noFavorite),
                          for (final r in list) ResourceCard(r),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

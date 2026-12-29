import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../catalog/domain/resource.dart';
import '../data/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(ref.watch(apiClientProvider)),
);

/// The saved resources of the signed-in person, empty for a visitor.
class FavoritesController extends AsyncNotifier<List<Resource>> {
  @override
  Future<List<Resource>> build() async {
    final user = await ref.watch(authProvider.future);
    if (user == null) return const [];
    return ref.watch(favoritesRepositoryProvider).list();
  }

  /// The heart fills at once; the list is put back if the server refuses.
  Future<void> toggle(Resource resource) async {
    final before = state.valueOrNull ?? const <Resource>[];
    final saved = before.any((r) => r.id == resource.id);
    state = AsyncData(
      saved
          ? [...before.where((r) => r.id != resource.id)]
          : [resource, ...before],
    );
    final repository = ref.read(favoritesRepositoryProvider);
    try {
      await (saved
          ? repository.remove(resource.id)
          : repository.add(resource.id));
    } catch (_) {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesController, List<Resource>>(
      FavoritesController.new,
    );

/// A heart over a photo, or a labelled button. Visitors are asked to sign in.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.resource,
    this.overlay = false,
  });

  final Resource resource;
  final bool overlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved =
        ref
            .watch(favoritesProvider)
            .valueOrNull
            ?.any((r) => r.id == resource.id) ??
        false;
    final accent = Theme.of(context).colorScheme.primary;

    Future<void> press() async {
      if (ref.read(authProvider).valueOrNull == null) {
        context.push(
          '/login?from=${Uri.encodeComponent('/resources/${resource.id}')}',
        );
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(favoritesProvider.notifier).toggle(resource);
      } catch (error) {
        messenger.showSnackBar(SnackBar(content: Text('$error')));
      }
    }

    final icon = Icon(
      saved ? Icons.favorite : Icons.favorite_border,
      color: saved ? accent : (overlay ? Colors.white : null),
      size: overlay ? 30 : 22,
      shadows: overlay
          ? const [Shadow(blurRadius: 6, color: Colors.black87)]
          : null,
    );

    return overlay
        ? IconButton(
            tooltip: '${S.addFavorite} ${resource.name}',
            isSelected: saved,
            onPressed: press,
            icon: icon,
          )
        : TextButton.icon(
            onPressed: press,
            icon: icon,
            label: Text(saved ? S.inFavorites : S.addFavorite),
          );
  }
}

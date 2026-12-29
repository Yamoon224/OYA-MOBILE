import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/catalog_repository.dart';
import '../domain/resource.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(apiClientProvider)),
);

final resourcesProvider = FutureProvider<List<Resource>>(
  (ref) => ref.watch(catalogRepositoryProvider).resources(),
);

final resourceProvider = FutureProvider.family<Resource, String>(
  (ref, id) => ref.watch(catalogRepositoryProvider).resource(id),
);

final freeOnProvider = FutureProvider.autoDispose
    .family<Set<String>, ({DateTime day, int partySize})>(
      (ref, query) => ref
          .watch(catalogRepositoryProvider)
          .freeOn(query.day, query.partySize),
    );

final weekProvider = FutureProvider.autoDispose
    .family<List<Slot>, ({String resourceId, DateTime from})>(
      (ref, query) => ref
          .watch(catalogRepositoryProvider)
          .availability(
            query.resourceId,
            query.from,
            query.from.add(const Duration(days: 6)),
          ),
    );

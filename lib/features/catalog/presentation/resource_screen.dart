import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../booking/presentation/booking_controllers.dart';
import 'catalog_controllers.dart';
import 'slot_picker.dart';

class ResourceScreen extends ConsumerWidget {
  const ResourceScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(),
    body: AsyncView(
      value: ref.watch(resourceProvider(id)),
      onRetry: () => ref.invalidate(resourceProvider(id)),
      builder: (resource) => ListView(
        padding: const EdgeInsets.all(Tokens.spaceMd),
        children: [
          if (resource.photoUrls.isNotEmpty)
            SizedBox(
              height: 200,
              child: PageView(
                children: [
                  for (final (index, url) in resource.photoUrls.indexed)
                    Image.network(
                      url,
                      fit: BoxFit.cover,
                      semanticLabel:
                          '${resource.name}, ${S.photo} ${index + 1} / ${resource.photoUrls.length}',
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          Text(resource.name, style: Theme.of(context).textTheme.headlineSmall),
          Text(
            '${resource.establishmentName} · ${resource.capacity} ${S.people}',
          ),
          Text(formatPrice(resource.priceAmount, resource.currency)),
          if (resource.description != null) Text(resource.description!),
          Text(
            '${S.freeCancellation} ${resource.cancellationHours} ${S.hoursBefore}.',
          ),
          if (!resource.autoConfirm) const Text(S.manualConfirmation),
          const SizedBox(height: Tokens.spaceMd),
          SlotPicker(
            resource: resource,
            onChosen: (when) {
              ref.read(draftProvider.notifier).start(resource, when);
              context.push('/confirm');
            },
          ),
        ],
      ),
    ),
  );
}

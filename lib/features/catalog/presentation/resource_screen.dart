import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config.dart';
import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/widgets.dart';
import '../../booking/presentation/booking_controllers.dart';
import '../../favorites/presentation/favorites.dart';
import '../../reviews/reviews.dart';
import '../domain/resource.dart';
import 'catalog_controllers.dart';
import 'resource_card.dart';
import 'slot_picker.dart';
import 'viewer_screen.dart';

class ResourceScreen extends ConsumerStatefulWidget {
  const ResourceScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<ResourceScreen> createState() => _ResourceScreenState();
}

class _ResourceScreenState extends ConsumerState<ResourceScreen> {
  final _booking = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final value = ref.watch(resourceProvider(id));
    final loaded = value.valueOrNull;

    return Scaffold(
      appBar: AppBar(),
      body: AsyncView(
        value: value,
        onRetry: () => ref.invalidate(resourceProvider(id)),
        builder: (resource) => SingleChildScrollView(
          padding: const EdgeInsets.all(Tokens.spaceMd),
          child: _Details(
            resource,
            booking: Card(
              key: _booking,
              child: Padding(
                padding: const EdgeInsets.all(Tokens.spaceMd),
                child: SlotPicker(
                  resource: resource,
                  onChosen: (when) {
                    ref.read(draftProvider.notifier).start(resource, when);
                    context.push('/confirm');
                  },
                ),
              ),
            ),
          ),
        ),
      ),
      // Keeps booking one tap away, however far down the page is.
      bottomNavigationBar: loaded == null
          ? null
          : BottomAppBar(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatPrice(loaded.priceAmount, loaded.currency)} ${loaded.isPeriod ? S.perDay : S.perSlot}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Scrollable.ensureVisible(
                      _booking.currentContext!,
                      duration: const Duration(milliseconds: 300),
                    ),
                    child: const Text(S.book),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.resource, {required this.booking});

  final Resource resource;
  final Widget booking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = Tokens.tones(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget fact(IconData icon, Color color, String title, String text) => Card(
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(Tokens.radiusLg),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(text),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: Tokens.spaceSm,
          children: [
            Pill(typeLabel(resource.type), tones.secondary),
            Pill(
              resource.autoConfirm ? S.instant : S.onRequest,
              resource.autoConfirm ? tones.success : tones.highlight,
            ),
          ],
        ),
        const SizedBox(height: Tokens.spaceSm),
        Text(
          resource.name,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Wrap(
          children: [
            TextButton.icon(
              onPressed: () => SharePlus.instance.share(
                ShareParams(
                  text: '${resource.name}\n$webUrl/ressources/${resource.id}',
                ),
              ),
              icon: const Icon(Icons.ios_share),
              label: const Text(S.share),
            ),
            FavoriteButton(resource: resource),
          ],
        ),
        Text(
          [
            resource.establishmentName,
            if (resource.address case final String address
                when address.isNotEmpty)
              address,
          ].join(', '),
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: Tokens.spaceSm),
        if (resource.photoUrls.isNotEmpty) _Gallery(resource),
        for (final view in resource.views)
          Padding(
            padding: const EdgeInsets.only(top: Tokens.spaceSm),
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ViewerScreen(view: view, name: resource.name),
                ),
              ),
              icon: Icon(view.isModel ? Icons.view_in_ar : Icons.threesixty),
              label: Text(viewTitle(view), textAlign: TextAlign.center),
            ),
          ),
        if (resource.description != null) ...[
          const SectionTitle(S.about),
          Text(resource.description!),
        ],
        const SectionTitle(S.goodToKnow),
        fact(
          Icons.group_outlined,
          tones.info,
          S.capacity,
          '${resource.capacity} ${S.people}',
        ),
        fact(
          Icons.schedule,
          tones.secondary,
          S.duration,
          resource.isPeriod || resource.durationMinutes == 0
              ? S.byDay
              : '${resource.durationMinutes} ${S.minutes}',
        ),
        fact(
          Icons.sync,
          tones.success,
          S.freeCancel,
          '${S.freeCancellation} ${resource.cancellationHours} ${S.hoursBefore}.',
        ),
        fact(
          Icons.check_circle_outline,
          tones.highlight,
          S.confirmation,
          resource.autoConfirm ? S.instant : S.manualConfirmation,
        ),
        fact(
          Icons.payments_outlined,
          theme.colorScheme.primary,
          S.payment,
          S.noOnlinePayment,
        ),
        booking,
        ReviewsSection(resource.id),
      ],
    );
  }
}

/// Swipe through the photos; a tap opens them full screen, where one can zoom.
class _Gallery extends StatefulWidget {
  const _Gallery(this.resource);

  final Resource resource;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final urls = widget.resource.photoUrls;
    String label(int i) =>
        '${widget.resource.name}, ${S.photo} ${i + 1} / ${urls.length}';

    return ClipRRect(
      borderRadius: BorderRadius.circular(Tokens.radiusLg),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: urls.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (context) => Dialog.fullscreen(
                    backgroundColor: Colors.black,
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: PageController(initialPage: i),
                          itemCount: urls.length,
                          itemBuilder: (_, j) => InteractiveViewer(
                            child: Image.network(
                              urls[j],
                              semanticLabel: label(j),
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                        SafeArea(
                          child: IconButton.filledTonal(
                            tooltip: S.close,
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                child: Photo(
                  urls[i],
                  name: widget.resource.name,
                  label: label(i),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Pill('${_index + 1} / ${urls.length}', Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

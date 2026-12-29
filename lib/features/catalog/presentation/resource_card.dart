import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/brand.dart';
import '../../favorites/presentation/favorites.dart';
import '../domain/resource.dart';

String typeLabel(String type) => S.types[type] ?? type;

/// First photo of the resource, or its initial while it has none.
class Photo extends StatelessWidget {
  const Photo(this.url, {super.key, required this.name, this.label});

  final String? url;
  final String name;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Center(
        child: Text(
          name.isEmpty ? '' : name[0],
          style: Theme.of(context).textTheme.displayMedium,
        ),
      ),
    );
    if (url == null) return ExcludeSemantics(child: placeholder);
    return Image.network(
      url!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: label,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class ResourceCard extends StatelessWidget {
  const ResourceCard(this.resource, {super.key});

  final Resource resource;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget feature(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: Tokens.spaceSm),
          Expanded(
            child: Text(text, style: TextStyle(color: muted)),
          ),
        ],
      ),
    );

    return Card(
      child: Stack(
        children: [
          InkWell(
            onTap: () => context.push('/resources/${resource.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 3 / 2,
                  child: Photo(
                    resource.photoUrls.firstOrNull,
                    name: resource.name,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Tokens.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Pill(
                        typeLabel(resource.type),
                        Tokens.tones(context).secondary,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        resource.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      feature(Icons.place_outlined, resource.establishmentName),
                      feature(
                        Icons.group_outlined,
                        '${S.capacity} : ${resource.capacity} ${S.people}',
                      ),
                      const Divider(height: Tokens.spaceLg),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: formatPrice(
                                resource.priceAmount,
                                resource.currency,
                              ),
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' ${resource.isPeriod ? S.perDay : S.perSlot}',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: FavoriteButton(resource: resource, overlay: true),
          ),
        ],
      ),
    );
  }
}

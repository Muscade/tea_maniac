import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/tea_bag.dart';
import 'rating_stars.dart';

class TeaBagCard extends StatelessWidget {
  const TeaBagCard({
    super.key,
    required this.teaBag,
    required this.onTap,
  });

  final TeaBag teaBag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildImage(theme),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teaBag.brand,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    teaBag.name,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  RatingStars(value: teaBag.ratings.packaging, size: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(ThemeData theme) {
    if (teaBag.imageUrl == null) {
      return ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.local_cafe_outlined,
            size: 48,
            color: theme.colorScheme.outlineVariant,
          ),
        ),
      );
    }
    return CachedNetworkImage(
      imageUrl: teaBag.imageUrl!,
      fit: BoxFit.cover,
      width: double.infinity,
      placeholder: (_, _) => ColoredBox(
        color: theme.colorScheme.surfaceContainerHighest,
      ),
      errorWidget: (_, _, _) => Icon(
        Icons.broken_image_outlined,
        color: theme.colorScheme.outlineVariant,
      ),
    );
  }
}

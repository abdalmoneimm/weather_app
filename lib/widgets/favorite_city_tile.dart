import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/city.dart';

/// One saved city on the favourites screen. Tap to open it, trash icon to
/// remove it.
class FavoriteCityTile extends StatelessWidget {
  const FavoriteCityTile({
    super.key,
    required this.city,
    required this.onOpen,
    required this.onRemove,
  });

  final City city;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String subtitle = city.country.isEmpty
        ? '${city.latitude.toStringAsFixed(2)}, ${city.longitude.toStringAsFixed(2)}'
        : city.country;

    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
          child: Row(
            children: <Widget>[
              const Icon(
                Icons.location_city_rounded,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      city.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/location_record.dart';
import '../providers/tracker_provider.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/location_detail_sheet.dart';
import '../widgets/place_name.dart';
import '../widgets/premium_card.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final cols = context.isWide ? 3 : (context.isTablet ? 2 : 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Locations'),
        actions: [
          Consumer<TrackerProvider>(
            builder: (_, provider, __) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: provider.totalLocations == 0
                      ? AppTheme.border
                      : AppTheme.errorLight,
                  foregroundColor: AppTheme.error,
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Clear all',
                onPressed: provider.totalLocations == 0
                    ? null
                    : () => _confirmClear(context, provider),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<TrackerProvider>(
        builder: (context, provider, _) {
          final all = provider.locations;
          final locations = _search.isEmpty
              ? all
              : all.where((l) {
                  final q = _search.toLowerCase();
                  return l.latitude.toString().contains(q) ||
                      l.longitude.toString().contains(q);
                }).toList();

          return Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: context.isWide ? 940 : 600),
                  child: Column(
                    children: [
                      if (provider.totalLocations > 0)
                        _CountHeader(count: provider.totalLocations),
                      _SearchBar(
                        onChanged: (v) => setState(() => _search = v),
                      ),
                    ],
                  ),
                ),
              ),
              if (locations.isEmpty)
                Expanded(child: _EmptyState(isFiltered: _search.isNotEmpty))
              else
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                          maxWidth: context.isWide ? 940 : 600),
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                        itemCount: locations.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisExtent: 132,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                        itemBuilder: (_, i) => _LocationCard(
                          record: locations[i],
                          index: all.indexOf(locations[i]),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmClear(
      BuildContext context, TrackerProvider provider) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Clear all locations?',
      message:
          'This permanently deletes all ${provider.totalLocations} saved location points. This cannot be undone.',
      confirmLabel: 'Delete all',
      destructive: true,
    );
    if (confirmed && context.mounted) {
      await provider.clearAllLocations();
      if (context.mounted) {
        showAppSnackBar(context, 'All locations cleared',
            icon: Icons.delete_outline_rounded, iconColor: AppTheme.error);
      }
    }
  }
}

class _CountHeader extends StatelessWidget {
  final int count;
  const _CountHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
      child: Row(
        children: [
          const Icon(Icons.place_rounded, size: 18, color: AppTheme.primary),
          const SizedBox(width: 7),
          Text(
            '$count ${count == 1 ? "location" : "locations"} saved',
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Newest first',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary)),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: AppTheme.softShadow,
        ),
        child: TextField(
          onChanged: onChanged,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search latitude or longitude…',
            hintStyle: const TextStyle(
                fontSize: 13.5, color: AppTheme.textSecondary),
            prefixIcon: const Icon(Icons.search_rounded,
                size: 20, color: AppTheme.textSecondary),
            filled: true,
            fillColor: AppTheme.cardBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final LocationRecord record;
  final int index;
  const _LocationCard({required this.record, required this.index});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d, yyyy · h:mm:ss a');

    return PremiumCard(
      padding: const EdgeInsets.all(14),
      onTap: () => showLocationDetail(context, record, index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.location_on_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlaceName(
                      latitude: record.latitude,
                      longitude: record.longitude,
                      fallback:
                          '${record.latitude.toStringAsFixed(5)}, ${record.longitude.toStringAsFixed(5)}',
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Point #${index + 1}  ·  ${record.latitude.toStringAsFixed(5)}, ${record.longitude.toStringAsFixed(5)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.5, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              _AccuracyChip(accuracy: record.accuracy),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppTheme.border),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.schedule_rounded,
                  size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  fmt.format(record.timestamp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12.5, color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccuracyChip extends StatelessWidget {
  final double accuracy;
  const _AccuracyChip({required this.accuracy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.successLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.gps_fixed_rounded,
              size: 12, color: AppTheme.success),
          const SizedBox(width: 4),
          Text(
            '±${accuracy.toStringAsFixed(0)}m',
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.success),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isFiltered;
  const _EmptyState({required this.isFiltered});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFiltered
                    ? Icons.search_off_rounded
                    : Icons.location_off_rounded,
                size: 44,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isFiltered ? 'Nothing matches your search' : 'No locations yet',
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              isFiltered
                  ? 'Try a different latitude or longitude.'
                  : 'Go back and tap START to begin saving your location.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13.5, height: 1.4, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

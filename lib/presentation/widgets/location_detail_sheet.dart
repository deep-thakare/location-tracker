import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/location_record.dart';
import '../../data/services/geocoding_service.dart';
import 'app_dialogs.dart';

// Opens a sheet showing all details of one saved location.
void showLocationDetail(
  BuildContext context,
  LocationRecord record,
  int index,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppTheme.cardBg,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _DetailSheet(record: record, index: index),
  );
}

class _DetailSheet extends StatelessWidget {
  final LocationRecord record;
  final int index;
  const _DetailSheet({required this.record, required this.index});

  Future<void> _openMaps(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${record.latitude},${record.longitude}',
    );
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      showAppSnackBar(context, 'Could not open Maps',
          icon: Icons.error_outline_rounded, iconColor: AppTheme.error);
    }
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(
      text: '${record.latitude}, ${record.longitude}',
    ));
    showAppSnackBar(context, 'Coordinates copied');
  }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('EEEE, MMM d, yyyy').format(record.timestamp);
    final time = DateFormat('h:mm:ss a').format(record.timestamp);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.location_on_rounded,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Point #${index + 1}',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 3),
                      _PlaceTitle(
                        latitude: record.latitude,
                        longitude: record.longitude,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _DetailRow(
              icon: Icons.my_location_rounded,
              label: 'Latitude',
              value: record.latitude.toStringAsFixed(6),
            ),
            _DetailRow(
              icon: Icons.explore_rounded,
              label: 'Longitude',
              value: record.longitude.toStringAsFixed(6),
            ),
            _DetailRow(
              icon: Icons.gps_fixed_rounded,
              label: 'Accuracy',
              value: '± ${record.accuracy.toStringAsFixed(1)} m',
            ),
            _DetailRow(
              icon: Icons.calendar_today_rounded,
              label: 'Date',
              value: date,
            ),
            _DetailRow(
              icon: Icons.schedule_rounded,
              label: 'Time',
              value: time,
              isLast: true,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () => _copy(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _openMaps(context),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      icon: const Icon(Icons.map_rounded, size: 18),
                      label: const Text('Open in Maps'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Shows the place name in the sheet header, or coordinates while it loads.
class _PlaceTitle extends StatefulWidget {
  final double latitude;
  final double longitude;
  const _PlaceTitle({required this.latitude, required this.longitude});

  @override
  State<_PlaceTitle> createState() => _PlaceTitleState();
}

class _PlaceTitleState extends State<_PlaceTitle> {
  String? _name;

  @override
  void initState() {
    super.initState();
    GeocodingService.place(widget.latitude, widget.longitude).then((v) {
      if (mounted) setState(() => _name = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = _name ??
        '${widget.latitude.toStringAsFixed(5)}, ${widget.longitude.toStringAsFixed(5)}';
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
        letterSpacing: -0.3,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  fontSize: 13.5, color: AppTheme.textSecondary)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

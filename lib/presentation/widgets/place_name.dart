import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/geocoding_service.dart';

// Shows the place name for a coordinate. Until it loads (or if it fails),
// it shows the fallback text instead.
class PlaceName extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String fallback;
  final TextStyle? style;
  final int maxLines;

  const PlaceName({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.fallback,
    this.style,
    this.maxLines = 1,
  });

  @override
  State<PlaceName> createState() => _PlaceNameState();
}

class _PlaceNameState extends State<PlaceName> {
  String? _name;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  Future<void> _resolve() async {
    final name =
        await GeocodingService.place(widget.latitude, widget.longitude);
    if (!mounted) return;
    setState(() {
      _name = name;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = _name ?? widget.fallback;
    final style = widget.style ??
        const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            text,
            style: style,
            maxLines: widget.maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (_loading) ...[
          const SizedBox(width: 6),
          const SizedBox(
            width: 10,
            height: 10,
            child: CircularProgressIndicator(
              strokeWidth: 1.6,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

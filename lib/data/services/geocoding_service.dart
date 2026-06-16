import 'package:geocoding/geocoding.dart';

// Turns coordinates into a place name using the phone's built-in geocoder.
// Results are cached so we don't look up the same spot twice.
class GeocodingService {
  static final Map<String, String> _cache = {};

  static String _key(double lat, double lng) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  // Returns something like "Andheri East, Mumbai", or null if it can't.
  static Future<String?> place(double lat, double lng) async {
    final key = _key(lat, lng);
    final cached = _cache[key];
    if (cached != null) return cached;

    try {
      final marks = await placemarkFromCoordinates(lat, lng);
      if (marks.isEmpty) return null;
      final label = labelFromPlacemark(marks.first);
      if (label != null) _cache[key] = label;
      return label;
    } catch (_) {
      return null;
    }
  }

  // Picks "area, city" from the placemark and skips empty/duplicate parts.
  static String? labelFromPlacemark(Placemark p) {
    final area = _firstNonEmpty([p.subLocality, p.thoroughfare, p.name]);
    final city = _firstNonEmpty([p.locality, p.subAdministrativeArea]);
    final region = _firstNonEmpty([p.administrativeArea, p.country]);

    final parts = <String>[];
    for (final part in [area, city, region]) {
      if (part != null && part.isNotEmpty && !parts.contains(part)) {
        parts.add(part);
      }
      if (parts.length == 2) break;
    }
    return parts.isEmpty ? null : parts.join(', ');
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final v in values) {
      if (v != null && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}

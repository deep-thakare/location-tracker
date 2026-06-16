import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:location_tracker/data/services/geocoding_service.dart';

void main() {
  group('GeocodingService.labelFromPlacemark', () {
    test('combines area and city', () {
      const p = Placemark(
        subLocality: 'Andheri East',
        locality: 'Mumbai',
        administrativeArea: 'Maharashtra',
      );
      expect(GeocodingService.labelFromPlacemark(p), 'Andheri East, Mumbai');
    });

    test('uses thoroughfare when sub-locality is empty', () {
      const p = Placemark(
        subLocality: '',
        thoroughfare: 'MG Road',
        locality: 'Pune',
      );
      expect(GeocodingService.labelFromPlacemark(p), 'MG Road, Pune');
    });

    test('falls back to region when there is no city', () {
      const p = Placemark(administrativeArea: 'Maharashtra');
      expect(GeocodingService.labelFromPlacemark(p), 'Maharashtra');
    });

    test('does not repeat the same value twice', () {
      const p = Placemark(subLocality: 'Mumbai', locality: 'Mumbai');
      expect(GeocodingService.labelFromPlacemark(p), 'Mumbai');
    });

    test('returns null when nothing is available', () {
      const p = Placemark();
      expect(GeocodingService.labelFromPlacemark(p), isNull);
    });
  });
}

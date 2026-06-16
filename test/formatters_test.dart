import 'package:flutter_test/flutter_test.dart';
import 'package:location_tracker/core/utils/formatters.dart';

void main() {
  group('formatDuration', () {
    test('zero is 00:00:00', () {
      expect(formatDuration(Duration.zero), '00:00:00');
    });

    test('seconds and minutes pad correctly', () {
      expect(formatDuration(const Duration(seconds: 9)), '00:00:09');
      expect(formatDuration(const Duration(minutes: 5, seconds: 3)),
          '00:05:03');
    });

    test('hours roll over past 60 minutes', () {
      expect(
        formatDuration(const Duration(hours: 1, minutes: 5, seconds: 9)),
        '01:05:09',
      );
      expect(
        formatDuration(const Duration(hours: 25, minutes: 0, seconds: 0)),
        '25:00:00',
      );
    });
  });

  group('batteryLabel', () {
    test('unknown level shows a dash', () {
      expect(batteryLabel(-1), '—');
    });

    test('known level shows a percentage', () {
      expect(batteryLabel(0), '0%');
      expect(batteryLabel(87), '87%');
      expect(batteryLabel(100), '100%');
    });
  });

  group('batterySeverity', () {
    test('classifies levels into buckets', () {
      expect(batterySeverity(-1), 'unknown');
      expect(batterySeverity(10), 'critical');
      expect(batterySeverity(15), 'critical');
      expect(batterySeverity(16), 'low');
      expect(batterySeverity(30), 'low');
      expect(batterySeverity(31), 'ok');
      expect(batterySeverity(100), 'ok');
    });
  });
}

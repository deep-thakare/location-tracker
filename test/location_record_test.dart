import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:location_tracker/data/models/location_record.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(LocationRecordAdapter());
    }
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('LocationRecord holds all four required fields', () {
    final ts = DateTime(2026, 6, 16, 10, 30, 0);
    final record = LocationRecord(
      latitude: 19.076,
      longitude: 72.8777,
      timestamp: ts,
      accuracy: 12.5,
    );

    expect(record.latitude, 19.076);
    expect(record.longitude, 72.8777);
    expect(record.timestamp, ts);
    expect(record.accuracy, 12.5);
  });

  test('record persists to Hive and reads back identically', () async {
    final ts = DateTime(2026, 6, 16, 10, 30, 0);
    var box = await Hive.openBox<LocationRecord>('locations');

    await box.add(LocationRecord(
      latitude: 19.076,
      longitude: 72.8777,
      timestamp: ts,
      accuracy: 12.5,
    ));

    // Close and reopen to prove it is actually written to disk.
    await box.close();
    box = await Hive.openBox<LocationRecord>('locations');

    expect(box.length, 1);
    final loaded = box.values.first;
    expect(loaded.latitude, 19.076);
    expect(loaded.longitude, 72.8777);
    expect(loaded.timestamp, ts);
    expect(loaded.accuracy, 12.5);
  });

  test('multiple records keep insertion order, newest-last in box', () async {
    final box = await Hive.openBox<LocationRecord>('locations');
    for (var i = 0; i < 3; i++) {
      await box.add(LocationRecord(
        latitude: i.toDouble(),
        longitude: i.toDouble(),
        timestamp: DateTime(2026, 1, 1).add(Duration(minutes: i)),
        accuracy: 5,
      ));
    }

    expect(box.length, 3);
    // Reversed view (what the UI shows) should be newest-first.
    final newestFirst = box.values.toList().reversed.toList();
    expect(newestFirst.first.latitude, 2.0);
    expect(newestFirst.last.latitude, 0.0);
  });
}

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'data/models/location_record.dart';
import 'data/services/background_service.dart';
import 'presentation/providers/tracker_provider.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(LocationRecordAdapter());
  }
  await Hive.openBox<LocationRecord>('locations');
  await Hive.openBox('meta'); // remembers the session start time

  await initBackgroundService();

  runApp(
    ChangeNotifierProvider(
      create: (_) => TrackerProvider(),
      child: const LocationTrackerApp(),
    ),
  );
}

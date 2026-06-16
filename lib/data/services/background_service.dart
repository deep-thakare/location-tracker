import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/location_record.dart';
import 'location_service.dart';

const _notificationChannelId = 'location_tracker_channel';
const _notificationId = 888;

Future<void> initBackgroundService() async {
  final service = FlutterBackgroundService();

  const androidChannel = AndroidNotificationChannel(
    _notificationChannelId,
    'Location Tracker',
    description: 'Background location tracking is active',
    importance: Importance.low,
  );

  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(androidChannel);

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onServiceStart,
      autoStart: false,
      isForegroundMode: true,
      notificationChannelId: _notificationChannelId,
      initialNotificationTitle: 'Location Tracker',
      initialNotificationContent: 'Tracking your location...',
      foregroundServiceNotificationId: _notificationId,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onServiceStart,
      onBackground: onIosBackground,
    ),
  );
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  // iOS wakes us only for short moments, so grab one fix each time.
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(LocationRecordAdapter());
  }
  if (!Hive.isBoxOpen('locations')) {
    await Hive.openBox<LocationRecord>('locations');
  }
  await _recordLocation(service);
  return true;
}

@pragma('vm:entry-point')
void onServiceStart(ServiceInstance service) async {

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(LocationRecordAdapter());
  }
  await Hive.openBox<LocationRecord>('locations');

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((_) {
      service.setAsForegroundService();
    });
    service.on('setAsBackground').listen((_) {
      service.setAsBackgroundService();
    });
  }

  bool running = true;
  service.on('stopService').listen((_) {
    running = false;
    service.stopSelf();
  });

  // Record location immediately on start
  await _recordLocation(service);

  Timer.periodic(const Duration(seconds: 60), (timer) async {
    if (!running) {
      timer.cancel();
      return;
    }
    await _recordLocation(service);
  });
}

Future<void> _recordLocation(ServiceInstance service) async {
  final position = await LocationService.getCurrentPosition();
  if (position == null) return;

  await LocationService.saveLocation(position);

  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: 'Location Tracker Active',
      content:
          '${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}',
    );
  }

  service.invoke('locationUpdate', {
    'latitude': position.latitude,
    'longitude': position.longitude,
    'accuracy': position.accuracy,
    'timestamp': DateTime.now().toIso8601String(),
  });
}

import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/location_record.dart';

// Tells the UI exactly why a permission request failed.
enum PermissionOutcome {
  granted,
  serviceDisabled,
  denied,
  deniedForever,
}

class LocationService {
  // Asks for the permissions we need. Foreground location is required;
  // notifications and background ("Allow all the time") are nice-to-have, so
  // we don't fail if the user skips them.
  static Future<PermissionOutcome> requestPermissions() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return PermissionOutcome.serviceDisabled;

    var status = await Permission.locationWhenInUse.status;
    if (!status.isGranted) {
      status = await Permission.locationWhenInUse.request();
    }
    if (status.isPermanentlyDenied) return PermissionOutcome.deniedForever;
    if (!status.isGranted) return PermissionOutcome.denied;

    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
    if (await Permission.locationAlways.isDenied) {
      await Permission.locationAlways.request();
    }

    return PermissionOutcome.granted;
  }

  // Opens the phone's app settings so the user can grant permission manually.
  static Future<void> openSettings() => openAppSettings();

  static Future<Position?> getCurrentPosition() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 30),
        ),
      );
    } catch (_) {
      // If a fresh fix times out, use the last known one.
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  static Future<void> saveLocation(Position position) async {
    final box = Hive.box<LocationRecord>('locations');
    await box.add(LocationRecord(
      latitude: position.latitude,
      longitude: position.longitude,
      timestamp: DateTime.now(),
      accuracy: position.accuracy,
    ));
  }

  // Newest first, from the box that's already open.
  static List<LocationRecord> getStoredLocations() {
    final box = Hive.box<LocationRecord>('locations');
    return box.values.toList().reversed.toList();
  }

  // The background service saves in a different isolate, so the UI's box can
  // be out of date. Reopening it pulls the latest data from disk.
  static Future<List<LocationRecord>> reloadFromDisk() async {
    if (Hive.isBoxOpen('locations')) {
      await Hive.box<LocationRecord>('locations').close();
    }
    final box = await Hive.openBox<LocationRecord>('locations');
    return box.values.toList().reversed.toList();
  }

  static Future<void> clearLocations() async {
    final box = Hive.box<LocationRecord>('locations');
    await box.clear();
  }
}

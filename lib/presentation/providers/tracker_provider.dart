import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:hive/hive.dart';
import '../../data/models/location_record.dart';
import '../../data/services/battery_service.dart';
import '../../data/services/location_service.dart';

class TrackerProvider extends ChangeNotifier {
  bool _isTracking = false;
  bool _isLoading = false;
  int _batteryLevel = -1;
  DateTime? _sessionStart;
  List<LocationRecord> _locations = [];
  Timer? _batteryTimer;
  StreamSubscription? _updateSub;
  String? _errorMessage;
  bool _permanentlyDenied = false;

  bool get isTracking => _isTracking;
  bool get isLoading => _isLoading;
  int get batteryLevel => _batteryLevel;
  DateTime? get sessionStart => _sessionStart;
  List<LocationRecord> get locations => _locations;
  String? get errorMessage => _errorMessage;
  bool get permissionPermanentlyDenied => _permanentlyDenied;

  int get totalLocations => _locations.length;

  LocationRecord? get lastLocation =>
      _locations.isNotEmpty ? _locations.first : null;

  Box get _meta => Hive.box('meta');

  TrackerProvider() {
    _init();
  }

  Future<void> _init() async {
    await _refreshBattery();
    _batteryTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refreshBattery(),
    );
    _loadLocations();
    await _restoreSession();
  }

  // If tracking is still running when the app reopens, reconnect to it and
  // bring back the session start time.
  Future<void> _restoreSession() async {
    bool running = false;
    try {
      running = await FlutterBackgroundService().isRunning();
    } catch (_) {
      running = false;
    }
    if (running) {
      _isTracking = true;
      final stored = _meta.get('sessionStart') as String?;
      _sessionStart = stored != null ? DateTime.tryParse(stored) : null;
      _attachUpdates();
    } else {
      _isTracking = false;
      await _meta.delete('sessionStart');
    }
    notifyListeners();
  }

  // Each new point comes from the service as an event. We add it to the top
  // of the list right away so the UI updates live.
  void _attachUpdates() {
    _updateSub?.cancel();
    _updateSub = FlutterBackgroundService().on('locationUpdate').listen((event) {
      if (event == null) return;
      try {
        final record = LocationRecord(
          latitude: (event['latitude'] as num).toDouble(),
          longitude: (event['longitude'] as num).toDouble(),
          timestamp:
              DateTime.tryParse(event['timestamp'] as String? ?? '') ??
                  DateTime.now(),
          accuracy: (event['accuracy'] as num).toDouble(),
        );
        _locations = [record, ..._locations];
        notifyListeners();
      } catch (_) {
        // Skip a bad payload; the next one will be fine.
      }
    });
  }

  Future<void> _refreshBattery() async {
    _batteryLevel = await BatteryService.getBatteryLevel();
    notifyListeners();
  }

  void _loadLocations() {
    _locations = LocationService.getStoredLocations();
    notifyListeners();
  }

  Future<void> startTracking() async {
    _errorMessage = null;
    _permanentlyDenied = false;
    _isLoading = true;
    notifyListeners();

    final outcome = await LocationService.requestPermissions();
    if (outcome != PermissionOutcome.granted) {
      _errorMessage = switch (outcome) {
        PermissionOutcome.serviceDisabled =>
          'Location (GPS) is turned off. Please enable it in your device settings.',
        PermissionOutcome.deniedForever =>
          'Location permission is permanently denied. Open settings to allow it.',
        _ => 'Location permission is required to start tracking.',
      };
      _permanentlyDenied = outcome == PermissionOutcome.deniedForever;
      _isLoading = false;
      notifyListeners();
      return;
    }

    final service = FlutterBackgroundService();
    await service.startService();
    _attachUpdates();

    _sessionStart = DateTime.now();
    await _meta.put('sessionStart', _sessionStart!.toIso8601String());

    _isTracking = true;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> stopTracking() async {
    _isLoading = true;
    notifyListeners();

    FlutterBackgroundService().invoke('stopService');
    await Future.delayed(const Duration(milliseconds: 600));

    await _updateSub?.cancel();
    _updateSub = null;
    await _meta.delete('sessionStart');

    // Pull the final saved list from disk.
    _locations = await LocationService.reloadFromDisk();

    _isTracking = false;
    _sessionStart = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> clearAllLocations() async {
    await LocationService.clearLocations();
    _loadLocations();
  }

  Future<void> openAppSettings() => LocationService.openSettings();

  // Pull-to-refresh: reload the list from disk.
  Future<void> refreshLocations() async {
    _locations = await LocationService.reloadFromDisk();
    notifyListeners();
  }

  @override
  void dispose() {
    _batteryTimer?.cancel();
    _updateSub?.cancel();
    super.dispose();
  }
}

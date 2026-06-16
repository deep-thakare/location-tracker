import 'package:flutter/services.dart';

class BatteryService {
  static const _channel = MethodChannel('com.deepthakare.location_tracker/battery');

  // Returns battery % (0-100), or -1 if we can't read it.
  static Future<int> getBatteryLevel() async {
    try {
      final level = await _channel.invokeMethod<int>('getBatteryLevel');
      return level ?? -1;
    } catch (_) {
      return -1;
    }
  }
}

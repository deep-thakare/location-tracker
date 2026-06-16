// Small helper functions, kept separate so they're easy to test.

// Turns a Duration into HH:MM:SS.
String formatDuration(Duration d) {
  final h = d.inHours.toString().padLeft(2, '0');
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}

// Shows the battery level as text. -1 means we don't know it.
String batteryLabel(int level) => level < 0 ? '—' : '$level%';

// Groups the battery level so we can pick a colour.
String batterySeverity(int level) {
  if (level < 0) return 'unknown';
  if (level <= 15) return 'critical';
  if (level <= 30) return 'low';
  return 'ok';
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/responsive.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../providers/tracker_provider.dart';
import '../widgets/place_name.dart';
import '../widgets/premium_card.dart';
import 'locations_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Location Tracker'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.primaryLight,
                foregroundColor: AppTheme.primary,
              ),
              icon: const Icon(Icons.history_rounded),
              tooltip: 'View saved locations',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LocationsScreen()),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<TrackerProvider>(
        builder: (context, provider, _) {
          final wide = context.isWide;
          return RefreshIndicator(
            color: AppTheme.primary,
            onRefresh: () async => provider.refreshLocations(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 940 : 560),
                    child: wide
                        ? _WideLayout(provider: provider)
                        : _NarrowLayout(provider: provider),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  final TrackerProvider provider;
  const _NarrowLayout({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HeroCard(provider: provider),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _BatteryTile(level: provider.batteryLevel)),
            const SizedBox(width: 14),
            Expanded(child: _PointsTile(count: provider.totalLocations)),
          ],
        ),
        const SizedBox(height: 16),
        if (provider.errorMessage != null) ...[
          _ErrorBanner(
            message: provider.errorMessage!,
            onOpenSettings: provider.permissionPermanentlyDenied
                ? provider.openAppSettings
                : null,
          ),
          const SizedBox(height: 16),
        ],
        _ActionButtons(provider: provider),
        if (provider.lastLocation != null) ...[
          const SizedBox(height: 16),
          _LastRecordedCard(provider: provider),
        ],
        const SizedBox(height: 16),
        const _HowItWorksCard(),
      ],
    );
  }
}

class _WideLayout extends StatelessWidget {
  final TrackerProvider provider;
  const _WideLayout({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left column — status + controls
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeroCard(provider: provider),
              const SizedBox(height: 16),
              if (provider.errorMessage != null) ...[
                _ErrorBanner(
                  message: provider.errorMessage!,
                  onOpenSettings: provider.permissionPermanentlyDenied
                      ? provider.openAppSettings
                      : null,
                ),
                const SizedBox(height: 16),
              ],
              _ActionButtons(provider: provider),
            ],
          ),
        ),
        const SizedBox(width: 20),
        // Right column — stats + details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: _BatteryTile(level: provider.batteryLevel)),
                  const SizedBox(width: 14),
                  Expanded(child: _PointsTile(count: provider.totalLocations)),
                ],
              ),
              if (provider.lastLocation != null) ...[
                const SizedBox(height: 16),
                _LastRecordedCard(provider: provider),
              ],
              const SizedBox(height: 16),
              const _HowItWorksCard(),
            ],
          ),
        ),
      ],
    );
  }
}

// Big status card at the top.
class _HeroCard extends StatelessWidget {
  final TrackerProvider provider;
  const _HeroCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final on = provider.isTracking;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        gradient: on ? AppTheme.successGradient : null,
        color: on ? null : AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: on ? null : Border.all(color: AppTheme.border),
        boxShadow:
            on ? AppTheme.coloredShadow(AppTheme.success) : AppTheme.softShadow,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 110,
            width: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (on) const _PulseRings(),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on
                        ? Colors.white.withValues(alpha: 0.18)
                        : AppTheme.primaryLight,
                  ),
                  child: Icon(
                    on
                        ? Icons.my_location_rounded
                        : Icons.location_searching_rounded,
                    size: 38,
                    color: on ? Colors.white : AppTheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            on ? 'Tracking is Active' : 'Tracking is Off',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: on ? Colors.white : AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            on
                ? 'Saving your location every 60 seconds — even when the app is closed.'
                : 'Tap START below to begin recording your location.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: on
                  ? Colors.white.withValues(alpha: 0.92)
                  : AppTheme.textSecondary,
            ),
          ),
          if (on && provider.sessionStart != null) ...[
            const SizedBox(height: 18),
            _LiveDuration(start: provider.sessionStart!),
          ],
        ],
      ),
    );
  }
}

// Animated rings that show tracking is live.
class _PulseRings extends StatefulWidget {
  const _PulseRings();

  @override
  State<_PulseRings> createState() => _PulseRingsState();
}

class _PulseRingsState extends State<_PulseRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => CustomPaint(
        size: const Size(110, 110),
        painter: _RingPainter(_c.value),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double t;
  _RingPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;
    for (var i = 0; i < 2; i++) {
      final p = (t + i * 0.5) % 1.0;
      final r = 38 + (maxR - 38) * p;
      final opacity = (1 - p) * 0.5;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}

class _LiveDuration extends StatefulWidget {
  final DateTime start;
  const _LiveDuration({required this.start});

  @override
  State<_LiveDuration> createState() => _LiveDurationState();
}

class _LiveDurationState extends State<_LiveDuration> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer =
        Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = DateTime.now().difference(widget.start);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 16, color: Colors.white),
          const SizedBox(width: 7),
          Text(
            'Running for ${formatDuration(elapsed)}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// Battery and saved-count tiles.

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class _BatteryTile extends StatelessWidget {
  final int level;
  const _BatteryTile({required this.level});

  IconData _icon() {
    if (level < 0) return Icons.battery_unknown_rounded;
    if (level <= 10) return Icons.battery_alert_rounded;
    if (level <= 25) return Icons.battery_2_bar_rounded;
    if (level <= 50) return Icons.battery_4_bar_rounded;
    if (level <= 80) return Icons.battery_6_bar_rounded;
    return Icons.battery_full_rounded;
  }

  Color _color() {
    switch (batterySeverity(level)) {
      case 'critical':
        return AppTheme.error;
      case 'low':
        return AppTheme.warning;
      case 'ok':
        return AppTheme.success;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _StatTile(
      icon: _icon(),
      color: _color(),
      label: 'Battery',
      value: batteryLabel(level),
    );
  }
}

class _PointsTile extends StatelessWidget {
  final int count;
  const _PointsTile({required this.count});

  @override
  Widget build(BuildContext context) {
    return _StatTile(
      icon: Icons.place_rounded,
      color: AppTheme.primary,
      label: count == 1 ? 'Location saved' : 'Locations saved',
      value: '$count',
    );
  }
}

// START and STOP buttons.

class _ActionButtons extends StatelessWidget {
  final TrackerProvider provider;
  const _ActionButtons({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isTracking = provider.isTracking;
    final isLoading = provider.isLoading;
    final startingNow = isLoading && !isTracking;
    final stoppingNow = isLoading && isTracking;
    final canStart = !isTracking && !isLoading;

    return Column(
      children: [
        _GradientButton(
          enabled: canStart,
          loading: startingNow,
          icon: Icons.play_arrow_rounded,
          label: startingNow ? 'STARTING…' : 'START',
          onPressed: () => provider.startTracking(),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 56,
          width: double.infinity,
          child: OutlinedButton(
            onPressed: (!isTracking || isLoading)
                ? null
                : () => provider.stopTracking(),
            child: stoppingNow
                ? const _BtnLoading(label: 'STOPPING…', color: AppTheme.error)
                : const _BtnLabel(icon: Icons.stop_rounded, label: 'STOP'),
          ),
        ),
      ],
    );
  }
}

// Gradient START button with a glow.
class _GradientButton extends StatelessWidget {
  final bool enabled;
  final bool loading;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const _GradientButton({
    required this.enabled,
    required this.loading,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1 : 0.55,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow:
              enabled ? AppTheme.coloredShadow(AppTheme.primary) : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: enabled ? onPressed : null,
            child: Center(
              child: loading
                  ? const _BtnLoading(label: 'STARTING…', color: Colors.white)
                  : _BtnLabel(icon: icon, label: label, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _BtnLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  const _BtnLabel({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 15.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
      color: color,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(width: 8),
        Text(label, style: style),
      ],
    );
  }
}

class _BtnLoading extends StatelessWidget {
  final String label;
  final Color color;
  const _BtnLoading({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        ),
        const SizedBox(width: 10),
        Text(label,
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
      ],
    );
  }
}

// Latest location card and the help guide.

class _LastRecordedCard extends StatelessWidget {
  final TrackerProvider provider;
  const _LastRecordedCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final last = provider.lastLocation!;
    final fmt = DateFormat('MMM d, h:mm:ss a');

    return PremiumCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LocationsScreen()),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.location_on_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Most recent location',
                    style: TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 3),
                PlaceName(
                  latitude: last.latitude,
                  longitude: last.longitude,
                  fallback:
                      '${last.latitude.toStringAsFixed(5)}, ${last.longitude.toStringAsFixed(5)}',
                ),
                const SizedBox(height: 2),
                Text(
                  '${last.latitude.toStringAsFixed(5)}, ${last.longitude.toStringAsFixed(5)}  ·  ${fmt.format(last.timestamp)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppTheme.textSecondary),
        ],
      ),
    );
  }
}

class _HowItWorksCard extends StatelessWidget {
  const _HowItWorksCard();

  @override
  Widget build(BuildContext context) {
    return const PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded,
                  size: 18, color: AppTheme.primary),
              SizedBox(width: 8),
              Text('How it works',
                  style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
            ],
          ),
          SizedBox(height: 16),
          _HowStep(
            n: '1',
            text: 'Tap START and allow location access.',
          ),
          _HowStep(
            n: '2',
            text: 'Your location is saved automatically every 60 seconds.',
          ),
          _HowStep(
            n: '3',
            text:
                'It keeps working in the background — even if you lock or close the app.',
          ),
          _HowStep(
            n: '4',
            text: 'Open the history icon at the top to review everything saved.',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _HowStep extends StatelessWidget {
  final String n;
  final String text;
  final bool isLast;
  const _HowStep({required this.n, required this.text, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppTheme.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Text(n,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: AppTheme.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onOpenSettings;
  const _ErrorBanner({required this.message, this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.errorLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppTheme.error, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Permission needed',
                        style: TextStyle(
                            color: AppTheme.error,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(message,
                        style: const TextStyle(
                            color: AppTheme.error, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          if (onOpenSettings != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onOpenSettings,
                style: TextButton.styleFrom(foregroundColor: AppTheme.error),
                icon: const Icon(Icons.settings_outlined, size: 16),
                label: const Text('Open Settings'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

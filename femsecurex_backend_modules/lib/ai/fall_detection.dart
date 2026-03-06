import 'package:sensors_plus/sensors_plus.dart';

class FallDetection {
  static const double _forceThreshold = 120; // Higher = less sensitive (avoids normal movement)
  static const Duration _cooldown = Duration(seconds: 60);

  DateTime? _lastTriggerTime;

  /// Starts listening to accelerometer and calls [onFallDetected] at most once per [_cooldown].
  void startDetection(void Function()? onFallDetected) {
    accelerometerEvents.listen((event) {
      final double force =
          event.x * event.x + event.y * event.y + event.z * event.z;

      if (force > _forceThreshold) {
        final now = DateTime.now();
        if (_lastTriggerTime != null &&
            now.difference(_lastTriggerTime!) < _cooldown) {
          return; // Still in cooldown
        }
        _lastTriggerTime = now;
        if (onFallDetected != null) {
          onFallDetected();
        }
      }
    });
  }
}

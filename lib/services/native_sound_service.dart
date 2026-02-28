import 'package:flutter/services.dart';

/// Plays native alarm/notification sounds on each platform.
class NativeSoundService {
  static const _channel = MethodChannel('com.playtime/sound');

  /// Play the device's default alarm sound.
  /// Falls back to system beep if alarm is unavailable.
  Future<void> playAlarm() async {
    try {
      await _channel.invokeMethod('playAlarm');
    } catch (e) {
      // Fallback: play system alert sound
      await SystemSound.play(SystemSoundType.alert);
    }
  }

  /// Stop any currently playing alarm sound.
  Future<void> stopAlarm() async {
    try {
      await _channel.invokeMethod('stopAlarm');
    } catch (_) {}
  }
}

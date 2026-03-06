import 'package:shared_preferences/shared_preferences.dart';

const String _keyEyeSafetyEnabled = 'eye_safety_monitoring_enabled';
const String _keyAutoVoiceEnabled = 'automatic_voice_monitoring_enabled';

/// Persists safety monitoring toggles.
class EyeSafetyPreferences {
  static Future<bool> isEyeSafetyEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyEyeSafetyEnabled) ?? false;
  }

  static Future<void> setEyeSafetyEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEyeSafetyEnabled, value);
  }

  static Future<bool> isAutoVoiceEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyAutoVoiceEnabled) ?? false;
  }

  static Future<void> setAutoVoiceEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAutoVoiceEnabled, value);
  }
}

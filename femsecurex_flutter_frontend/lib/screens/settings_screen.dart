import 'package:flutter/material.dart';
import '../services/eye_safety_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _eyeSafetyEnabled = false;
  bool _autoVoiceEnabled = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final eye = await EyeSafetyPreferences.isEyeSafetyEnabled();
    final voice = await EyeSafetyPreferences.isAutoVoiceEnabled();
    if (mounted) {
      setState(() {
        _eyeSafetyEnabled = eye;
        _autoVoiceEnabled = voice;
        _loading = false;
      });
    }
  }

  Future<void> _onEyeSafetyChanged(bool value) async {
    setState(() => _eyeSafetyEnabled = value);
    await EyeSafetyPreferences.setEyeSafetyEnabled(value);
  }

  Future<void> _onAutoVoiceChanged(bool value) async {
    setState(() => _autoVoiceEnabled = value);
    await EyeSafetyPreferences.setAutoVoiceEnabled(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Enable AI Eye Safety Monitoring'),
                  subtitle: const Text(
                    'Uses the front camera to detect signs of distress and can trigger SOS automatically.',
                  ),
                  value: _eyeSafetyEnabled,
                  onChanged: _onEyeSafetyChanged,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Enable automatic voice monitoring'),
                  subtitle: const Text(
                    'Periodically listens for panic in your voice and triggers SOS automatically (uses more battery).',
                  ),
                  value: _autoVoiceEnabled,
                  onChanged: _onAutoVoiceChanged,
                ),
              ],
            ),
    );
  }
}

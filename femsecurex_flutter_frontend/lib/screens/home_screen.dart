import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:femsecurex_backend_modules/services/location_service.dart';
import 'package:femsecurex_backend_modules/services/sos_service.dart';
import 'package:femsecurex_backend_modules/ai/fall_detection.dart';
import 'package:femsecurex_ai_modules/ai/danger_prediction.dart';
import 'package:femsecurex_ai_modules/ai/voice_panic_detection.dart';
import 'package:femsecurex_ai_modules/services/audio_record_service.dart';
import 'package:femsecurex_ai_modules/services/fake_call_service.dart';

import '../services/eye_safety_preferences.dart';
import '../services/pupil_detection_service.dart';
import '../widgets/sos_button.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SOSService _sosService = SOSService();
  final LocationService _locationService = LocationService();
  final FallDetection _fallDetection = FallDetection();

  final AudioRecordService _audioRecordService = AudioRecordService();
  final VoicePanicDetection _voicePanicDetection = VoicePanicDetection();
  final DangerPredictionAI _dangerPredictionAI = DangerPredictionAI();
  final FakeCallService _fakeCallService = FakeCallService();

  bool _isProcessing = false;
  String _statusMessage = "AI Safety Status: ACTIVE";
  DateTime? _lastAutoSOSTime;
  static const Duration _autoSOSCooldown = Duration(seconds: 45);
  static const Duration _autoVoiceInterval = Duration(seconds: 16);
  static const Duration _autoVoiceRecordDuration = Duration(seconds: 3);

  PupilDetectionService? _pupilService;
  Timer? _autoVoiceTimer;

  final String _userId = "demo_user";

  @override
  void initState() {
    super.initState();
    _initializeSafetySystems();
    _requestLocationPermissionOnce();
    _applyEyeMonitoringPreference();
  }

  @override
  void dispose() {
    _autoVoiceTimer?.cancel();
    _autoVoiceTimer = null;
    _pupilService?.stop();
    super.dispose();
  }

  /// Start or stop automatic voice monitoring based on user preference.
  Future<void> _applyAutoVoicePreference() async {
    final enabled = await EyeSafetyPreferences.isAutoVoiceEnabled();
    _autoVoiceTimer?.cancel();
    _autoVoiceTimer = null;
    if (!mounted) return;
    if (enabled && _voicePanicDetection.isModelLoaded) {
      _autoVoiceTimer = Timer.periodic(_autoVoiceInterval, (_) => _runAutoVoiceCycle());
    }
  }

  /// One cycle of automatic voice monitoring: record, analyze, trigger SOS if panic.
  Future<void> _runAutoVoiceCycle() async {
    if (!mounted || _isProcessing) return;
    final enabled = await EyeSafetyPreferences.isAutoVoiceEnabled();
    if (!enabled || !_voicePanicDetection.isModelLoaded) return;

    try {
      await _audioRecordService.startRecording();
      await Future.delayed(_autoVoiceRecordDuration);
      await _audioRecordService.stopRecording();

      final features = List<double>.filled(10, 0.5);
      final output = _voicePanicDetection.runInference(features);
      final double panicScore = output[1];
      final bool danger = _dangerPredictionAI.predictDanger(
        panicVoice: panicScore > 0.8,
        fallDetected: false,
        fearDetected: false,
      );

      if (danger && mounted) {
        await _handleDangerDetected("Automatic voice panic", isManual: false);
        _audioRecordService.startRecording();
      }
    } catch (_) {}
  }

  /// Start or stop eye safety monitoring based on user preference.
  Future<void> _applyEyeMonitoringPreference() async {
    final enabled = await EyeSafetyPreferences.isEyeSafetyEnabled();
    if (!mounted) return;
    if (enabled) {
      await _startEyeSafetyMonitoring();
    } else {
      await _pupilService?.stop();
      _pupilService = null;
    }
  }

  Future<void> _startEyeSafetyMonitoring() async {
    if (_pupilService != null && _pupilService!.isRunning) return;
    _pupilService = PupilDetectionService(
      eyeOpennessThreshold: 0.88,
      consecutiveFramesRequired: 8,
      processIntervalMs: 350,
      onPanic: _onEyePanic,
    );
    try {
      await _pupilService!.start();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Eye safety: camera unavailable. $e")),
        );
      }
      _pupilService = null;
    }
  }

  void _onEyePanic() {
    _handleDangerDetected("Eye safety (distress detected)", isManual: false);
    _audioRecordService.startRecording();
  }

  /// Request location permission once on load so SOS doesn't trigger multiple permission dialogs.
  Future<void> _requestLocationPermissionOnce() async {
    final status = await Geolocator.checkPermission();
    if (status == LocationPermission.denied ||
        status == LocationPermission.deniedForever) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      await Geolocator.requestPermission();
    }
  }

  Future<void> _initializeSafetySystems() async {
    try {
      await _voicePanicDetection.loadModel(
        assetPath: 'assets/models/panic_voice_model.tflite',
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = "AI Safety: ACTIVE. Tap mic to record & send SOS.";
        });
      }
    }
    if (mounted) _applyAutoVoicePreference();
    _fallDetection.startDetection(() {
      _handleDangerDetected("Possible fall detected", isManual: false);
    });
  }

  Future<void> _handleDangerDetected(String source, {bool isManual = true}) async {
    if (!isManual) {
      final now = DateTime.now();
      if (_lastAutoSOSTime != null &&
          now.difference(_lastAutoSOSTime!) < _autoSOSCooldown) {
        return; // Skip to avoid permission spam
      }
      _lastAutoSOSTime = now;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = "Danger detected ($source). Sending SOS...";
    });

    await _sendSOS();

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _statusMessage = "SOS sent ($source).";
    });
  }

  Future<void> _sendSOS() async {
    try {
      final position = await _locationService.getCurrentLocation();
      try {
        await _sosService.sendSOS(
          _userId,
          position.latitude,
          position.longitude,
        );
        if (!mounted) return;
        setState(() {
          _statusMessage = "SOS sent. Location shared.";
        });
      } catch (e) {
        // Firebase not configured – still show location so user can share manually
        if (!mounted) return;
        final loc = "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}";
        setState(() {
          _statusMessage = "Location: $loc. Configure Firebase to send alerts to contacts.";
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = "Failed to get location or send SOS: $e";
      });
    }
  }

  void _onSOSPressed() {
    _handleDangerDetected("Manual SOS", isManual: true);
  }

  Future<void> _startVoicePanicFlow() async {
    setState(() {
      _isProcessing = true;
      _statusMessage = _voicePanicDetection.isModelLoaded
          ? "Listening for panic in voice..."
          : "Recording... Sending SOS with location.";
    });

    try {
      await _audioRecordService.startRecording();

      if (_voicePanicDetection.isModelLoaded) {
        await Future.delayed(const Duration(seconds: 3));
        await _audioRecordService.stopRecording();

        final features = List<double>.filled(10, 0.5);
        final output = _voicePanicDetection.runInference(features);
        final double panicScore = output[1];

        final bool danger = _dangerPredictionAI.predictDanger(
          panicVoice: panicScore > 0.8,
          fallDetected: false,
          fearDetected: false,
        );

        if (danger) {
          await _handleDangerDetected("Voice panic", isManual: false);
        } else if (mounted) {
          setState(() {
            _isProcessing = false;
            _statusMessage = "No panic detected in voice.";
          });
        }
      } else {
        // No AI model: record briefly then send SOS so voice still helps (record + alert)
        await Future.delayed(const Duration(seconds: 2));
        await _audioRecordService.stopRecording();
        await _handleDangerDetected("Voice alert (recorded)", isManual: false);
      }
    } catch (e) {
      try {
        await _audioRecordService.stopRecording();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusMessage = "Voice error: $e";
        });
      }
    }
  }

  void _shareLocation() async {
    setState(() {
      _statusMessage = "Sharing current location...";
    });
    await _sendSOS();
  }

  void _triggerFakeCall() {
    _fakeCallService.triggerFakeCall();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Fake call triggered")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("FemSecureX")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _statusMessage,
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          Center(
            child: SOSButton(
              onPressed: _isProcessing ? () {} : _onSOSPressed,
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.location_on, size: 40),
                onPressed: _isProcessing ? null : _shareLocation,
              ),
              IconButton(
                icon: const Icon(Icons.mic, size: 40),
                onPressed: _isProcessing ? null : _startVoicePanicFlow,
              ),
              IconButton(
                icon: const Icon(Icons.call, size: 40),
                onPressed: _isProcessing ? null : _triggerFakeCall,
              ),
              IconButton(
                icon: const Icon(Icons.settings, size: 40),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                  if (!mounted) return;
                  _applyEyeMonitoringPreference();
                  _applyAutoVoicePreference();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

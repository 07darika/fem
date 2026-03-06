import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Size;
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// Service that uses the front camera and ML Kit face detection to monitor
/// eye openness (as a proxy for pupil dilation / fear response) and triggers
/// [onPanic] when a threshold is exceeded for a sustained period.
class PupilDetectionService {
  PupilDetectionService({
    this.eyeOpennessThreshold = 0.88,
    this.consecutiveFramesRequired = 8,
    this.processIntervalMs = 350,
    required this.onPanic,
  });

  /// Eye openness above this (0..1) is considered "wide-eyed" (fear/surprise).
  final double eyeOpennessThreshold;

  /// Number of consecutive frames above threshold before triggering panic.
  final int consecutiveFramesRequired;

  /// Process a frame at most every [processIntervalMs] to save battery.
  final int processIntervalMs;

  /// Called when panic condition is detected. Implementer should trigger SOS,
  /// share location, and start recording.
  final void Function() onPanic;

  CameraController? _controller;
  FaceDetector? _faceDetector;
  bool _isRunning = false;
  int _consecutiveWideEyes = 0;
  DateTime? _lastProcessTime;

  bool get isRunning => _isRunning;

  /// Request camera permission (call before [start]).
  static Future<bool> requestCameraPermission() async {
    if (Platform.isAndroid) {
      // camera plugin handles permission on first use
      return true;
    }
    return true;
  }

  /// Initialize and start monitoring with the front camera.
  /// Call [stop] when leaving the screen or when the user disables the feature.
  Future<void> start() async {
    if (_isRunning) return;

    final cameras = await availableCameras();
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.fast,
        enableContours: false,
        enableLandmarks: true,
        enableTracking: false,
        minFaceSize: 0.2,
      ),
    );

    _controller = CameraController(
      front,
      ResolutionPreset.low,
      imageFormatGroup: ImageFormatGroup.nv21,
      enableAudio: false,
    );

    await _controller!.initialize();

    _isRunning = true;
    _consecutiveWideEyes = 0;
    _lastProcessTime = null;

    await _controller!.startImageStream(_onCameraImage);
  }

  void _onCameraImage(CameraImage image) {
    if (!_isRunning || _faceDetector == null || _controller == null) return;

    final now = DateTime.now();
    if (_lastProcessTime != null &&
        now.difference(_lastProcessTime!).inMilliseconds < processIntervalMs) {
      return;
    }
    _lastProcessTime = now;

    final rotation = _rotationFromSensor(_controller!.description.sensorOrientation);
    if (image.planes.length != 1) return;
    final plane = image.planes.first;
    final bytes = Uint8List.fromList(plane.bytes);
    _processImage(
      bytes: bytes,
      width: image.width,
      height: image.height,
      bytesPerRow: plane.bytesPerRow,
      rotation: rotation,
    );
  }

  Future<void> _processImage({
    required Uint8List bytes,
    required int width,
    required int height,
    required int bytesPerRow,
    required InputImageRotation rotation,
  }) async {
    if (!_isRunning || _faceDetector == null) return;
    final input = InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(width.toDouble(), height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: bytesPerRow,
      ),
    );

    try {
      final faces = await _faceDetector!.processImage(input);
      if (faces.isEmpty) {
        _consecutiveWideEyes = 0;
        return;
      }

      final face = faces.first;
      final leftOpen = face.leftEyeOpenProbability ?? 0;
      final rightOpen = face.rightEyeOpenProbability ?? 0;
      final avgOpen = (leftOpen + rightOpen) / 2;

      if (avgOpen >= eyeOpennessThreshold) {
        _consecutiveWideEyes++;
        if (_consecutiveWideEyes >= consecutiveFramesRequired) {
          _consecutiveWideEyes = 0;
          onPanic();
        }
      } else {
        _consecutiveWideEyes = 0;
      }
    } catch (_) {
      _consecutiveWideEyes = 0;
    }
  }

  InputImageRotation _rotationFromSensor(int sensorOrientation) {
    switch (sensorOrientation) {
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  /// Stop the camera and release resources.
  /// Uses a short delay after stopping the stream so in-flight frames
  /// don't trigger native-side errors when the engine detaches.
  Future<void> stop() async {
    _isRunning = false;
    final controller = _controller;
    _controller = null;
    _faceDetector?.close();
    _faceDetector = null;
    _consecutiveWideEyes = 0;

    if (controller == null) return;
    try {
      await controller.stopImageStream();
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      await controller.dispose();
    } catch (_) {}
  }
}

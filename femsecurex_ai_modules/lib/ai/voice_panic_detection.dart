import 'package:tflite_flutter/tflite_flutter.dart';

class VoicePanicDetection {
  Interpreter? _interpreter;

  bool get isModelLoaded => _interpreter != null;

  /// Load from [assetPath] if provided (app bundle), else from package.
  Future<void> loadModel({String? assetPath}) async {
    try {
      final path = assetPath ??
          'packages/femsecurex_ai_modules/assets/models/panic_voice_model.tflite';
      _interpreter = await Interpreter.fromAsset(path);
    } catch (_) {
      _interpreter = null;
      // App still works without voice model (SOS/location work)
    }
  }

  List<double> runInference(List<double> features) {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError('Voice panic model not loaded.');
    }
    var input = [features];
    var output = List.filled(1 * 2, 0.0).reshape([1, 2]);
    interpreter.run(input, output);
    return output[0];
  }
}

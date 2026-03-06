
class DangerPredictionAI {

  bool predictDanger({
    required bool panicVoice,
    required bool fallDetected,
    required bool fearDetected,
  }) {

    if (panicVoice || fallDetected || fearDetected) {
      return true;
    }

    return false;
  }
}

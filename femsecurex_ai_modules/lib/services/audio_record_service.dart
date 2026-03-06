
import 'package:record/record.dart';

class AudioRecordService {

  final recorder = AudioRecorder();

  Future<void> startRecording() async {
    await recorder.start(
      const RecordConfig(),
      path: 'panic_audio.m4a',
    );
  }

  Future<void> stopRecording() async {
    await recorder.stop();
  }
}

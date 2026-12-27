import '../../models/audio_file.dart';
import '../app_exception.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'audio_repository.dart';

/// ไฟล์เสียงจำลอง ทุกเหตุเล่นเสียงตัวอย่างไฟล์เดียวกัน
class AudioMock implements AudioRepository, MockData {
  final _store = MockStore.instance;

  /// ขนาดจริงของ sample_alert.wav
  static const _sampleBytes = 32044;

  @override
  Future<Uri> file(String filename) async {
    await _store.wait();
    if (filename.isEmpty) throw const AppException('ไม่พบไฟล์เสียง', statusCode: 404);
    return Uri.parse('asset:///assets/audio/sample_alert.wav'); // ไฟล์ที่ฝังมากับแอป
  }

  @override
  Future<List<AudioFile>> listAll() async {
    await _store.wait();
    return [
      for (final alert in _store.myAlerts)
        if (alert.audioUrl.isNotEmpty)
          AudioFile(
            filename: alert.audioFilename,
            sizeBytes: _sampleBytes,
            createdAt: alert.createdAt,
            patientName: alert.patientName,
            room: alert.room,
            confidence: alert.confidence,
          ),
    ];
  }

  @override
  Future<void> delete(String filename) async {
    await _store.wait();
    for (final row in _store.alerts) {
      if (_store.toAlert(row).audioFilename == filename) row['audio_deleted'] = true;
    }
    dataChanges.notify();
  }
}

import '../../models/audio_file.dart';

/// คำสั่งเกี่ยวกับไฟล์เสียงของเหตุ
abstract interface class AudioRepository {
  /// ที่อยู่ของไฟล์เสียงที่พร้อมเล่น ส่งให้ AudioPlayerBar ได้เลย
  Future<Uri> file(String filename);

  // ด้านล่างใช้ได้เฉพาะผู้ดูแลระบบ

  /// ไฟล์เสียงทั้งหมด ใหม่สุดก่อน
  Future<List<AudioFile>> listAll();

  Future<void> delete(String filename);
}

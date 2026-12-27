import 'alert_event.dart';
import 'json_utils.dart';

/// ไฟล์เสียงหนึ่งไฟล์บนเซิร์ฟเวอร์ ใช้ในหน้า A08
class AudioFile {
  const AudioFile({
    required this.filename,
    required this.sizeBytes,
    required this.createdAt,
    this.patientName = '',
    this.room = '',
    this.confidence,
  });

  /// /api/audio ไม่บอกว่าเป็นเสียงของใคร ต้องหาเหตุที่ใช้ไฟล์นี้มาใส่ให้เอง (null = หาไม่เจอ)
  factory AudioFile.fromJson(Map<String, dynamic> json, {AlertEvent? alert}) => AudioFile(
    filename: asText(json['filename']),
    sizeBytes: asInt(json['size_bytes']),
    createdAt: alert?.createdAt ?? asDate(json['created_at'])!,
    patientName: alert?.patientName ?? '',
    room: alert?.room ?? '',
    confidence: alert?.confidence,
  );

  final String filename;
  final int sizeBytes;
  final DateTime createdAt;
  final String patientName;
  final String room;
  final double? confidence;
}

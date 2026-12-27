import '../../models/announcement.dart';

/// คำสั่งเกี่ยวกับประกาศ
abstract interface class AnnouncementRepository {
  /// ประกาศที่ฉันเห็นได้ ใหม่สุดก่อน
  Future<List<Announcement>> list();

  Future<void> markRead(int id);

  // ด้านล่างใช้ได้เฉพาะผู้ดูแลระบบ

  /// ประกาศทั้งหมด พร้อมจำนวนคนที่อ่านแล้ว
  Future<List<Announcement>> listAll();

  Future<Announcement> byId(int id);

  Future<void> create({required String title, required String body, required bool sendPush});

  /// แก้ประกาศเดิม ส่งพุชอีกครั้งเฉพาะเมื่อ sendPush เป็น true
  Future<void> update(
    int id, {
    required String title,
    required String body,
    required bool sendPush,
  });

  Future<void> delete(int id);
}

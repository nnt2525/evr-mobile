import '../../models/inbox_item.dart';

/// คำสั่งเกี่ยวกับกล่องการแจ้งเตือน เก็บในเครื่องนี้เท่านั้น
abstract interface class InboxRepository {
  /// ใหม่สุดก่อน
  Future<List<InboxItem>> list();

  Future<int> unreadCount();

  Future<void> markRead(int id);

  Future<void> markAllRead();

  /// เก็บแจ้งเตือนที่เพิ่งได้รับ
  Future<void> add({
    required InboxType type,
    required InboxSource source,
    required String title,
    required String body,
    String? route,
  });
}

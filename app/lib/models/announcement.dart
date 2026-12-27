/// ประกาศจากผู้ดูแลระบบ
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.pushSent = false,
    this.readCount = 0,
    this.audienceCount = 0,
  });

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;

  /// เคยส่งแจ้งเตือนแบบพุชแล้วไหม
  final bool pushSent;

  /// อ่านแล้วกี่คน จากผู้ดูแลทั้งหมดกี่คน
  final int readCount;
  final int audienceCount;
}

import '../../models/announcement.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'announcement_repository.dart';

/// ประกาศจำลอง
class AnnouncementMock implements AnnouncementRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<List<Announcement>> list() => listAll(); // ประกาศทุกอันส่งถึงผู้ดูแลทุกคน

  @override
  Future<void> markRead(int id) async {
    await _store.wait();
    final readBy = _store.byId(_store.announcements, id)['read_by'] as List;
    if (readBy.contains(_store.currentUserId)) return;
    readBy.add(_store.currentUserId);
    dataChanges.notify();
  }

  @override
  Future<List<Announcement>> listAll() async {
    await _store.wait();
    return _store.announcements.map(_toAnnouncement).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Announcement> byId(int id) async {
    await _store.wait();
    return _toAnnouncement(_store.byId(_store.announcements, id));
  }

  @override
  Future<void> create({required String title, required String body, required bool sendPush}) async {
    await _store.wait();
    _store.announcements.add({
      'id': _store.nextId(_store.announcements),
      'title': title,
      'body': body,
      'at': DateTime.now(),
      'push_sent': sendPush,
      'read_by': <dynamic>[],
    });
    dataChanges.notify();
  }

  @override
  Future<void> update(
    int id, {
    required String title,
    required String body,
    required bool sendPush,
  }) async {
    await _store.wait();
    final row = _store.byId(_store.announcements, id);
    row['title'] = title;
    row['body'] = body;
    row['push_sent'] = row['push_sent'] || sendPush; // เคยส่งแล้วก็ยังนับว่าเคยส่ง
    dataChanges.notify();
  }

  @override
  Future<void> delete(int id) async {
    await _store.wait();
    _store.announcements.remove(_store.byId(_store.announcements, id));
    dataChanges.notify();
  }

  Announcement _toAnnouncement(MockRow row) {
    final caregiverIds = [
      for (final user in _store.users)
        if (user['role'] == 'caregiver') user['id'],
    ];
    return Announcement(
      id: row['id'],
      title: row['title'],
      body: row['body'],
      createdAt: row['at'],
      pushSent: row['push_sent'],
      readCount: (row['read_by'] as List).where(caregiverIds.contains).length,
      audienceCount: caregiverIds.length,
    );
  }
}

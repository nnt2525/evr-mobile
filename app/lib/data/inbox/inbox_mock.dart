import '../../models/inbox_item.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'inbox_repository.dart';

/// กล่องการแจ้งเตือนจำลอง
class InboxMock implements InboxRepository, MockData {
  final _store = MockStore.instance;

  List<MockRow> get _rows => _store.mine(_store.inbox);

  @override
  Future<List<InboxItem>> list() async {
    await _store.wait();
    return _rows.map(_toItem).toList()..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
  }

  @override
  Future<int> unreadCount() async {
    await _store.wait();
    return _rows.where((row) => row['is_read'] == false).length;
  }

  @override
  Future<void> markRead(int id) async {
    await _store.wait();
    _store.byId(_rows, id)['is_read'] = true;
    dataChanges.notify();
  }

  @override
  Future<void> markAllRead() async {
    await _store.wait();
    for (final row in _rows) {
      row['is_read'] = true;
    }
    dataChanges.notify();
  }

  @override
  Future<void> add({
    required InboxType type,
    required InboxSource source,
    required String title,
    required String body,
    String? route,
  }) async {
    await _store.wait();
    _store.inbox.add({
      'id': _store.nextId(_store.inbox),
      'user_id': _store.currentUserId,
      'type': type.name,
      'source': source.name,
      'title': title,
      'body': body,
      'route': route,
      'at': DateTime.now(),
      'is_read': false,
    });
    dataChanges.notify();
  }

  InboxItem _toItem(MockRow row) => InboxItem(
    id: row['id'],
    type: InboxType.values.byName(row['type']),
    source: InboxSource.values.byName(row['source']),
    title: row['title'],
    body: row['body'],
    receivedAt: row['at'],
    route: row['route'],
    isRead: row['is_read'],
  );
}

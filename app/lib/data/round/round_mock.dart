import '../../models/visit_round.dart';
import '../../utils/format.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'round_repository.dart';

/// รอบตรวจเยี่ยมจำลอง ยังไม่ตั้งเตือนจริง (ทำตอน /evr-local C16)
class RoundMock implements RoundRepository, MockData {
  final _store = MockStore.instance;

  List<MockRow> get _rows => _store.mine(_store.rounds);

  @override
  Future<List<VisitRound>> list() async {
    await _store.wait();
    return _rows.map(_toRound).toList();
  }

  @override
  Future<VisitRound> byId(int id) async {
    await _store.wait();
    return _toRound(_store.byId(_rows, id));
  }

  @override
  Future<void> save(VisitRound round) async {
    await _store.wait();
    final MockRow row;
    if (round.id == 0) {
      row = {'id': _store.nextId(_store.rounds), 'user_id': _store.currentUserId};
      _store.rounds.add(row);
    } else {
      row = _store.byId(_rows, round.id);
    }
    row.addAll({
      'patient_id': round.patientId,
      'topic': round.topic,
      'every_hours': round.everyHours,
      'start': clockTime(round.start),
      'end': clockTime(round.end),
      'enabled': round.enabled,
    });
    dataChanges.notify();
  }

  @override
  Future<void> setEnabled(int id, bool enabled) async {
    await _store.wait();
    _store.byId(_rows, id)['enabled'] = enabled;
    dataChanges.notify();
  }

  @override
  Future<void> delete(int id) async {
    await _store.wait();
    _store.rounds.remove(_store.byId(_rows, id));
    dataChanges.notify();
  }

  VisitRound _toRound(MockRow row) {
    final patient = _store.byId(_store.patients, row['patient_id']);
    return VisitRound(
      id: row['id'],
      patientId: patient['id'],
      patientName: patient['name'],
      room: patient['room'],
      topic: row['topic'],
      everyHours: row['every_hours'],
      start: parseClockTime(row['start']),
      end: parseClockTime(row['end']),
      enabled: row['enabled'],
    );
  }
}

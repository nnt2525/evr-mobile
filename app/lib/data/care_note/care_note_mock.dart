import '../../models/care_note.dart';
import '../app_exception.dart';
import '../data_changes.dart';
import '../mock_store.dart';
import 'care_note_repository.dart';

/// บันทึกการดูแลจำลอง
class CareNoteMock implements CareNoteRepository, MockData {
  final _store = MockStore.instance;

  @override
  Future<List<CareNote>> list(int patientId) async {
    await _store.wait();
    return _rowsOf(patientId).map(_toNote).toList()..sort((a, b) => b.notedAt.compareTo(a.notedAt));
  }

  @override
  Future<CareNote> byId(int patientId, int id) async {
    await _store.wait();
    return _toNote(_store.byId(_rowsOf(patientId), id));
  }

  @override
  Future<CareNote> create({
    required int patientId,
    required CareNoteCategory category,
    required DateTime notedAt,
    required String detail,
  }) async {
    await _store.wait();
    _store.myPatient(patientId); // ตรวจว่าเป็นผู้ป่วยของฉันก่อน
    final row = <String, dynamic>{
      'id': _store.nextId(_store.careNotes),
      'patient_id': patientId,
      'category': category.code,
      'at': notedAt,
      'detail': detail,
      'author_id': _store.currentUserId,
    };
    _store.careNotes.add(row);
    dataChanges.notify();
    return _toNote(row);
  }

  @override
  Future<CareNote> update(
    int id, {
    required CareNoteCategory category,
    required DateTime notedAt,
    required String detail,
  }) async {
    await _store.wait();
    final row = _ownRow(id)
      ..['category'] = category.code
      ..['at'] = notedAt
      ..['detail'] = detail;
    dataChanges.notify();
    return _toNote(row);
  }

  @override
  Future<void> delete(int id) async {
    await _store.wait();
    _store.careNotes.remove(_ownRow(id));
    dataChanges.notify();
  }

  /// บันทึกทั้งหมดของผู้ป่วยหนึ่งคน ซึ่งต้องเป็นผู้ป่วยของฉัน
  List<MockRow> _rowsOf(int patientId) {
    _store.myPatient(patientId);
    return _store.careNotes.where((row) => row['patient_id'] == patientId).toList();
  }

  MockRow _ownRow(int id) {
    final row = _store.byId(_store.careNotes, id);
    if (row['author_id'] == _store.currentUserId) return row;
    throw const AppException('แก้หรือลบได้เฉพาะบันทึกของตัวเอง', statusCode: 403);
  }

  CareNote _toNote(MockRow row) => CareNote(
    id: row['id'],
    patientId: row['patient_id'],
    category: CareNoteCategory.fromCode(row['category']),
    notedAt: row['at'],
    detail: row['detail'],
    authorId: row['author_id'],
    authorName: _store.userName(row['author_id'])!, // ทุกบันทึกมีคนเขียนเสมอ
  );
}

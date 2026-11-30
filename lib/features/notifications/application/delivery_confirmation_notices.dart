import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../consultation/domain/models/saved_consultation.dart';

abstract interface class LocalNoticeStore {
  Future<bool> contains(String key);
  Future<void> mark(String key);
}

class SecureLocalNoticeStore implements LocalNoticeStore {
  SecureLocalNoticeStore(this.storage);
  final FlutterSecureStorage storage;

  @override
  Future<bool> contains(String key) async =>
      await storage.read(key: key) == 'shown';

  @override
  Future<void> mark(String key) => storage.write(key: key, value: 'shown');
}

class MemoryLocalNoticeStore implements LocalNoticeStore {
  final _keys = <String>{};
  @override
  Future<bool> contains(String key) async => _keys.contains(key);
  @override
  Future<void> mark(String key) async {
    _keys.add(key);
  }
}

class DeliveryConfirmationNotices {
  DeliveryConfirmationNotices(this.show, {LocalNoticeStore? store})
    : store = store ?? MemoryLocalNoticeStore();
  final Future<void> Function(int id, String message) show;
  final LocalNoticeStore store;
  final _previous = <String, String>{};
  Future<void> _queue = Future<void>.value();

  Future<void> announce(
    List<SavedConsultation> before,
    List<SavedConsultation> after,
  ) {
    final operation = _queue.then((_) => _announce(before, after));
    _queue = operation.catchError((Object _) {});
    return operation;
  }

  String _identity(SavedConsultation row) => row.mobileConsultationId;

  Future<void> _announce(
    List<SavedConsultation> before,
    List<SavedConsultation> after,
  ) async {
    for (final row in before) {
      _previous.putIfAbsent(_identity(row), () => row.syncStatus);
    }
    for (final row in after) {
      if (!row.draft.helpRequested) continue;
      final identity = _identity(row);
      final status = row.syncStatus;
      if (status == 'confirmed' &&
          row.backendConsultationId?.isNotEmpty != true) {
        continue;
      }
      final pendingKey = 'lifeline_local_notice_pending_$identity';
      final confirmedKey = 'lifeline_local_notice_confirmed_$identity';
      if (status == 'pending' && !await store.contains(confirmedKey)) {
        if (!await store.contains(pendingKey)) {
          await show(row.id * 2, 'Consulta guardada. Envío pendiente');
          await store.mark(pendingKey);
        }
      } else if (status == 'confirmed' &&
          row.backendConsultationId?.isNotEmpty == true &&
          (_previous[identity] != null && _previous[identity] != 'confirmed' ||
              await store.contains(pendingKey))) {
        if (!await store.contains(confirmedKey)) {
          await show(row.id * 2 + 1, 'Envío confirmado');
          await store.mark(confirmedKey);
        }
      }
      _previous[identity] = status;
    }
  }
}

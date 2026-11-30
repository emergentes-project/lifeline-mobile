import 'package:flutter_test/flutter_test.dart';
import 'package:lifeline_mobile/features/consultation/domain/models/consultation_draft.dart';
import 'package:lifeline_mobile/features/consultation/domain/models/saved_consultation.dart';
import 'package:lifeline_mobile/features/notifications/application/delivery_confirmation_notices.dart';

SavedConsultation saved(
  String status, {
  int id = 1,
  bool help = true,
  bool receipt = true,
}) => SavedConsultation(
  id: id,
  createdAt: DateTime.utc(2026, 11, 29),
  draft: ConsultationDraft(description: 'Prueba', helpRequested: help),
  patient: null,
  guidance: null,
  mobileConsultationId: 'mobile-$id',
  idempotencyKey: 'key-$id',
  backendConsultationId: status == 'confirmed' && receipt
      ? 'receipt-$id'
      : null,
  syncStatus: status,
);

void main() {
  test(
    'new local request announces pending without any server receipt',
    () async {
      final shown = <String>[];
      final notices = DeliveryConfirmationNotices(
        (_, message) async => shown.add(message),
      );
      await notices.announce([], [saved('pending')]);
      expect(shown, ['Consulta guardada. Envío pendiente']);
    },
  );

  test(
    'pending then receipt-confirmed each announce once across retries and recreation',
    () async {
      final store = MemoryLocalNoticeStore();
      final shown = <String>[];
      Future<void> show(int id, String message) async {
        shown.add(message);
      }

      var notices = DeliveryConfirmationNotices(show, store: store);
      await Future.wait([
        notices.announce([], [saved('pending')]),
        notices.announce([], [saved('pending')]),
      ]);
      await notices.announce([saved('pending')], [saved('sending')]);
      await notices.announce([saved('sending')], [saved('pending')]);
      notices = DeliveryConfirmationNotices(show, store: store);
      await notices.announce([], [saved('pending')]);
      await Future.wait([
        notices.announce([saved('pending')], [saved('confirmed')]),
        notices.announce([saved('pending')], [saved('confirmed')]),
      ]);
      notices = DeliveryConfirmationNotices(show, store: store);
      await notices.announce([saved('pending')], [saved('confirmed')]);
      await notices.announce([], [saved('pending')]);
      expect(shown, ['Consulta guardada. Envío pendiente', 'Envío confirmado']);
    },
  );

  test(
    'old confirmed rows and unverified confirmations do not announce success',
    () async {
      final shown = <String>[];
      final notices = DeliveryConfirmationNotices(
        (_, message) async => shown.add(message),
      );
      await notices.announce([], [saved('confirmed')]);
      await notices.announce(
        [saved('pending', id: 2)],
        [saved('confirmed', id: 2, receipt: false)],
      );
      await notices.announce([], [saved('failed', id: 3)]);
      await notices.announce([], [saved('sending', id: 4)]);
      await notices.announce([], [saved('pending', id: 5, help: false)]);
      expect(shown, isEmpty);
    },
  );

  test(
    'a failed display can be retried without claiming it was shown',
    () async {
      var fail = true;
      final shown = <String>[];
      final notices = DeliveryConfirmationNotices((_, message) async {
        if (fail) throw StateError('notification unavailable');
        shown.add(message);
      });
      await expectLater(
        notices.announce([], [saved('pending')]),
        throwsStateError,
      );
      fail = false;
      await notices.announce([], [saved('pending')]);
      expect(shown, ['Consulta guardada. Envío pendiente']);
    },
  );

  test('each consultation has distinct stable notification IDs', () async {
    final ids = <int>[];
    final notices = DeliveryConfirmationNotices((id, _) async => ids.add(id));
    await notices.announce([], [saved('pending'), saved('pending', id: 2)]);
    await notices.announce([saved('pending')], [saved('confirmed')]);
    expect(ids, [2, 4, 3]);
  });
}

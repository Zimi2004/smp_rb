import 'package:flutter_test/flutter_test.dart';
import 'package:ambulance_docs_free/data/protocols_data.dart';

void main() {
  test('Проверка целостности базы протоколов СМП', () {
    expect(allMedicalOrders, isNotEmpty);

    final ids = <String>{};
    for (final order in allMedicalOrders) {
      expect(order.id, isNotEmpty);
      expect(order.shortTitle, isNotEmpty);
      expect(order.protocols, isNotEmpty);
      expect(ids.add(order.id), isTrue, reason: 'Дубликат order.id: ${order.id}');

      for (final protocol in order.protocols) {
        expect(protocol.id, isNotEmpty);
        expect(protocol.title, isNotEmpty);
        expect(protocol.steps, isNotEmpty);
      }
    }
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:ambulance_docs_free/data/protocol_model.dart';
import 'package:ambulance_docs_free/data/order_99.dart';
import 'package:ambulance_docs_free/screens/unified_order_reader_screen.dart';

void main() {
  group('UnifiedOrderDocument adapter', () {
    test('groups protocols by category and preserves source order', () {
      const order = MedicalOrder(
        id: 'test_order',
        shortTitle: 'Тестовый документ',
        fullTitle: 'Тестовый документ',
        description: 'Тест',
        protocols: [
          ProtocolItem(
            id: 'p1',
            orderTitle: 'Тест',
            category: 'Глава 1',
            title: 'Первый раздел',
            steps: ['Текст 1'],
          ),
          ProtocolItem(
            id: 'p2',
            orderTitle: 'Тест',
            category: 'Глава 2',
            title: 'Второй раздел',
            steps: ['Текст 2'],
          ),
          ProtocolItem(
            id: 'p3',
            orderTitle: 'Тест',
            category: 'Глава 1',
            title: 'Третий раздел',
            steps: ['Текст 3'],
          ),
        ],
      );

      final document = UnifiedOrderDocument.fromMedicalOrder(order);

      expect(document.chapters.map((chapter) => chapter.title).toList(),
          ['Глава 1', 'Глава 2']);
      expect(
        document.chapters.first.protocols.map((protocol) => protocol.id).toList(),
        ['p1', 'p3'],
      );
      expect(document.chapters.last.protocols.single.id, 'p2');
    });

    test('exposes only explicitly structured medication entries', () {
      const medication = MedicationItem(
        name: 'Препарат А',
        dose: 'Доза из тестовых данных',
        note: 'Примечание',
      );
      const order = MedicalOrder(
        id: 'medication_order',
        shortTitle: 'Тест',
        fullTitle: 'Тест',
        description: 'Тест',
        protocols: [
          ProtocolItem(
            id: 'p1',
            orderTitle: 'Тест',
            category: 'Глава 1',
            title: 'Раздел с карточкой',
            steps: ['В тексте также может встречаться название другого препарата.'],
            medications: [medication],
          ),
          ProtocolItem(
            id: 'p2',
            orderTitle: 'Тест',
            category: 'Глава 2',
            title: 'Раздел без карточки',
            steps: ['Текст'],
          ),
        ],
      );

      final document = UnifiedOrderDocument.fromMedicalOrder(order);

      expect(document.medications, hasLength(1));
      expect(document.medications.single.medication.name, 'Препарат А');
      expect(document.medications.single.protocol.id, 'p1');
    });

    test('keeps optional original-source metadata available', () {
      const order = MedicalOrder(
        id: 'source_order',
        shortTitle: 'Тест',
        fullTitle: 'Тест',
        description: 'Тест',
        protocols: [],
      );

      const document = UnifiedOrderDocument(
        source: order,
        originalPdfAsset: 'assets/documents/test.pdf',
        officialSourceUrl: 'https://example.org/document',
        effectiveDate: '2026-01-01',
      );

      expect(document.originalPdfAsset, 'assets/documents/test.pdf');
      expect(document.officialSourceUrl, 'https://example.org/document');
      expect(document.effectiveDate, '2026-01-01');
    });
    test('order 99 appendix 5 and 6 expose source-referenced medication cards', () {
      final alcohol = order99.protocols.singleWhere(
        (protocol) => protocol.id == 'order99_13_app5_alcohol',
      );
      final ventilation = order99.protocols.singleWhere(
        (protocol) => protocol.id == 'order99_14_app6_mv_sedation',
      );

      expect(alcohol.medications, isNotEmpty);
      expect(ventilation.medications, isNotEmpty);
      expect(
        alcohol.medications.every((item) => item.sourceReference != null),
        isTrue,
      );
      expect(
        ventilation.medications.every((item) => item.sourceReference != null),
        isTrue,
      );
      expect(alcohol.warning, contains('изображения таблицы'));
      expect(ventilation.warning, contains('оригинальной таблицей'));
      expect(
        order99.protocols.any((protocol) => protocol.id == 'order99_09_app1_cpr_form'),
        isTrue,
      );
      expect(
        order99.protocols.any((protocol) => protocol.id == 'order99_10_app2_basic_cpr'),
        isTrue,
      );
      expect(
        order99.protocols.any((protocol) => protocol.id == 'order99_11_app3_advanced_cpr'),
        isTrue,
      );
      final order99Document = UnifiedOrderDocument.fromMedicalOrder(order99);
      expect(order99Document.effectiveDate, '23.08.2021');
      expect(order99Document.originalPdfAsset, 'assets/documents/order_99_original.pdf');
      expect(
        order99Document.officialSourceUrl,
        'https://pravo.by/document/?guid=3961&p0=W22137288p',
      );
    });

  });
}

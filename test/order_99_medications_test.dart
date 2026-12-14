import 'package:flutter_test/flutter_test.dart';

import 'package:ambulance_docs_free/data/order_99.dart';

void main() {
  group('Постановление МЗ РБ № 99 — лекарственные карточки', () {
    test('глава 3 содержит семь карточек лекарств для СЛР', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_03_cpr',
      );

      expect(protocol.medications, hasLength(7));
      expect(protocol.medications.map((item) => item.name), containsAll([
        'Эпинефрин (адреналин)',
        'Амиодарон',
        'Лидокаин',
        'Магния сульфат',
        'Кальция хлорид',
        'Кальция глюконат',
        'Натрия гидрокарбонат',
      ]));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Амиодарон').dilution,
        contains('только 5 % раствором глюкозы'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Лидокаин').restrictions,
        contains('Не вводить, если уже вводился амиодарон'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Натрия гидрокарбонат').restrictions,
        contains('Рутинное применение при СЛР не рекомендовано'),
      );
      expect(protocol.steps.join('\\n'), contains('КАЛЬЦИЯ ГЛЮКОНАТ 10%'));
    });

    test('приложение 5 содержит шесть структурированных назначений', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_13_app5_alcohol',
      );

      expect(protocol.medications, hasLength(6));
      expect(protocol.medications.map((item) => item.name), containsAll([
        'Диазепам',
        'Мидазолам',
        'Фенобарбитал',
        'Галоперидол',
        'Клонидин',
        'Дексмедетомидин',
      ]));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Клонидин').dilution,
        contains('довести до 20 мл'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Дексмедетомидин').restrictions,
        contains('Off-label'),
      );
    });

    test('приложение 6 содержит девять структурированных назначений', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_14_app6_mv_sedation',
      );

      expect(protocol.medications, hasLength(9));
      expect(protocol.medications.map((item) => item.name), containsAll([
        'Пропофол',
        'Мидазолам',
        'Диазепам',
        'Фентанил',
        'Морфин',
        'Клонидин',
        'Дексмедетомидин',
        'Тиопентал натрия',
        'Кетамин',
      ]));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Морфин').dilution,
        contains('1–2 мг/мл'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Кетамин').concentration,
        contains('0,5 г'),
      );
    });

    test('карточки не удаляют исходный текст таблиц приложений', () {
      final alcohol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_13_app5_alcohol',
      );
      final ventilation = order99.protocols.singleWhere(
        (item) => item.id == 'order99_14_app6_mv_sedation',
      );

      expect(alcohol.steps.join('\n'), contains('Дозировки и разведения приведены'));
      expect(ventilation.steps.join('\n'), contains('Для пациента 70 кг'));
    });

    test('все карточки имеют дозу, а поля деталей не пустые при наличии', () {
      final protocols = order99.protocols.where(
        (item) => item.medications.isNotEmpty,
      );

      for (final protocol in protocols) {
        for (final medication in protocol.medications) {
          expect(medication.name.trim(), isNotEmpty);
          expect(medication.dose.trim(), isNotEmpty);
          if (medication.concentration != null) {
            expect(medication.concentration!.trim(), isNotEmpty);
          }
          if (medication.dilution != null) {
            expect(medication.dilution!.trim(), isNotEmpty);
          }
        }
      }
    });
  });
}

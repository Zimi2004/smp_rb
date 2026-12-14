import 'package:flutter_test/flutter_test.dart';

import 'package:ambulance_docs_free/data/order_99.dart';

void main() {
  group('Постановление МЗ РБ № 99 — лекарственные карточки', () {
    test('глава 1 содержит область действия и обязательность клинического протокола', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_01_general',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.title, contains('п. 1–3'));
      expect(text, contains('определяет общие требования к объёму оказания медицинской помощи'));
      expect(text, contains('обязательны для юридических лиц и индивидуальных предпринимателей'));
      expect(text, contains('Анафилаксия — острая, фатальная, системная реакция гиперчувствительности'));
      expect(text, contains('Транспортабельность — готовность к медицинской транспортировке'));
      expect(text, contains('Нецелесообразность транспортировки'));
      expect(text, contains('Абсолютная нетранспортабельность'));
    });

    test('приложение 6 не смешивает строки тиопентала натрия и кетамина', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_14_app6_mv_sedation',
      );
      final thiopental = protocol.medications!.singleWhere(
        (item) => item.name == 'Тиопентал натрия',
      );
      final ketamine = protocol.medications!.singleWhere(
        (item) => item.name == 'Кетамин',
      );
      expect(thiopental.dose, contains('1–3 мг/кг/ч'));
      expect(thiopental.dose, contains('5 мкг/кг/ч'));
      expect(thiopental.dilution, contains('2,5 %'));
      final sourceText = protocol.steps.join('\\n');
      final thiopentalLine = sourceText.split('\\n').singleWhere((line) => line.contains('ТИОПЕНТАЛ НАТРИЯ'));
      final ketamineLine = sourceText.split('\\n').singleWhere((line) => line.contains('КЕТАМИН —'));
      expect(thiopentalLine, contains('1–3 мг/кг/ч'));
      expect(thiopentalLine, contains('5 мкг/кг/ч'));
      expect(ketamineLine, contains('2,0–12,5 мл/ч'));
      expect(ketamineLine, contains('0,2–3 мг/кг/ч'));
      expect(ketamineLine, isNot(contains('5 мкг/кг/ч')));
      expect(ketamineLine, isNot(contains('1–3 мг/кг/ч')));
      expect(ketamine.concentration, contains('5 % раствор'));
      expect(ketamine.dose, contains('2,0–12,5 мл/ч'));
      expect(ketamine.dose, contains('0,2–3 мг/кг/ч'));
      expect(ketamine.dose, isNot(contains('5 мкг/кг/ч')));
      expect(protocol.warning, contains('в строке ТИОПЕНТАЛА НАТРИЯ'));
    });

    test('приложение 5 явно отмечает несогласованность строки фенобарбитала', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_13_app5_alcohol',
      );
      final phenobarbital = protocol.medications!.singleWhere(
        (item) => item.name == 'Фенобарбитал',
      );
      expect(phenobarbital.dose, contains('1–3 мг/кг/сут'));
      expect(phenobarbital.dose, contains('внутрь'));
      expect(phenobarbital.route, contains('требует официального уточнения'));
      expect(protocol.warning, contains('Не трактовать эту строку'));
    });

    test('приложение 6 сохраняет и предупреждает о единице кетамина из источника', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_14_app6_mv_sedation',
      );
      final ketamine = protocol.medications!.singleWhere(
        (item) => item.name == 'Кетамин',
      );
      expect(protocol.medications!.singleWhere((item) => item.name == 'Тиопентал натрия').dose, contains('до 5 мкг/кг/ч'));
      expect(protocol.warning, contains('в строке ТИОПЕНТАЛА НАТРИЯ'));
      expect(protocol.warning, contains('не исправлена предположением'));
    });

    test('приложение 4 полностью передаёт уровни шкалы RASS', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_12_app4_rass',
      );
      final text = protocol.steps.join('\n');
      for (final item in [
        '+4 — агрессия',
        'физического ущерба медицинским работникам',
        '+3 — выраженная ажитация',
        '+2 — ажитация',
        '+1 — беспокойство',
        '0 — бодрствует, спокоен и внимателен',
        '−1 — сонливость',
        '−2 — лёгкая седация',
        '−3 — умеренная седация',
        '−4 — глубокая седация',
        'открывание глаз',
        '−5 — отсутствие пробуждения',
      ]) {
        expect(text, contains(item));
      }
    });

    test('приложение 1 описывает ключевые поля официальной формы протокола СЛР', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_01_app1_cpr_form',
      );
      final text = protocol.steps.join('\\n');
      for (final field in [
        'дата и время начала реанимации',
        'место проведения и исход реанимации',
        'полное благополучие',
        'общественное место',
        'напряжённом пневмотораксе',
        'кем они выявлены',
        'электроимпульсной терапии',
        'эффективность мероприятий',
        'баллы по шкале комы Глазго',
        'СОПУТСТВУЮЩИЕ ПРИЗНАКИ',
        'параметры ИВЛ',
        'внутрикостный доступ',
        'до 35-й минуты',
        'ФЖ/ЖТ',
        'амиодарон',
        'катетеризация мочевого пузыря',
        'время восстановления',
        'констатации смерти',
      ]) {
        expect(text, contains(field));
      }
      expect(protocol.warning, contains('не её факсимильная копия'));
    });

    test('глава 2 охватывает оценку ABCDE, исследования и мониторинг по пунктам 4–9', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_02_abcde',
      );
      final text = protocol.steps.join('\n');
      for (final point in ['п. 4', 'п. 5.1', 'п. 5.2', 'п. 5.3', 'п. 5.4',
        'п. 5.5', 'п. 6', 'п. 7', 'п. 8', 'п. 9']) {
        expect(text, contains(point));
      }
      for (final stage in ['A — ДЫХАТЕЛЬНЫЕ ПУТИ', 'B — ДЫХАНИЕ',
        'C — КРОВООБРАЩЕНИЕ', 'D — СОЗНАНИЕ', 'E — ПОЛНЫЙ ОСМОТР']) {
        expect(text, contains(stage));
      }
      expect(text, contains('Снимите зубные протезы.'));
      expect(text, contains('ниже 3,5 ммоль/л'));
      expect(text, contains('среднее АД ниже 60 мм рт. ст.'));
      expect(text, contains('неотложной антиаритмической терапии'));
      expect(text, contains('Суточный диурез'));
      expect(text, contains('Набухание яремных вен свидетельствует в пользу ТЭЛА'));
      expect(text, contains('спадение яремных вен — в пользу сепсиса'));
      expect(text, contains('консультация врача-невролога'));
      expect(text, contains('врача-нейрохирурга'));
      expect(text, contains('при поступлении — SAPS или SAPS II'));
      expect(text, contains('к концу первых суток и далее ежедневно — APACHE II'));
    });

    test('глава 4 охватывает показания, ведение на ИВЛ, экстубацию и деканюляцию', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_04_mv',
      );
      final text = protocol.steps.join('\n');
      for (final point in ['п. 40', 'п. 41', 'п. 42', 'п. 43–45', 'п. 46',
        'п. 47', 'п. 48', 'п. 49', 'п. 50', 'п. 51']) {
        expect(text, contains(point));
      }
      expect(text, contains('PaO₂ < 60 мм рт. ст.'));
      expect(text, contains('PaCO₂ > 55 мм рт. ст.'));
      expect(text, contains('PEEP = 5 см вод. ст.'));
      expect(text, contains('Ppeak'));
      expect(text, contains('Pplat'));
      expect(text, contains('ETCO₂'));
      expect(text, contains('TOF'));
      expect(text, contains('RSBI'));
      expect(text, contains('обменные катетеры'));
      expect(text, contains('Не поить и не кормить'));
      expect(text, contains('восстановлено адекватное глотание'));
      expect(text, contains('тест на утечку'));
      expect(text, contains('ГИДРОКОРТИЗОН — в эквиваленте 100 мг'));
      expect(text, isNot(contains('ГИДРОКОРТИЗОН — 100 мг в/в')));
      expect(text, contains('не менее суток'));
      expect(text, contains('при открытом отверстии вакуум-контроля'));
      expect(text, contains('2 % концентрация хлоргексидина'));
      expect(text, contains('контаминированных госпитальной флорой'));
      expect(text, contains('методикам Сигли'));
      expect(text, contains('или Григза'));
      expect(text, contains('фибробронхоскопа'));
      expect(protocol.medications, hasLength(2));
    });

    test('глава 2 содержит назначения при гипогликемии у пациента с алкоголизмом', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_02_abcde',
      );
      expect(protocol.medications, hasLength(2));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Глюкоза 40 %').dose,
        '40–60 мл.',
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Тиамин (витамин B1)').restrictions,
        contains('предварительно до введения глюкозы'),
      );
    });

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
      expect(protocol.steps.join('\n'), contains('КАЛЬЦИЯ ГЛЮКОНАТ 10%'));
    });

    test('глава 4 содержит назначения глюкокортикоидов при отёке дыхательных путей', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_04_mv',
      );
      expect(protocol.medications, hasLength(2));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Метилпреднизолон').dose,
        contains('40 мг'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Гидрокортизон').repetition,
        contains('не менее 12 часов'),
      );
    });

    test('глава 5 содержит назначения для делирия, сна и алкогольной абстиненции', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_05_sedation',
      );
      expect(protocol.medications, hasLength(8));
      expect(protocol.medications.map((item) => item.name), containsAll([
        'Галоперидол',
        'Хлорпротиксен',
        'Зопиклон',
        'Мелатонин',
        'Тиамин (витамин B1)',
        'Пиридоксин (витамин B6)',
        'Цианокобаламин (витамин B12)',
        'Кетамин',
      ]));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Галоперидол').concentration,
        contains('0,5 % раствор'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Галоперидол').restrictions,
        contains('удлинении QT более чем на 25 %'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Кетамин').dose,
        '0,2–1 мг/кг/ч.',
      );
    });

    test('глава 6 содержит отдельные карточки лечения анафилаксии', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_06_anaphylaxis',
      );
      expect(protocol.medications, hasLength(10));
      expect(protocol.medications.map((item) => item.name), containsAll([
        'Эпинефрин (адреналин)',
        'Норэпинефрин (норадреналин)',
        'Допамин',
        'Преднизолон',
        'Метилпреднизолон',
        'Дексаметазон',
        'Хлоропирамин',
        'Клемастин',
        'Сальбутамол',
        'Фенотерол',
      ]));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Эпинефрин (адреналин)').repetition,
        contains('не ранее чем через 5 минут'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Допамин').restrictions,
        contains('Единицу измерения в первоисточнике необходимо отдельно проверить'),
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Хлоропирамин').restrictions,
        contains('только после стабилизации гемодинамики'),
      );
    });

    test('глава 8 содержит препараты быстрой последовательной индукции', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_08_airway',
      );
      expect(protocol.medications, hasLength(6));
      expect(protocol.medications.map((item) => item.name), containsAll([
        'Пропофол',
        'Тиопентал натрия',
        'Мидазолам',
        'Кетамин',
        'Фентанил',
        'Суксаметоний',
      ]));
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Суксаметоний').dose,
        '1,5 мг/кг.',
      );
      expect(
        protocol.medications.firstWhere((item) => item.name == 'Суксаметоний').restrictions,
        contains('риск гиперкалиемии'),
      );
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
        contains('5 % раствор'),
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

    test('приложение 2 сохраняет обе ветви схемы базовой СЛР', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_02_app2_basic_cpr',
      );
      final text = protocol.steps.join('\n');
      expect(text, contains('ЕСЛИ ПРИЗНАКИ ЖИЗНИ ЕСТЬ'));
      expect(text, contains('алгоритм ABCDE'));
      expect(text, contains('ЕСЛИ ПРИЗНАКОВ ЖИЗНИ НЕТ'));
      expect(text, contains('дефибрилляцию, если имеются медицинские показания'));
    });

    test('приложение 7 отражает последовательность и условие повторения эпинефрина', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_15_app7_anaphylaxis_alg',
      );
      expect(protocol.steps, hasLength(4));
      expect(protocol.steps[0], contains('алгоритму CAB'));
      expect(protocol.steps[1], contains('каждые 5 мин, если нет улучшения'));
      expect(protocol.steps[1], contains('только опытными специалистами'));
      expect(protocol.steps[0], contains('\n\n'));
      final text = protocol.steps.join('\\n');
      expect(text, contains('6 мес – 6 лет — хлоропирамин 5–10 мг'));
      expect(text, contains('детям старше 1 года до 6 лет по тексту п. 68 также допускается клемастин 25 мкг/кг/сут'));
      expect(text, contains('1–6 мес — хлоропирамин 5 мг'));
      expect(text, contains('клемастина в п. 68 текстовой части'));
      expect(protocol.warning, contains('только у детей старше 1 года'));
      expect(protocol.warning, contains('Для детей младше 1 года дозу клемастина не переносить'));
    });

    test('глава 8 содержит клинические разделы по оценке и обеспечению дыхательных путей', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_08_airway',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.title, contains('п. 83–93'));
      expect(text, contains('шкале «Москва-TD»'));
      expect(text, contains('ригидной бронхоскопии'));
      expect(text, contains('чаще правого легкого'));
      expect(text, contains('клапанном механизме обструкции'));
      expect(text, contains('альвеолярной эмфиземы и пневмоторакса'));
      expect(text, contains('гнойного эндобронхита, пневмонии или других осложнений'));
      expect(text, contains('проводится их лечение'));
      expect(text, contains('трахеостомия при сохраненном сознании'));
      expect(text, contains('15 мм рт. ст.'));
      expect(text, contains('миорелаксантами для предотвращения кашля при вскрытии трахеи'));
      expect(text, contains('менее травматична и сопровождается меньшим количеством осложнений'));
      expect(text, contains('методике Сигли (серия дилататоров) или Григза'));
      expect(text, contains('дилатационный зажим Ховарда—Келли'));
      expect(text, contains('деканюляцию'));
      expect(text, contains('наблюдать за состоянием пациента не менее суток, затем выполнить деканюляцию'));
      expect(text, contains('фонационным клапаном или фенестрацией'));
      expect(protocol.warning, contains('п. 93 главы 8'));
      expect(protocol.warning, contains('П. 51 главы 4'));
    });

    test('приложение 8 содержит все четыре плана графического алгоритма трудной интубации', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_16_app8_difficult_intubation',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.category, 'Приложение 8');
      expect(protocol.steps, hasLength(4));
      expect(text, contains('ПЛАН A'));
      expect(text, contains('ПЛАН B'));
      expect(text, contains('ПЛАН C'));
      expect(text, contains('ПЛАН D'));
      expect(text, contains('3 + 1 попытки'));
      expect(text, contains('максимум 3 попытки'));
      expect(text, contains('технику «в четыре руки»'));
      expect(text, contains('капнографически'));
      expect(text, contains('хирургическую коникотомию'));
    });

    test('приложение 4 содержит точные словесные уровни шкалы RASS', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_12_app4_rass',
      );
      final text = protocol.steps.join('\n');
      expect(text, contains('+4 — агрессия'));
      expect(text, contains('удаляет катетеры, зонды, дренажи и трубки'));
      expect(text, contains('не закрывает глаза в течение более 10 секунд'));
      expect(text, contains('нет реакции ни на голос, ни на физическую стимуляцию'));
      expect(text, isNot(contains('оптимальный целевой диапазон')));
    });

    test('глава 7 охватывает все пункты транспортировки 73–82', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_07_transport',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.steps, hasLength(11));
      for (final point in ['п. 73', 'п. 74', 'п. 75', 'п. 76', 'п. 77',
        'п. 78', 'п. 79', 'п. 80', 'п. 81', 'п. 82']) {
        expect(text, contains(point));
      }
      expect(text, contains('непрерывность медицинских вмешательств'));
      expect(text, contains('комплектность лечебного и диагностического оснащения'));
      expect(text, contains('ДЕЙСТВИЯ ПРИ СМЕРТИ В ПУТИ'));
      expect(text, contains('транспортных и дорожных условий'));
      expect(text, contains('врачебный консилиум'));
      expect(text, contains('Иные лица в реанимобиль не допускаются'));
      expect(text, contains('более 80 %'));
      expect(text, contains('высокие нарастающие дозы инотропной поддержки двумя и более лекарственными средствами'));
      expect(text, contains('умершего доставляют'));
    });

    test('глава 5 охватывает ключевые положения всех пунктов 52–63', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_05_sedation',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.steps, hasLength(11));
      for (final point in ['п. 52', 'п. 53', 'п. 54', 'п. 55', 'п. 56',
        'п. 57', 'п. 58', 'п. 59', 'п. 60', 'п. 61', 'п. 62', 'п. 63']) {
        expect(text, contains(point));
      }
      expect(text, contains('непреднамеренно углубилась'));
      expect(text, contains('помогать ориентироваться во времени, месте'));
      expect(text, contains('пациенту и его семье — причины и симптомы делирия и их обратимость'));
      expect(text, contains('20–60 мл/кг/сут'));
      expect(text, contains('снижать скорость инфузии на 10 % каждые 12–24 ч'));
    });

    test('глава 6 охватывает ключевые действия и последующее наблюдение по пунктам 64–72', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_06_anaphylaxis',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.steps, hasLength(10));
      for (final point in ['п. 64', 'п. 65', 'п. 66', 'п. 67', 'п. 68',
        'п. 69', 'п. 70', 'п. 71', 'п. 72']) {
        expect(text, contains(point));
      }
      expect(text, contains('только при отсутствии эффекта от внутримышечного введения'));
      expect(text, contains('каждые 2–5 мин'));
      expect(text, contains('не менее 24 ч'));
      expect(text, contains('15–120 мин'));
      expect(text, contains('T78.0'));
      expect(text, contains('T80.5'));
      expect(text, contains('T88.6'));
      expect(text, contains('свистящие хрипы, бронхоспазм, стридор, гипоксия'));
      expect(text, contains('коллапс, недержание мочи'));
    });

    test('глава 3 охватывает СЛР и постреанимационный период по пунктам 10–39', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_03_cpr',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.steps, hasLength(25));
      for (final point in ['п. 16', 'п. 17', 'п. 18', 'п. 19', 'п. 20',
        'п. 21', 'п. 22', 'п. 23', 'п. 24', 'п. 25', 'п. 26', 'п. 27',
        'п. 28', 'п. 29', 'п. 30', 'п. 31', 'п. 32', 'п. 33', 'п. 34',
        'п. 35', 'п. 36', 'п. 37', 'п. 38', 'п. 39']) {
        expect(text, contains(point));
      }
      expect(text, contains('ETCO2 > 10 мм рт. ст.'));
      expect(text, contains('центральных вен'));
      expect(text, contains('32–36 °C'));
      expect(text, contains('не менее 24 ч'));
      expect(text, contains('БЕЗОПАСНОСТЬ ПЕРЕД НАЧАЛОМ СЛР'));
      expect(text, contains('проверить реакцию на звук'));
      expect(text, contains('MILS'));
      expect(text, contains('минимальной амплитудой'));
      expect(text, contains('вижу, слышу, ощущаю'));
      expect(text, contains('контактный гель'));
      expect(text, contains('монофазного дефибриллятора энергия разряда всегда 360 Дж'));
      expect(text, contains('гипокалиемию, гипокальциемию'));
      expect(text, contains('двусторонний торакоцентез'));
      expect(text, contains('дыхательные шумы выслушиваются с обеих сторон'));
      expect(text, contains('в том числе при утоплении'));
      expect(text, contains('экстренную коронарографию'));
      expect(text, contains('УЗИ во время СЛР может помочь выявить потенциально обратимые причины'));
      expect(text, contains('без прерывания СЛР'));
      expect(text, contains('не являются патогномоничными'));
      expect(text, contains('Гипоксемия, гипокапния и гиперкапния'));
      expect(text, contains('Ранняя ЧКВ в сочетании с умеренной управляемой гипотермией'));
      expect(text, contains('в первые 48 ч после остановки сердца'));
    });

    test('приложение 3 сохраняет развилки расширенной СЛР и отмечает расхождение источника', () {
      final protocol = order99.protocols.singleWhere(
        (item) => item.id == 'order99_03_app3_advanced_cpr',
      );
      final text = protocol.steps.join('\n');
      expect(protocol.steps, hasLength(6));
      expect(text, contains('Шаг 1'));
      expect(text, contains('Шаг 12'));
      expect(text, contains('АСИСТОЛИЯ / ЭАБП'));
      expect(text, contains('амиодарон'));
      expect(text, contains('расхождение первоисточника'));
      expect(protocol.warning, contains('различается момент первого введения эпинефрина'));
    });
  });
}

class ScaleOption {
  final String label;
  final int points;
  const ScaleOption(this.label, this.points);
}

class ScaleCriterion {
  final String title;
  final List<ScaleOption> options;
  final bool isSingleChoice;
  const ScaleCriterion({
    required this.title,
    required this.options,
    this.isSingleChoice = false,
  });
}

class ScaleResultRule {
  final int minScore;
  final int maxScore;
  final String interpretation;
  final String tactics;
  final bool isCritical;
  const ScaleResultRule({
    required this.minScore,
    required this.maxScore,
    required this.interpretation,
    required this.tactics,
    this.isCritical = false,
  });
}

class MedicalScale {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final List<ScaleCriterion> criteria;
  final List<ScaleResultRule> rules;

  const MedicalScale({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.criteria,
    required this.rules,
  });
}

class MedicalTableInfo {
  final String id;
  final String title;
  final String subtitle;
  final List<String> headers;
  final List<List<String>> rows;
  final String note;

  const MedicalTableInfo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.headers,
    required this.rows,
    this.note = '',
  });
}

const List<MedicalScale> allMedicalScales = [
    MedicalScale(
    id: 'apgar_score',
    title: 'Шкала Апгар (Новорожденные)',
    subtitle: 'Оценка состояния новорожденного на 1-й и 5-й минуте жизни',
    category: 'Акушерство и неонатология',
    criteria: [
      ScaleCriterion(
        title: 'A — Окраска кожных покровов (Appearance)',
        isSingleChoice: true,
        options: [
          ScaleOption('Розовая окраска всего тела и конечностей (2)', 2),
          ScaleOption('Туловище розовое, конечности синюшные — акроцианоз (1)', 1),
          ScaleOption('Бледность или генерализованный цианоз (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'P — Частота сердечных сокращений (Pulse)',
        isSingleChoice: true,
        options: [
          ScaleOption('ЧСС ≥ 100 уд/мин (2)', 2),
          ScaleOption('ЧСС < 100 уд/мин (1)', 1),
          ScaleOption('Сердцебиение отсутствует (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'G — Рефлекторная возбудимость на раздражение (Grimace)',
        isSingleChoice: true,
        options: [
          ScaleOption('Громкий крик, кашель, чихание, активная реакция (2)', 2),
          ScaleOption('Гримаса, слабое движение (1)', 1),
          ScaleOption('Реакция отсутствует (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'A — Мышечный тонус (Activity)',
        isSingleChoice: true,
        options: [
          ScaleOption('Активные движения, конечности согнуты (2)', 2),
          ScaleOption('Некоторое сгибание конечностей, сниженный тонус (1)', 1),
          ScaleOption('Атония, конечности свисают (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'R — Дыхание (Respiration)',
        isSingleChoice: true,
        options: [
          ScaleOption('Нормальное, громкий крик (2)', 2),
          ScaleOption('Неритмичное, поверхностное, брадипноэ, слабый крик (1)', 1),
          ScaleOption('Отсутствует (апноэ) (0)', 0),
        ],
      ),
    ],
    rules: [
      ScaleResultRule(
        minScore: 8,
        maxScore: 10,
        interpretation: '8–10 баллов — Удовлетворительное состояние (норма)',
        tactics: 'Обсушить, согреть, контакт «кожа к коже» с матерью, отсроченное пережатие пуповины (1–3 мин).',
      ),
      ScaleResultRule(
        minScore: 4,
        maxScore: 7,
        interpretation: '4–7 баллов — Умеренная (легкая/средняя) асфиксия',
        tactics: 'Санация ВДП (рот -> нос), согревание, тактильная стимуляция; при ЧСС < 100 уд/мин или неэффективном дыхании — ИВЛ мешком Амбу 40–60/мин (Постановление № 99).',
        isCritical: true,
      ),
      ScaleResultRule(
        minScore: 0,
        maxScore: 3,
        interpretation: '0–3 балла — ТЯЖЕЛАЯ АСФИКСИЯ НОВОРОЖДЕННОГО',
        tactics: 'КРИТИЧНО! Немедленная реанимация («Золотая минута»): ИВЛ маской/ЭТТ 100% О2; при ЧСС < 60 уд/мин через 30 сек ИВЛ — непрямой массаж сердца 3:1 (120 событий/мин) и Эпинефрин 0,01–0,03 мг/кг в вену пуповины (Постановление № 99).',
        isCritical: true,
      ),
    ],
  ),
  MedicalScale(
    id: 'killip_mi',
    title: 'Классификация по Killip (ОИМ)',
    subtitle: 'Оценка тяжести острой сердечной недостаточности при инфаркте миокарда',
    category: 'Кардиология • ОИМ',
    criteria: [
      ScaleCriterion(
        title: 'Клинические признаки застоя в легких и перфузии',
        isSingleChoice: true,
        options: [
          ScaleOption('Killip I: признаки СН отсутствуют (нет хрипов в легких и III тона) (1)', 1),
          ScaleOption('Killip II: умеренная СН (влажные хрипы < 50% легочных полей, III тон — ритм галопа, набухание шейных вен) (2)', 2),
          ScaleOption('Killip III: тяжелая СН — альвеолярный отек легких (влажные хрипы > 50% поверхности легких) (3)', 3),
          ScaleOption('Killip IV: кардиогенный шок (САД < 90 мм рт. ст., олигурия, холодная влажная кожа, цианоз, заторможенность) (4)', 4),
        ],
      ),
    ],
    rules: [
      ScaleResultRule(
        minScore: 1,
        maxScore: 1,
        interpretation: 'Класс I по Killip — Нет признаков СН (летальность ~6%)',
        tactics: 'Стандартная терапия ОИМ (Постановление № 44), диуретики и инотропы не требуются.',
      ),
      ScaleResultRule(
        minScore: 2,
        maxScore: 2,
        interpretation: 'Класс II по Killip — Умеренная ОСН (летальность ~17%)',
        tactics: 'О2 при SpO2 < 90%, петлевые диуретики (фуросемид 20–40 мг в/в), нитроглицерин при САД > 110 мм рт. ст. (Постановление № 44 / № 46).',
      ),
      ScaleResultRule(
        minScore: 3,
        maxScore: 3,
        interpretation: 'Класс III по Killip — Альвеолярный отек легких (летальность ~38%)',
        tactics: 'КРИТИЧНО! Положение полусидя, О2 100% / НИВЛ (ИВЛ при ОДН III), нитроглицерин в/в (при САД > 100), фуросемид 40–80 мг в/в, морфин дробно, доставка в ОИТАР.',
        isCritical: true,
      ),
      ScaleResultRule(
        minScore: 4,
        maxScore: 4,
        interpretation: 'Класс IV по Killip — Кардиогенный шок (летальность > 60–80%)',
        tactics: 'КРИТИЧЕСКОЕ СОСТОЯНИЕ! Вазопрессорная и инотропная поддержка: Норэпинефрин 0,1–0,3 мкг/кг/мин + Добутамин в/в через инфузомат, О2 100%, экстренная доставка в центр с ЧКВ / ОИТАР.',
        isCritical: true,
      ),
    ],
  ),
  MedicalScale(
    id: 'gcs_adult',
    title: 'Глазго (Взрослые)',
    subtitle: 'Оценка степени нарушения сознания и комы',
    category: 'Неврология / Реанимация',
    criteria: [
      ScaleCriterion(
        title: 'Открывание глаз (E)',
        isSingleChoice: true,
        options: [
          ScaleOption('Спонтанное (4)', 4),
          ScaleOption('На обращенную речь (3)', 3),
          ScaleOption('На болевое раздражение (2)', 2),
          ScaleOption('Отсутствует (1)', 1),
        ],
      ),
      ScaleCriterion(
        title: 'Речевая реакция (V)',
        isSingleChoice: true,
        options: [
          ScaleOption('Ориентирован, правильный ответ (5)', 5),
          ScaleOption('Спутанная речь (4)', 4),
          ScaleOption('Отдельные непонятные слова (3)', 3),
          ScaleOption('Нечленораздельные звуки (2)', 2),
          ScaleOption('Отсутствует (1)', 1),
        ],
      ),
      ScaleCriterion(
        title: 'Двигательная реакция (M)',
        isSingleChoice: true,
        options: [
          ScaleOption('Выполняет команды (6)', 6),
          ScaleOption('Локализует боль (5)', 5),
          ScaleOption('Отдергивает конечность на боль (4)', 4),
          ScaleOption('Патологическое сгибание (3)', 3),
          ScaleOption('Патологическое разгибание (2)', 2),
          ScaleOption('Отсутствует (1)', 1),
        ],
      ),
    ],
    rules: [
      ScaleResultRule(minScore: 15, maxScore: 15, interpretation: '15 баллов — Ясное сознание', tactics: 'Наблюдение по основному заболеванию.'),
      ScaleResultRule(minScore: 13, maxScore: 14, interpretation: '13–14 баллов — Умеренное оглушение', tactics: 'Контроль в динамике, исключить ЧМТ/ОНМК.'),
      ScaleResultRule(minScore: 11, maxScore: 12, interpretation: '11–12 баллов — Глубокое оглушение', tactics: 'Оксигенотерапия, венозный доступ, госпитализация.'),
      ScaleResultRule(minScore: 9, maxScore: 10, interpretation: '9–10 баллов — Сопор', tactics: 'Положение на боку, готовность к интубации, ОИТАР.'),
      ScaleResultRule(minScore: 3, maxScore: 8, interpretation: '≤ 8 баллов — Кома (3 — атоническая)', tactics: 'КРИТИЧНО! Интубация трахеи для защиты ВДП и ИВЛ (Постановление № 99).', isCritical: true),
    ],
  ),
    MedicalScale(
    id: 'four_score',
    title: 'Шкала FOUR (комы и пациенты на ИВЛ)',
    subtitle: 'Full Outline of UnResponsiveness — оценка комы без учета речи, стволовые рефлексы и дыхание',
    category: 'Неврология / Реанимация',
    criteria: [
      ScaleCriterion(
        title: 'E — Глазные реакции (Eye response)',
        isSingleChoice: true,
        options: [
          ScaleOption('Глаза открыты, слежение или моргание по команде (4)', 4),
          ScaleOption('Глаза открыты, но нет слежения (3)', 3),
          ScaleOption('Глаза закрыты, но открываются на громкий звук (2)', 2),
          ScaleOption('Глаза закрыты, но открываются на болевой раздражитель (1)', 1),
          ScaleOption('Глаза остаются закрытыми даже на боль (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'M — Двигательные реакции (Motor response)',
        isSingleChoice: true,
        options: [
          ScaleOption('Выполняет команды: большой палец вверх, кулак, знак «мир» (4)', 4),
          ScaleOption('Локализует боль (3)', 3),
          ScaleOption('Сгибательный ответ на боль — декортикация (2)', 2),
          ScaleOption('Разгибательный ответ на боль — децеребрация (1)', 1),
          ScaleOption('Нет ответа на боль или генерализованный миоклонический эпистатус (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'B — Стволовые рефлексы (Brainstem reflexes)',
        isSingleChoice: true,
        options: [
          ScaleOption('Зрачковый и роговичный рефлексы сохранены (4)', 4),
          ScaleOption('Один зрачок расширен и не реагирует на свет (3)', 3),
          ScaleOption('Зрачковый ИЛИ роговичный рефлекс отсутствует (2)', 2),
          ScaleOption('Зрачковый И роговичный рефлексы отсутствуют (1)', 1),
          ScaleOption('Отсутствуют зрачковый, роговичный И кашлевой рефлексы (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'R — Дыхательный паттерн (Respiration)',
        isSingleChoice: true,
        options: [
          ScaleOption('Не интубирован, регулярное дыхание (4)', 4),
          ScaleOption('Не интубирован, дыхание Чейна–Стокса (3)', 3),
          ScaleOption('Не интубирован, нерегулярное (атактическое) дыхание (2)', 2),
          ScaleOption('На ИВЛ, дышит с частотой выше аппаратной / триггирует ИВЛ (1)', 1),
          ScaleOption('На ИВЛ, дышит строго с частотой аппарата или полное апноэ (0)', 0),
        ],
      ),
    ],
    rules: [
      ScaleResultRule(
        minScore: 16,
        maxScore: 16,
        interpretation: '16 баллов — Ясное сознание',
        tactics: 'Наблюдение по основному заболеванию.',
      ),
      ScaleResultRule(
        minScore: 13,
        maxScore: 15,
        interpretation: '13–15 баллов — Умеренное оглушение',
        tactics: 'Контроль витальных функций и неврологического статуса в динамике, глюкометрия.',
      ),
      ScaleResultRule(
        minScore: 9,
        maxScore: 12,
        interpretation: '9–12 баллов — Глубокое оглушение / Сопор',
        tactics: 'Устойчивое боковое положение (если нет травмы шеи), О2, венозный доступ, готовность к интубации, ОИТАР.',
      ),
      ScaleResultRule(
        minScore: 1,
        maxScore: 8,
        interpretation: '1–8 баллов — Кома (угнетение стволовых и/или дыхательных функций)',
        tactics: 'КРИТИЧНО! Интубация трахеи для защиты ВДП и перевод на ИВЛ, стабилизация гемодинамики, экстренная доставка в ОИТАР (Постановление № 99).',
        isCritical: true,
      ),
      ScaleResultRule(
        minScore: 0,
        maxScore: 0,
        interpretation: '0 баллов — ЗАПРЕДЕЛЬНАЯ (АТОНИЧЕСКАЯ) КОМА',
        tactics: 'КРИТИЧЕСКОЕ СОСТОЯНИЕ! Полное отсутствие стволовых рефлексов и спонтанного дыхания (необходимо исключение смерти мозга в условиях ОИТАР).',
        isCritical: true,
      ),
    ],
  ),

  MedicalScale(
    id: 'gcs_child',
    title: 'Глазго (Дети до 4 лет)',
    subtitle: 'Педиатрическая шкала оценки сознания и комы',
    category: 'Педиатрия / Реанимация',
    criteria: [
      ScaleCriterion(
        title: 'Открывание глаз (E)',
        isSingleChoice: true,
        options: [
          ScaleOption('Спонтанное (4)', 4),
          ScaleOption('На голос / обращение (3)', 3),
          ScaleOption('На болевой раздражитель (2)', 2),
          ScaleOption('Отсутствует (1)', 1),
        ],
      ),
      ScaleCriterion(
        title: 'Речевая реакция / лепет (V)',
        isSingleChoice: true,
        options: [
          ScaleOption('Гулит, лепечет, слова по возрасту (5)', 5),
          ScaleOption('Раздражительный крик, успокаивается (4)', 4),
          ScaleOption('Плач / крик только на боль (3)', 3),
          ScaleOption('Стонет на боль (2)', 2),
          ScaleOption('Отсутствует (1)', 1),
        ],
      ),
      ScaleCriterion(
        title: 'Двигательная реакция (M)',
        isSingleChoice: true,
        options: [
          ScaleOption('Спонтанные движения (6)', 6),
          ScaleOption('Локализует боль (5)', 5),
          ScaleOption('Отдергивает на боль (4)', 4),
          ScaleOption('Патологическое сгибание (3)', 3),
          ScaleOption('Патологическое разгибание (2)', 2),
          ScaleOption('Отсутствует (1)', 1),
        ],
      ),
    ],
    rules: [
      ScaleResultRule(minScore: 15, maxScore: 15, interpretation: '15 баллов — Ясное сознание', tactics: 'Возрастная норма.'),
      ScaleResultRule(minScore: 11, maxScore: 14, interpretation: '11–14 баллов — Оглушение', tactics: 'Контроль гликемии, SpO2, АД, исключить нейроинфекцию/ЧМТ.'),
      ScaleResultRule(minScore: 9, maxScore: 10, interpretation: '9–10 баллов — Сопор', tactics: 'Проходимость ВДП, венозный доступ, ОИТАР.'),
      ScaleResultRule(minScore: 3, maxScore: 8, interpretation: '≤ 8 баллов — Кома у ребенка', tactics: 'КРИТИЧНО! Интубация трахеи, ИВЛ, в/в или в/к доступ, ОИТАР.', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'geneva',
    title: 'GENEVA (пересмотренная)',
    subtitle: 'Оценка клинической вероятности развития ТЭЛА',
    category: 'Кардиология / Ангиология',
    criteria: [
      ScaleCriterion(title: 'Возраст > 65 лет', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'ТГВ или ТЭЛА в анамнезе', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'Операция или перелом нижних конечностей < 1 мес', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'Активная онкология (или ремиссия < 1 года)', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'Односторонняя боль в нижней конечности', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'Кровохарканье', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'ЧСС 75–94 уд/мин', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'ЧСС ≥ 95 уд/мин', options: [ScaleOption('+5 баллов', 5)]),
      ScaleCriterion(title: 'Боль при пальпации глубоких вен и отек голени', options: [ScaleOption('+4 балла', 4)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 3, interpretation: '0–3 балла — Низкая вероятность ТЭЛА (~8%)', tactics: 'Определение D-димера в стационаре (Постановление № 38).'),
      ScaleResultRule(minScore: 4, maxScore: 10, interpretation: '4–10 баллов — Средняя вероятность ТЭЛА (~28%)', tactics: 'О2 при SpO2 < 90%, ЭКГ, госпитализация для КТ-ангиопульмонографии.'),
      ScaleResultRule(minScore: 11, maxScore: 30, interpretation: '≥ 11 баллов — Высокая вероятность ТЭЛА (~74%)', tactics: 'ВЫСОКИЙ РИСК ТЭЛА! Гепарин 80 ЕД/кг в/в болюсно, экстренная госпитализация (Постановление № 38).', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'pesi',
    title: 'PESI (упрощенная sPESI)',
    subtitle: 'Оценка прогноза 30-дневного летального исхода при ТЭЛА',
    category: 'Кардиология / Ангиология',
    criteria: [
      ScaleCriterion(title: 'Возраст > 80 лет', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'Онкологическое заболевание в анамнезе', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'Хроническая сердечная недостаточность или ХОБЛ', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'ЧСС ≥ 110 уд/мин', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'Систолическое АД < 100 мм рт. ст.', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'Сатурация SpO2 < 90%', options: [ScaleOption('+1 балл', 1)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 0, interpretation: '0 баллов — Низкий риск 30-дневной летальности (~1,0%)', tactics: 'Госпитализация в профильное отделение, антикоагулянты (Постановление № 38).'),
      ScaleResultRule(minScore: 1, maxScore: 6, interpretation: '≥ 1 балла — Высокий риск 30-дневной летальности (~10,9%)', tactics: 'ВЫСОКИЙ РИСК! Госпитализация в ОИТАР, антикоагулянты / реперфузия при шоке.', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'sgarbossa',
    title: 'Критерии Сгарбоссы (модиф. Смит)',
    subtitle: 'Диагностика острого ИМ при полной БЛНПГ или ЭКС-ритме',
    category: 'Кардиология • ЭКГ',
    criteria: [
      ScaleCriterion(title: 'Конкордантная элевация ST ≥ 1 мм в отведениях с положительным QRS', options: [ScaleOption('+5 баллов', 5)]),
      ScaleCriterion(title: 'Конкордантная депрессия ST ≥ 1 мм в отведениях V1, V2 или V3', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'Дискордантная элевация ST ≥ 5 мм (или отношение ST/S ≤ -0,25 по Смиту)', options: [ScaleOption('+2 балла', 2)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 1, interpretation: '0–1 балл — Критерии отрицательные', tactics: 'Оценить клинику, динамику ЭКГ и тропонины в стационаре.'),
      ScaleResultRule(minScore: 2, maxScore: 2, interpretation: '2 балла — Пограничный результат', tactics: 'При отношении ST/S ≤ -0,25 расценивать как эквивалент STEMI.'),
      ScaleResultRule(minScore: 3, maxScore: 10, interpretation: '≥ 3 баллов — ОСТРЫЙ ИНФАРКТ МИОКАРДА', tactics: 'ЭКВИВАЛЕНТ STEMI! Вести как ОКС с подъемом ST: ДААТ, гепарин, экстренная доставка на первичное ЧКВ (Постановление № 44).', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'grace',
    title: 'GRACE (ориентировочный расчет)',
    subtitle: 'Оценка риска летальности у больных с ОКС без подъема ST',
    category: 'Кардиология • ОКС',
    criteria: [
      ScaleCriterion(
        title: 'Возраст',
        isSingleChoice: true,
        options: [
          ScaleOption('< 40 лет (0)', 0),
          ScaleOption('40–49 лет (18)', 18),
          ScaleOption('50–59 лет (36)', 36),
          ScaleOption('60–69 лет (55)', 55),
          ScaleOption('70–79 лет (73)', 73),
          ScaleOption('≥ 80 лет (91)', 91),
        ],
      ),
      ScaleCriterion(
        title: 'ЧСС (уд/мин)',
        isSingleChoice: true,
        options: [
          ScaleOption('< 70 (0)', 0),
          ScaleOption('70–89 (7)', 7),
          ScaleOption('90–109 (13)', 13),
          ScaleOption('110–149 (23)', 23),
          ScaleOption('150–199 (36)', 36),
          ScaleOption('≥ 200 (46)', 46),
        ],
      ),
      ScaleCriterion(
        title: 'Систолическое АД (мм рт. ст.)',
        isSingleChoice: true,
        options: [
          ScaleOption('< 80 (63)', 63),
          ScaleOption('80–99 (58)', 58),
          ScaleOption('100–119 (47)', 47),
          ScaleOption('120–139 (37)', 37),
          ScaleOption('140–159 (26)', 26),
          ScaleOption('160–199 (11)', 11),
          ScaleOption('≥ 200 (0)', 0),
        ],
      ),
      ScaleCriterion(
        title: 'Класс ОСН по Killip',
        isSingleChoice: true,
        options: [
          ScaleOption('Killip I — нет признаков СН (0)', 0),
          ScaleOption('Killip II — хрипы < 50% легких / III тон (21)', 21),
          ScaleOption('Killip III — отек легких (43)', 43),
          ScaleOption('Killip IV — кардиогенный шок (64)', 64),
        ],
      ),
      ScaleCriterion(title: 'Остановка сердца при поступлении', options: [ScaleOption('+43 балла', 43)]),
      ScaleCriterion(title: 'Девиация (депрессия/подъем) сегмента ST на ЭКГ', options: [ScaleOption('+30 баллов', 30)]),
      ScaleCriterion(title: 'Повышение кардиоспецифических ферментов (тропонин)', options: [ScaleOption('+15 баллов', 15)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 108, interpretation: '≤ 108 баллов — Низкий риск (< 1% госпитальной летальности)', tactics: 'Стандартная терапия ОКСбпST (Постановление № 12), госпитализация в кардиологию.'),
      ScaleResultRule(minScore: 109, maxScore: 140, interpretation: '109–140 баллов — Промежуточный риск (1–3%)', tactics: 'Инвазивная стратегия (КГР) в течение 24–72 часов, госпитализация в БИТ/ОИТАР.'),
      ScaleResultRule(minScore: 141, maxScore: 400, interpretation: '> 140 баллов — ВЫСОКИЙ РИСК (> 3% летальности)', tactics: 'ВЫСОКИЙ РИСК ОКСбпST! Экстренная доставка в центр с ЧКВ (инвазивная тактика < 24 ч, при нестабильности < 2 ч) по Постановлению № 12.', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'cha2ds2_vasc',
    title: 'CHA2DS2-VASc',
    subtitle: 'Расчет риска тромбоэмболических осложнений при ФП/ТП',
    category: 'Кардиология • Аритмии',
    criteria: [
      ScaleCriterion(title: 'C — ХСН / дисфункция ЛЖ / ГКМП', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'H — Артериальная гипертония', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'A2 — Возраст ≥ 75 лет', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'D — Сахарный диабет', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'S2 — Инсульт / ТИА / системная тромбоэмболия в анамнезе', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'V — Сосудистое заболевание (ОИМ, атеросклероз аорты/периф. артерий)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'A — Возраст 65–74 года', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'Sc — Женский пол', options: [ScaleOption('+1 балл', 1)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 0, interpretation: '0 баллов — Низкий риск', tactics: 'Длительная антикоагулянтная терапия не требуется (Постановление № 34).'),
      ScaleResultRule(minScore: 1, maxScore: 1, interpretation: '1 балл (0 у женщин, 1 у мужчин)', tactics: 'У женщин (1 балл только за пол) ОАК не нужны; у мужчин (1 балл) — предпочтительно назначение НОАК.'),
      ScaleResultRule(minScore: 2, maxScore: 9, interpretation: '≥ 2 баллов (≥ 3 у женщин) — Высокий риск инсульта', tactics: 'ПОКАЗАНА ПОСТОЯННАЯ АНТИКОАГУЛЯНТНАЯ ТЕРАПИЯ (ривароксабан, апиксабан, дабигатран или варфарин) по Постановлению № 34.', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'has_bled',
    title: 'HAS-BLED',
    subtitle: 'Стратификация риска кровотечений при антикоагулянтной терапии',
    category: 'Кардиология • Аритмии',
    criteria: [
      ScaleCriterion(title: 'H — Неконтролируемая АГ (САД > 160 мм рт. ст.)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'A — Нарушение функции почек (диализ, креатинин > 200 мкмоль/л)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'A — Нарушение функции печени (цирроз, билирубин > 2 норм, АСТ/АЛТ > 3 норм)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'S — Инсульт в анамнезе', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'B — Кровотечение в анамнезе или предрасположенность (анемия)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'L — Лабильное МНО (время в терапевтическом диапазоне < 60%)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'E — Пожилой возраст (> 65 лет)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'D — Прием НПВС / антиагрегантов (аспирин, клопидогрел)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'D — Злоупотребление алкоголем (≥ 8 порций в неделю)', options: [ScaleOption('+1 балл', 1)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 2, interpretation: '0–2 балла — Низкий/умеренный риск кровотечений', tactics: 'Стандартные дозы антикоагулянтов, плановый контроль (Постановление № 34).'),
      ScaleResultRule(minScore: 3, maxScore: 9, interpretation: '≥ 3 баллов — ВЫСОКИЙ РИСК КРОВОТЕЧЕНИЙ', tactics: 'Не является противопоказанием к ОАК, но требует коррекции обратимых факторов риска (АД, отмена НПВС) и снижения доз НОАК по критериям (Постановление № 34).', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'arf_severity',
    title: 'Острая дыхательная недостаточность (ОДН)',
    subtitle: 'Оценка степени тяжести ОДН на догоспитальном этапе',
    category: 'Пульмонология / Реанимация',
    criteria: [
      ScaleCriterion(
        title: 'Степень тяжести по клиническим признакам и SpO2',
        isSingleChoice: true,
        options: [
          ScaleOption('I степень: одышка при умеренной нагрузке, ЧДД 20–25/мин, ЧСС до 100, АД норма, SpO2 90–94% (1)', 1),
          ScaleOption('II степень: одышка в покое, ЧДД 26–35/мин, акроцианоз, участие вспомогат. мускулатуры, ЧСС 110–120, АД повышено, SpO2 80–89% (2)', 2),
          ScaleOption('III степень: резкая одышка > 35–40/мин или брадипноэ < 10/мин, диффузный цианоз, сопор/кома, гипотония, SpO2 < 80% (3)', 3),
        ],
      ),
    ],
    rules: [
      ScaleResultRule(minScore: 1, maxScore: 1, interpretation: 'ОДН I степени (компенсированная)', tactics: 'Устранение причины, ингаляция О2 2–4 л/мин при SpO2 < 92%, госпитализация по профилю.'),
      ScaleResultRule(minScore: 2, maxScore: 2, interpretation: 'ОДН II степени (субкомпенсированная)', tactics: 'Ингаляция 100% О2 6–10 л/мин (цель SpO2 94–98%, при ХОБЛ 88–92%), венозный доступ, экстренная госпитализация.'),
      ScaleResultRule(minScore: 3, maxScore: 3, interpretation: 'ОДН III степени (декомпенсированная / гипоксическая кома)', tactics: 'КРИТИЧНО! Немедленная интубация трахеи / ларингеальная маска и перевод на ИВЛ 100% О2, доставка в ОИТАР (Постановление № 99).', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'wells_pe',
    title: 'Wells (оценка вероятности ТЭЛА)',
    subtitle: 'Оценка клинической вероятности тромбоэмболии легочной артерии',
    category: 'Кардиология / Ангиология',
    criteria: [
      ScaleCriterion(title: 'Клинические симптомы ТГВ (отек всей ноги, боль при пальпации глубоких вен)', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'Альтернативный диагноз менее вероятен, чем ТЭЛА', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'ЧСС > 100 уд/мин', options: [ScaleOption('+1,5 балла (округл. 2)', 2)]),
      ScaleCriterion(title: 'Иммобилизация ≥ 3 дней или операция < 4 недель назад', options: [ScaleOption('+1,5 балла (округл. 2)', 2)]),
      ScaleCriterion(title: 'ТГВ или ТЭЛА в анамнезе', options: [ScaleOption('+1,5 балла (округл. 2)', 2)]),
      ScaleCriterion(title: 'Кровохарканье', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(title: 'Онкологическое заболевание (лечение сейчас или < 6 мес назад)', options: [ScaleOption('+1 балл', 1)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 4, interpretation: '≤ 4 баллов — ТЭЛА маловероятна', tactics: 'Требуется определение D-димера в стационаре (Постановление № 38).'),
      ScaleResultRule(minScore: 5, maxScore: 15, interpretation: '> 4 баллов — ТЭЛА ВЕРОЯТНА (высокий риск)', tactics: 'ВЫСОКАЯ ВЕРОЯТНОСТЬ ТЭЛА! Гепарин 80 ЕД/кг в/в болюсно (при отсутствии противопоказаний), О2, ЭКГ, экстренная госпитализация на КТ-ангиопульмонографию (Постановление № 38).', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'shoks_chf',
    title: 'ШОКС (Шкала оценки клинического состояния при ХСН)',
    subtitle: 'Определение функционального класса (ФК) и тяжести ХСН (модиф. Мареева)',
    category: 'Кардиология • ХСН',
    criteria: [
      ScaleCriterion(
        title: 'Одышка',
        isSingleChoice: true,
        options: [
          ScaleOption('Нет (0)', 0),
          ScaleOption('При нагрузке (1)', 1),
          ScaleOption('В покое (2)', 2),
        ],
      ),
      ScaleCriterion(title: 'Изменился ли вес за последнюю неделю (увеличился)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(
        title: 'Жалобы на перебои в работе сердца',
        isSingleChoice: true,
        options: [
          ScaleOption('Нет (0)', 0),
          ScaleOption('Есть (1)', 1),
        ],
      ),
      ScaleCriterion(
        title: 'Положение в постели',
        isSingleChoice: true,
        options: [
          ScaleOption('Горизонтально (0)', 0),
          ScaleOption('С приподнятым изголовьем / 2 подушки (1)', 1),
          ScaleOption('Плюс просыпается от удушья (2)', 2),
          ScaleOption('Сидя / ортопноэ (3)', 3),
        ],
      ),
      ScaleCriterion(
        title: 'Набухание шейных вен',
        isSingleChoice: true,
        options: [
          ScaleOption('Нет (0)', 0),
          ScaleOption('Лежа (1)', 1),
          ScaleOption('Стоя (2)', 2),
        ],
      ),
      ScaleCriterion(
        title: 'Хрипы в легких',
        isSingleChoice: true,
        options: [
          ScaleOption('Нет (0)', 0),
          ScaleOption('Нижние отделы до 1/3 (1)', 1),
          ScaleOption('До лопаток — 2/3 (2)', 2),
          ScaleOption('Над всей поверхностью легких (3)', 3),
        ],
      ),
      ScaleCriterion(title: 'Наличие ритма галопа (III тон)', options: [ScaleOption('+1 балл', 1)]),
      ScaleCriterion(
        title: 'Печень',
        isSingleChoice: true,
        options: [
          ScaleOption('Не увеличена (0)', 0),
          ScaleOption('Увеличена до 5 см (1)', 1),
          ScaleOption('Увеличена > 5 см (2)', 2),
        ],
      ),
      ScaleCriterion(
        title: 'Отеки',
        isSingleChoice: true,
        options: [
          ScaleOption('Нет (0)', 0),
          ScaleOption('Пастозность (1)', 1),
          ScaleOption('Отеки (2)', 2),
          ScaleOption('Анасарка (3)', 3),
        ],
      ),
      ScaleCriterion(
        title: 'Уровень САД',
        isSingleChoice: true,
        options: [
          ScaleOption('> 120 мм рт. ст. (0)', 0),
          ScaleOption('100–120 мм рт. ст. (1)', 1),
          ScaleOption('< 100 мм рт. ст. (2)', 2),
        ],
      ),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 0, interpretation: '0 баллов — Признаки ХСН отсутствуют', tactics: 'Наблюдение по основному заболеванию.'),
      ScaleResultRule(minScore: 1, maxScore: 3, interpretation: '1–3 балла — I ФК ХСН', tactics: 'Амбулаторное ведение, подбор 4-компонентной БМТ (Постановление № 46).'),
      ScaleResultRule(minScore: 4, maxScore: 6, interpretation: '4–6 баллов — II ФК ХСН', tactics: 'Коррекция БМТ и диуретиков, контроль в поликлинике.'),
      ScaleResultRule(minScore: 7, maxScore: 9, interpretation: '7–9 баллов — III ФК ХСН', tactics: 'Выраженная декомпенсация: в/в диуретики, оценка показаний к госпитализации (Постановление № 46).'),
      ScaleResultRule(minScore: 10, maxScore: 20, interpretation: '> 9 баллов — IV ФК ХСН (тяжелая декомпенсация)', tactics: 'ЭКСТРЕННАЯ ГОСПИТАЛИЗАЦИЯ в кардиологию / ОИТАР (Постановление № 46).', isCritical: true),
    ],
  ),
  MedicalScale(
    id: 'shors_suicide',
    title: 'ШОРС (Шкала оценки риска суицида)',
    subtitle: 'Оценка суицидального риска на вызове СМП',
    category: 'Психиатрия • Неотложная помощь',
    criteria: [
      ScaleCriterion(title: 'Высказывание прямых или косвенных суицидальных мыслей / намерений', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'Наличие конкретного плана или средств совершения суицида', options: [ScaleOption('+4 балла', 4)]),
      ScaleCriterion(title: 'Попытки суицида в анамнезе (особенно в течение последнего года)', options: [ScaleOption('+3 балла', 3)]),
      ScaleCriterion(title: 'Острая психотравмирующая ситуация (утрата, развод, тяжелый диагноз)', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'Признаки тяжелой депрессии, безнадежности, ажитации или психоза', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'Алкогольное или наркотическое опьянение на момент осмотра', options: [ScaleOption('+2 балла', 2)]),
      ScaleCriterion(title: 'Отсутствие социальной поддержки (одиночество, отказ от помощи)', options: [ScaleOption('+1 балл', 1)]),
    ],
    rules: [
      ScaleResultRule(minScore: 0, maxScore: 3, interpretation: '0–3 балла — Низкий риск', tactics: 'Рекомендовать плановую консультацию психотерапевта / психиатра.'),
      ScaleResultRule(minScore: 4, maxScore: 6, interpretation: '4–6 баллов — Средний (умеренный) риск', tactics: 'Не оставлять пациента одного, предложить добровольную госпитализацию / осмотр психиатра.'),
      ScaleResultRule(minScore: 7, maxScore: 20, interpretation: '≥ 7 баллов — ВЫСОКИЙ СУИЦИДАЛЬНЫЙ РИСК', tactics: 'НЕПОСРЕДСТВЕННАЯ ОПАСНОСТЬ ДЛЯ СЕБЯ! Не оставлять без наблюдения ни на секунду, убрать колюще-режущие предметы, вызов психиатрической бригады СМП / принудительная госпитализация в психиатрический стационар.', isCritical: true),
    ],
  ),
];

const List<MedicalTableInfo> allMedicalTables = [
  MedicalTableInfo(
    id: 'pediatric_norms',
    title: 'Физиологические нормы у детей',
    subtitle: 'Возрастные показатели ЧДД, ЧСС и АД в покое',
    headers: ['Возраст', 'ЧДД (/мин)', 'ЧСС (/мин)', 'АД (мм рт. ст.)'],
    rows: [
      ['Новорожденный', '40–60', '120–160', '60–75 / 35–45'],
      ['1–6 месяцев', '35–45', '120–150', '70–90 / 45–60'],
      ['6–12 месяцев', '30–35', '115–130', '80–95 / 50–65'],
      ['1–2 года', '25–30', '110–120', '85–100 / 55–65'],
      ['3–4 года', '22–26', '100–115', '90–105 / 55–70'],
      ['5–6 лет', '20–24', '90–105', '95–110 / 60–70'],
      ['7–9 лет', '18–22', '85–95', '95–115 / 60–75'],
      ['10–12 лет', '18–20', '75–85', '100–120 / 65–75'],
      ['13–15 лет', '16–18', '70–80', '105–125 / 65–80'],
    ],
    note: 'Ориентировочное нижнее допустимое САД у детей старше 1 года: 70 + (2 × возраст в годах) мм рт. ст.',
  ),
  MedicalTableInfo(
    id: 'gastric_lavage_children',
    title: 'Промывание желудка у детей',
    subtitle: 'Разовый и общий объем жидкости по возрасту (Постановление № 90)',
    headers: ['Возраст', 'Разовый объем', 'Общий объем', '№ зонда'],
    rows: [
      ['До 1 месяца', '30–50 мл', '300–500 мл', '№ 6–8'],
      ['1–6 месяцев', '50–100 мл', '500–800 мл', '№ 8–10'],
      ['6–12 месяцев', '100–150 мл', '800–1000 мл', '№ 10–12'],
      ['1–2 года', '150–200 мл', '1,0–2,0 л', '№ 12–14'],
      ['3–4 года', '200–250 мл', '2,0–3,0 л', '№ 14–16'],
      ['5–7 лет', '250–350 мл', '3,0–5,0 л', '№ 16–18'],
      ['8–11 лет', '350–450 мл', '5,0–7,0 л', '№ 18–20'],
      ['12–15 лет', '450–500 мл', '7,0–10,0 л', '№ 20–24'],
    ],
    note: 'Температура воды 18–20 °C (изотонический р-р NaCl 0,9% для детей раннего возраста). У пациентов без сознания промывание проводится СТРОГО после интубации трахеи!',
  ),
];

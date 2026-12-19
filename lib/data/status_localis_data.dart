import 'package:flutter/foundation.dart';

enum InjuryType {
  wound,
  bruise,
  burn,
  fracture,
  dislocation,
  frostbite,
}

extension InjuryTypeX on InjuryType {
  String get title {
    switch (this) {
      case InjuryType.wound:
        return 'Рана';
      case InjuryType.bruise:
        return 'Ушиб';
      case InjuryType.burn:
        return 'Ожог';
      case InjuryType.fracture:
        return 'Повреждение с подозрением на перелом';
      case InjuryType.dislocation:
        return 'Повреждение сустава / вывих';
      case InjuryType.frostbite:
        return 'Отморожение';
    }
  }

  String get shortTitle {
    switch (this) {
      case InjuryType.wound:
        return 'Рана';
      case InjuryType.bruise:
        return 'Ушиб';
      case InjuryType.burn:
        return 'Ожог';
      case InjuryType.fracture:
        return 'Перелом';
      case InjuryType.dislocation:
        return 'Вывих';
      case InjuryType.frostbite:
        return 'Отморожение';
    }
  }
}

enum BodySide { right, left, both, midline }

extension BodySideX on BodySide {
  String get title {
    switch (this) {
      case BodySide.right:
        return 'Справа';
      case BodySide.left:
        return 'Слева';
      case BodySide.both:
        return 'С обеих сторон';
      case BodySide.midline:
        return 'По средней линии';
    }
  }
}

/// Для каждой анатомической площадки хранятся готовые грамматически
/// согласованные обороты. Это исключает механическое соединение слов
/// и ошибки падежей при генерации локального статуса.
@immutable
class AnatomicalSite {
  final String id;
  final String title;
  final String rightPhrase;
  final String leftPhrase;
  final String bothPhrase;
  final String midlinePhrase;

  const AnatomicalSite({
    required this.id,
    required this.title,
    required this.rightPhrase,
    required this.leftPhrase,
    required this.bothPhrase,
    required this.midlinePhrase,
  });

  String phrase(BodySide side) {
    switch (side) {
      case BodySide.right:
        return rightPhrase;
      case BodySide.left:
        return leftPhrase;
      case BodySide.both:
        return bothPhrase;
      case BodySide.midline:
        return midlinePhrase;
    }
  }
}

@immutable
class AnatomicalRegion {
  final String id;
  final String title;
  final List<AnatomicalSite> sites;

  const AnatomicalRegion({
    required this.id,
    required this.title,
    required this.sites,
  });
}

@immutable
class QuickPreset {
  final String title;
  final InjuryType type;
  final String regionId;
  final String siteId;
  final BodySide side;
  final String details;

  const QuickPreset({
    required this.title,
    required this.type,
    required this.regionId,
    required this.siteId,
    required this.side,
    this.details = '',
  });
}

class StatusLocalisData {
  StatusLocalisData._();

  static final List<AnatomicalRegion> regions = [
    AnatomicalRegion(
      id: 'head',
      title: 'Голова',
      sites: [
        AnatomicalSite(
          id: 'forehead',
          title: 'Лобная область',
          rightPhrase: 'в правой лобной области',
          leftPhrase: 'в левой лобной области',
          bothPhrase: 'в обеих лобных областях',
          midlinePhrase: 'в лобной области по средней линии',
        ),
        AnatomicalSite(
          id: 'parietal',
          title: 'Теменная область',
          rightPhrase: 'в правой теменной области',
          leftPhrase: 'в левой теменной области',
          bothPhrase: 'в обеих теменных областях',
          midlinePhrase: 'в теменной области по средней линии',
        ),
        AnatomicalSite(
          id: 'temporal',
          title: 'Височная область',
          rightPhrase: 'в правой височной области',
          leftPhrase: 'в левой височной области',
          bothPhrase: 'в обеих височных областях',
          midlinePhrase: 'в височной области',
        ),
        AnatomicalSite(
          id: 'occipital',
          title: 'Затылочная область',
          rightPhrase: 'в правой затылочной области',
          leftPhrase: 'в левой затылочной области',
          bothPhrase: 'в обеих затылочных областях',
          midlinePhrase: 'в затылочной области по средней линии',
        ),
        AnatomicalSite(
          id: 'scalp',
          title: 'Волосистая часть головы',
          rightPhrase: 'в правой половине волосистой части головы',
          leftPhrase: 'в левой половине волосистой части головы',
          bothPhrase: 'в обеих половинах волосистой части головы',
          midlinePhrase: 'в волосистой части головы по средней линии',
        ),
      ],
    ),
    AnatomicalRegion(
      id: 'face',
      title: 'Лицо',
      sites: [
        AnatomicalSite(
          id: 'eyebrow',
          title: 'Надбровная область',
          rightPhrase: 'в правой надбровной области',
          leftPhrase: 'в левой надбровной области',
          bothPhrase: 'в обеих надбровных областях',
          midlinePhrase: 'в надбровной области',
        ),
        AnatomicalSite(
          id: 'periorbital',
          title: 'Периорбитальная область',
          rightPhrase: 'в правой периорбитальной области',
          leftPhrase: 'в левой периорбитальной области',
          bothPhrase: 'в обеих периорбитальных областях',
          midlinePhrase: 'в периорбитальной области',
        ),
        AnatomicalSite(
          id: 'nose',
          title: 'Спинка носа',
          rightPhrase: 'на правой боковой поверхности носа',
          leftPhrase: 'на левой боковой поверхности носа',
          bothPhrase: 'на обеих боковых поверхностях носа',
          midlinePhrase: 'на спинке носа',
        ),
        AnatomicalSite(
          id: 'cheek',
          title: 'Щёчная область',
          rightPhrase: 'в правой щёчной области',
          leftPhrase: 'в левой щёчной области',
          bothPhrase: 'в обеих щёчных областях',
          midlinePhrase: 'в щёчной области',
        ),
        AnatomicalSite(
          id: 'zygomatic',
          title: 'Скуловая область',
          rightPhrase: 'в правой скуловой области',
          leftPhrase: 'в левой скуловой области',
          bothPhrase: 'в обеих скуловых областях',
          midlinePhrase: 'в скуловой области',
        ),
        AnatomicalSite(
          id: 'upper_lip',
          title: 'Верхняя губа',
          rightPhrase: 'в правой половине верхней губы',
          leftPhrase: 'в левой половине верхней губы',
          bothPhrase: 'в обеих половинах верхней губы',
          midlinePhrase: 'в области верхней губы по средней линии',
        ),
        AnatomicalSite(
          id: 'lower_lip',
          title: 'Нижняя губа',
          rightPhrase: 'в правой половине нижней губы',
          leftPhrase: 'в левой половине нижней губы',
          bothPhrase: 'в обеих половинах нижней губы',
          midlinePhrase: 'в области нижней губы по средней линии',
        ),
        AnatomicalSite(
          id: 'chin',
          title: 'Подбородочная область',
          rightPhrase: 'в правой половине подбородочной области',
          leftPhrase: 'в левой половине подбородочной области',
          bothPhrase: 'в обеих половинах подбородочной области',
          midlinePhrase: 'в подбородочной области по средней линии',
        ),
      ],
    ),
    AnatomicalRegion(
      id: 'neck',
      title: 'Шея',
      sites: [
        AnatomicalSite(
          id: 'neck_front',
          title: 'Передняя поверхность шеи',
          rightPhrase: 'на переднебоковой поверхности шеи справа',
          leftPhrase: 'на переднебоковой поверхности шеи слева',
          bothPhrase: 'на передней поверхности шеи с обеих сторон',
          midlinePhrase: 'на передней поверхности шеи по средней линии',
        ),
        AnatomicalSite(
          id: 'neck_side',
          title: 'Боковая поверхность шеи',
          rightPhrase: 'на правой боковой поверхности шеи',
          leftPhrase: 'на левой боковой поверхности шеи',
          bothPhrase: 'на боковых поверхностях шеи с обеих сторон',
          midlinePhrase: 'на боковой поверхности шеи',
        ),
        AnatomicalSite(
          id: 'neck_back',
          title: 'Задняя поверхность шеи',
          rightPhrase: 'на заднебоковой поверхности шеи справа',
          leftPhrase: 'на заднебоковой поверхности шеи слева',
          bothPhrase: 'на задней поверхности шеи с обеих сторон',
          midlinePhrase: 'на задней поверхности шеи по средней линии',
        ),
      ],
    ),
    AnatomicalRegion(
      id: 'chest',
      title: 'Грудная клетка',
      sites: [
        AnatomicalSite(
          id: 'chest_front',
          title: 'Передняя поверхность грудной клетки',
          rightPhrase: 'на передней поверхности грудной клетки справа',
          leftPhrase: 'на передней поверхности грудной клетки слева',
          bothPhrase: 'на передней поверхности грудной клетки с обеих сторон',
          midlinePhrase: 'на передней поверхности грудной клетки по средней линии',
        ),
        AnatomicalSite(
          id: 'chest_side',
          title: 'Боковая поверхность грудной клетки',
          rightPhrase: 'на правой боковой поверхности грудной клетки',
          leftPhrase: 'на левой боковой поверхности грудной клетки',
          bothPhrase: 'на боковых поверхностях грудной клетки с обеих сторон',
          midlinePhrase: 'на боковой поверхности грудной клетки',
        ),
        AnatomicalSite(
          id: 'clavicle',
          title: 'Ключичная область',
          rightPhrase: 'в проекции правой ключицы',
          leftPhrase: 'в проекции левой ключицы',
          bothPhrase: 'в проекции обеих ключиц',
          midlinePhrase: 'в подключичной области',
        ),
        AnatomicalSite(
          id: 'sternum',
          title: 'Область грудины',
          rightPhrase: 'справа от грудины',
          leftPhrase: 'слева от грудины',
          bothPhrase: 'по обе стороны от грудины',
          midlinePhrase: 'в проекции грудины',
        ),
        AnatomicalSite(
          id: 'scapula',
          title: 'Лопаточная область',
          rightPhrase: 'в правой лопаточной области',
          leftPhrase: 'в левой лопаточной области',
          bothPhrase: 'в обеих лопаточных областях',
          midlinePhrase: 'в межлопаточной области',
        ),
      ],
    ),
    AnatomicalRegion(
      id: 'abdomen',
      title: 'Живот',
      sites: [
        AnatomicalSite(
          id: 'epigastrium',
          title: 'Эпигастральная область',
          rightPhrase: 'в правой части эпигастральной области',
          leftPhrase: 'в левой части эпигастральной области',
          bothPhrase: 'в эпигастральной области с обеих сторон',
          midlinePhrase: 'в эпигастральной области по средней линии',
        ),
        AnatomicalSite(
          id: 'mesogastrium',
          title: 'Мезогастральная область',
          rightPhrase: 'в правой части мезогастральной области',
          leftPhrase: 'в левой части мезогастральной области',
          bothPhrase: 'в мезогастральной области с обеих сторон',
          midlinePhrase: 'в мезогастральной области по средней линии',
        ),
        AnatomicalSite(
          id: 'hypogastrium',
          title: 'Гипогастральная область',
          rightPhrase: 'в правой части гипогастральной области',
          leftPhrase: 'в левой части гипогастральной области',
          bothPhrase: 'в гипогастральной области с обеих сторон',
          midlinePhrase: 'в гипогастральной области по средней линии',
        ),
        AnatomicalSite(
          id: 'hypochondrium',
          title: 'Подреберная область',
          rightPhrase: 'в правом подреберье',
          leftPhrase: 'в левом подреберье',
          bothPhrase: 'в обоих подреберьях',
          midlinePhrase: 'в подложечной области',
        ),
        AnatomicalSite(
          id: 'iliac',
          title: 'Подвздошная область',
          rightPhrase: 'в правой подвздошной области',
          leftPhrase: 'в левой подвздошной области',
          bothPhrase: 'в обеих подвздошных областях',
          midlinePhrase: 'в нижних отделах живота',
        ),
      ],
    ),
    AnatomicalRegion(
      id: 'back_pelvis',
      title: 'Спина и таз',
      sites: [
        AnatomicalSite(
          id: 'thoracic_spine',
          title: 'Грудной отдел позвоночника',
          rightPhrase: 'справа от остистых отростков грудного отдела позвоночника',
          leftPhrase: 'слева от остистых отростков грудного отдела позвоночника',
          bothPhrase: 'паравертебрально на уровне грудного отдела позвоночника с обеих сторон',
          midlinePhrase: 'по средней линии в проекции грудного отдела позвоночника',
        ),
        AnatomicalSite(
          id: 'lumbar',
          title: 'Поясничная область',
          rightPhrase: 'в правой поясничной области',
          leftPhrase: 'в левой поясничной области',
          bothPhrase: 'в обеих поясничных областях',
          midlinePhrase: 'в поясничной области по средней линии',
        ),
        AnatomicalSite(
          id: 'sacrum',
          title: 'Крестцовая область',
          rightPhrase: 'справа от крестца',
          leftPhrase: 'слева от крестца',
          bothPhrase: 'по обе стороны от крестца',
          midlinePhrase: 'в крестцовой области',
        ),
        AnatomicalSite(
          id: 'gluteal',
          title: 'Ягодичная область',
          rightPhrase: 'в правой ягодичной области',
          leftPhrase: 'в левой ягодичной области',
          bothPhrase: 'в обеих ягодичных областях',
          midlinePhrase: 'в межъягодичной области',
        ),
        AnatomicalSite(
          id: 'inguinal',
          title: 'Паховая область',
          rightPhrase: 'в правой паховой области',
          leftPhrase: 'в левой паховой области',
          bothPhrase: 'в обеих паховых областях',
          midlinePhrase: 'в паховой области',
        ),
      ],
    ),
    AnatomicalRegion(
      id: 'upper_limb',
      title: 'Верхняя конечность',
      sites: [
        AnatomicalSite(
          id: 'shoulder_joint',
          title: 'Плечевой сустав',
          rightPhrase: 'в проекции правого плечевого сустава',
          leftPhrase: 'в проекции левого плечевого сустава',
          bothPhrase: 'в проекции обоих плечевых суставов',
          midlinePhrase: 'в области плечевого пояса',
        ),
        AnatomicalSite(
          id: 'shoulder_upper',
          title: 'Верхняя треть плеча',
          rightPhrase: 'в области верхней трети правого плеча',
          leftPhrase: 'в области верхней трети левого плеча',
          bothPhrase: 'в области верхних третей обоих плеч',
          midlinePhrase: 'в области верхней трети плеча',
        ),
        AnatomicalSite(
          id: 'shoulder_middle',
          title: 'Средняя треть плеча',
          rightPhrase: 'в области средней трети правого плеча',
          leftPhrase: 'в области средней трети левого плеча',
          bothPhrase: 'в области средних третей обоих плеч',
          midlinePhrase: 'в области средней трети плеча',
        ),
        AnatomicalSite(
          id: 'shoulder_lower',
          title: 'Нижняя треть плеча',
          rightPhrase: 'в области нижней трети правого плеча',
          leftPhrase: 'в области нижней трети левого плеча',
          bothPhrase: 'в области нижних третей обоих плеч',
          midlinePhrase: 'в области нижней трети плеча',
        ),
        AnatomicalSite(
          id: 'elbow_joint',
          title: 'Локтевой сустав',
          rightPhrase: 'в проекции правого локтевого сустава',
          leftPhrase: 'в проекции левого локтевого сустава',
          bothPhrase: 'в проекции обоих локтевых суставов',
          midlinePhrase: 'в области локтевого сустава',
        ),
        AnatomicalSite(
          id: 'forearm_upper',
          title: 'Верхняя треть предплечья',
          rightPhrase: 'в области верхней трети правого предплечья',
          leftPhrase: 'в области верхней трети левого предплечья',
          bothPhrase: 'в области верхних третей обоих предплечий',
          midlinePhrase: 'в области верхней трети предплечья',
        ),
        AnatomicalSite(
          id: 'forearm_middle',
          title: 'Средняя треть предплечья',
          rightPhrase: 'в области средней трети правого предплечья',
          leftPhrase: 'в области средней трети левого предплечья',
          bothPhrase: 'в области средних третей обоих предплечий',
          midlinePhrase: 'в области средней трети предплечья',
        ),
        AnatomicalSite(
          id: 'forearm_lower',
          title: 'Нижняя треть предплечья',
          rightPhrase: 'в области нижней трети правого предплечья',
          leftPhrase: 'в области нижней трети левого предплечья',
          bothPhrase: 'в области нижних третей обоих предплечий',
          midlinePhrase: 'в области нижней трети предплечья',
        ),
        AnatomicalSite(
          id: 'wrist_joint',
          title: 'Лучезапястный сустав',
          rightPhrase: 'в проекции правого лучезапястного сустава',
          leftPhrase: 'в проекции левого лучезапястного сустава',
          bothPhrase: 'в проекции обоих лучезапястных суставов',
          midlinePhrase: 'в области лучезапястного сустава',
        ),
        AnatomicalSite(
          id: 'hand_dorsum',
          title: 'Тыльная поверхность кисти',
          rightPhrase: 'на тыльной поверхности правой кисти',
          leftPhrase: 'на тыльной поверхности левой кисти',
          bothPhrase: 'на тыльных поверхностях обеих кистей',
          midlinePhrase: 'на тыльной поверхности кисти',
        ),
        AnatomicalSite(
          id: 'hand_palm',
          title: 'Ладонная поверхность кисти',
          rightPhrase: 'на ладонной поверхности правой кисти',
          leftPhrase: 'на ладонной поверхности левой кисти',
          bothPhrase: 'на ладонных поверхностях обеих кистей',
          midlinePhrase: 'на ладонной поверхности кисти',
        ),
        ..._fingerSites('hand'),
      ],
    ),
    AnatomicalRegion(
      id: 'lower_limb',
      title: 'Нижняя конечность',
      sites: [
        AnatomicalSite(
          id: 'hip_joint',
          title: 'Тазобедренный сустав',
          rightPhrase: 'в проекции правого тазобедренного сустава',
          leftPhrase: 'в проекции левого тазобедренного сустава',
          bothPhrase: 'в проекции обоих тазобедренных суставов',
          midlinePhrase: 'в области тазобедренного сустава',
        ),
        AnatomicalSite(
          id: 'thigh_upper',
          title: 'Верхняя треть бедра',
          rightPhrase: 'в области верхней трети правого бедра',
          leftPhrase: 'в области верхней трети левого бедра',
          bothPhrase: 'в области верхних третей обоих бёдер',
          midlinePhrase: 'в области верхней трети бедра',
        ),
        AnatomicalSite(
          id: 'thigh_middle',
          title: 'Средняя треть бедра',
          rightPhrase: 'в области средней трети правого бедра',
          leftPhrase: 'в области средней трети левого бедра',
          bothPhrase: 'в области средних третей обоих бёдер',
          midlinePhrase: 'в области средней трети бедра',
        ),
        AnatomicalSite(
          id: 'thigh_lower',
          title: 'Нижняя треть бедра',
          rightPhrase: 'в области нижней трети правого бедра',
          leftPhrase: 'в области нижней трети левого бедра',
          bothPhrase: 'в области нижних третей обоих бёдер',
          midlinePhrase: 'в области нижней трети бедра',
        ),
        AnatomicalSite(
          id: 'knee_joint',
          title: 'Коленный сустав',
          rightPhrase: 'в проекции правого коленного сустава',
          leftPhrase: 'в проекции левого коленного сустава',
          bothPhrase: 'в проекции обоих коленных суставов',
          midlinePhrase: 'в области коленного сустава',
        ),
        AnatomicalSite(
          id: 'leg_upper',
          title: 'Верхняя треть голени',
          rightPhrase: 'в области верхней трети правой голени',
          leftPhrase: 'в области верхней трети левой голени',
          bothPhrase: 'в области верхних третей обеих голеней',
          midlinePhrase: 'в области верхней трети голени',
        ),
        AnatomicalSite(
          id: 'leg_middle',
          title: 'Средняя треть голени',
          rightPhrase: 'в области средней трети правой голени',
          leftPhrase: 'в области средней трети левой голени',
          bothPhrase: 'в области средних третей обеих голеней',
          midlinePhrase: 'в области средней трети голени',
        ),
        AnatomicalSite(
          id: 'leg_lower',
          title: 'Нижняя треть голени',
          rightPhrase: 'в области нижней трети правой голени',
          leftPhrase: 'в области нижней трети левой голени',
          bothPhrase: 'в области нижних третей обеих голеней',
          midlinePhrase: 'в области нижней трети голени',
        ),
        AnatomicalSite(
          id: 'ankle_joint',
          title: 'Голеностопный сустав',
          rightPhrase: 'в проекции правого голеностопного сустава',
          leftPhrase: 'в проекции левого голеностопного сустава',
          bothPhrase: 'в проекции обоих голеностопных суставов',
          midlinePhrase: 'в области голеностопного сустава',
        ),
        AnatomicalSite(
          id: 'foot_dorsum',
          title: 'Тыльная поверхность стопы',
          rightPhrase: 'на тыльной поверхности правой стопы',
          leftPhrase: 'на тыльной поверхности левой стопы',
          bothPhrase: 'на тыльных поверхностях обеих стоп',
          midlinePhrase: 'на тыльной поверхности стопы',
        ),
        AnatomicalSite(
          id: 'foot_sole',
          title: 'Подошвенная поверхность стопы',
          rightPhrase: 'на подошвенной поверхности правой стопы',
          leftPhrase: 'на подошвенной поверхности левой стопы',
          bothPhrase: 'на подошвенных поверхностях обеих стоп',
          midlinePhrase: 'на подошвенной поверхности стопы',
        ),
        ..._fingerSites('foot'),
      ],
    ),
  ];

  static List<AnatomicalSite> _fingerSites(String part) {
    final isHand = part == 'hand';
    final limb = isHand ? 'кисти' : 'стопы';
    final genitiveLimb = isHand ? 'кисти' : 'стопы';
    final fingers = isHand
        ? const ['I (большой)', 'II (указательный)', 'III (средний)', 'IV (безымянный)', 'V (мизинец)']
        : const ['I (большой)', 'II', 'III', 'IV', 'V'];
    final result = <AnatomicalSite>[];

    for (var i = 0; i < fingers.length; i++) {
      final roman = ['I', 'II', 'III', 'IV', 'V'][i];
      for (final phalanx in const [
        ('proximal', 'проксимальная фаланга'),
        ('middle', 'средняя фаланга'),
        ('distal', 'дистальная фаланга'),
      ]) {
        if (i == 0 && phalanx.$1 == 'middle') {
          continue;
        }
        final label = '$roman палец ($limb), ${phalanx.$2}';
        final id = '${part}_${roman.toLowerCase()}_${phalanx.$1}';
        result.add(
          AnatomicalSite(
            id: id,
            title: label,
            rightPhrase: 'на уровне ${phalanx.$2} $roman пальца правой $genitiveLimb',
            leftPhrase: 'на уровне ${phalanx.$2} $roman пальца левой $genitiveLimb',
            bothPhrase: 'на уровне соответствующих фаланг $roman пальцев обеих конечностей',
            midlinePhrase: 'на уровне ${phalanx.$2} $roman пальца',
          ),
        );
      }
    }
    return result;
  }

  static const List<String> woundTypes = [
    'резаная',
    'колотая',
    'рваная',
    'ушибленная',
    'рвано-ушибленная',
    'укушенная',
    'рубленая',
    'скальпированная',
    'огнестрельная',
    'ссадина',
  ];

  static const List<String> woundShapes = [
    'линейная',
    'веретенообразная',
    'овальная',
    'неправильной формы',
    'звёздчатая',
  ];

  static const List<String> woundEdges = [
    'ровные',
    'неровные',
    'осаднённые',
    'размозжённые',
  ];

  static const List<String> bleedingOptions = [
    'кровотечения нет',
    'капиллярное кровотечение',
    'венозное кровотечение',
    'артериальное кровотечение',
    'кровотечение остановлено',
  ];

  static const List<String> woundSurroundingOptions = [
    'кожа вокруг не изменена',
    'умеренная гиперемия окружающих тканей',
    'отёк окружающих тканей',
    'гематома окружающих тканей',
    'болезненность при пальпации',
  ];

  static const List<String> bruiseSigns = [
    'локальная болезненность при пальпации',
    'припухлость',
    'отёк мягких тканей',
    'подкожная гематома',
    'кровоподтёк',
    'ссадины',
    'ограничение движений',
    'функция конечности сохранена',
    'опора сохранена',
    'опора нарушена',
  ];

  static const List<String> burnCauses = [
    'термический (пламя)',
    'термический (горячая жидкость)',
    'термический (горячий предмет)',
    'химический',
    'электрический',
  ];

  static const List<String> burnDegrees = [
    'I степень',
    'II степень',
    'IIIА степень',
    'IIIБ степень',
    'IV степень',
  ];

  static const List<String> burnSigns = [
    'гиперемия кожи',
    'отёк',
    'пузыри с прозрачным содержимым',
    'пузыри с геморрагическим содержимым',
    'участки побледнения кожи',
    'участки некроза',
    'снижение чувствительности',
    'болезненность',
  ];

  static const List<String> fractureSigns = [
    'локальная болезненность',
    'отёк',
    'гематома',
    'деформация',
    'патологическая подвижность',
    'крепитация',
    'укорочение конечности',
    'нарушение осевой нагрузки',
    'ограничение движений',
  ];

  static const List<String> dislocationSigns = [
    'деформация области сустава',
    'вынужденное положение конечности',
    'изменение контуров сустава',
    'отёк',
    'локальная болезненность',
    'пружинящее сопротивление при пассивных движениях',
    'резкое ограничение активных движений',
  ];

  static const List<String> neurovascularOptions = [
    'пульсация дистальнее повреждения сохранена',
    'пульсация дистальнее повреждения ослаблена',
    'пульсация дистальнее повреждения не определяется',
    'чувствительность дистальнее повреждения сохранена',
    'чувствительность дистальнее повреждения снижена',
    'чувствительность дистальнее повреждения отсутствует',
    'активные движения пальцев сохранены',
    'активные движения пальцев ограничены',
  ];

  static const List<String> frostbiteSigns = [
    'кожа бледная',
    'кожа цианотичная',
    'кожа гиперемирована',
    'кожа холодная на ощупь',
    'чувствительность снижена',
    'чувствительность отсутствует',
    'отёк тканей',
    'пузыри с прозрачным содержимым',
    'пузыри с геморрагическим содержимым',
    'участки некроза',
  ];

  static const List<QuickPreset> presets = [
    QuickPreset(
      title: 'Ушибленная рана головы',
      type: InjuryType.wound,
      regionId: 'head',
      siteId: 'parietal',
      side: BodySide.right,
      details: 'ушибленная рана',
    ),
    QuickPreset(
      title: 'Порез пальца кисти',
      type: InjuryType.wound,
      regionId: 'upper_limb',
      siteId: 'hand_ii_distal',
      side: BodySide.right,
      details: 'резаная рана',
    ),
    QuickPreset(
      title: 'Ушиб голеностопного сустава',
      type: InjuryType.bruise,
      regionId: 'lower_limb',
      siteId: 'ankle_joint',
      side: BodySide.right,
    ),
    QuickPreset(
      title: 'Ушиб грудной клетки',
      type: InjuryType.bruise,
      regionId: 'chest',
      siteId: 'chest_side',
      side: BodySide.right,
    ),
    QuickPreset(
      title: 'Ушиб лица',
      type: InjuryType.bruise,
      regionId: 'face',
      siteId: 'cheek',
      side: BodySide.right,
    ),
    QuickPreset(
      title: 'Повреждение в области лучезапястного сустава',
      type: InjuryType.fracture,
      regionId: 'upper_limb',
      siteId: 'wrist_joint',
      side: BodySide.left,
    ),
    QuickPreset(
      title: 'Повреждение в области тазобедренного сустава',
      type: InjuryType.fracture,
      regionId: 'lower_limb',
      siteId: 'hip_joint',
      side: BodySide.right,
    ),
    QuickPreset(
      title: 'Повреждение области лодыжек',
      type: InjuryType.fracture,
      regionId: 'lower_limb',
      siteId: 'ankle_joint',
      side: BodySide.left,
    ),
    QuickPreset(
      title: 'Повреждение плечевого сустава',
      type: InjuryType.dislocation,
      regionId: 'upper_limb',
      siteId: 'shoulder_joint',
      side: BodySide.right,
    ),
    QuickPreset(
      title: 'Повреждение локтевого сустава',
      type: InjuryType.dislocation,
      regionId: 'upper_limb',
      siteId: 'elbow_joint',
      side: BodySide.left,
    ),
    QuickPreset(
      title: 'Ожог кисти кипятком',
      type: InjuryType.burn,
      regionId: 'upper_limb',
      siteId: 'hand_dorsum',
      side: BodySide.right,
      details: 'термический ожог горячей жидкостью',
    ),
    QuickPreset(
      title: 'Отморожение пальцев стопы',
      type: InjuryType.frostbite,
      regionId: 'lower_limb',
      siteId: 'foot_I_distal',
      side: BodySide.left,
    ),
  ];
}

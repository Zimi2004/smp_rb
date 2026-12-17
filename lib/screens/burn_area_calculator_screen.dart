import 'package:flutter/material.dart';

/// Объединённый калькулятор площади ожогов по приложениям 2 и 3
/// к клиническому протоколу, утверждённому постановлением МЗ РБ № 40.
class BurnAreaCalculatorScreen extends StatefulWidget {
  const BurnAreaCalculatorScreen({super.key});

  @override
  State<BurnAreaCalculatorScreen> createState() =>
      _BurnAreaCalculatorScreenState();
}

class _BurnAreaCalculatorScreenState extends State<BurnAreaCalculatorScreen> {
  bool _showFront = true;
  bool _usePediatricTable = false;
  bool _adultWholeLimbMode = true;
  int? _ageBand;
  final Map<String, double> _coverage = {};

  static const List<String> _ageLabels = [
    'Младше 1 года',
    '1–4 года',
    '5–9 лет',
    '10–14 лет',
    '15 лет и старше',
  ];

  /// Значения дословно перенесены из таблицы приложения 3.
  /// Верхняя и нижняя конечности в таблице указаны для каждой конечности.
  static const List<_PediatricDistribution> _pediatricTable = [
    _PediatricDistribution(21, 16, 16, 9, 14, 1),
    _PediatricDistribution(18, 16, 16, 9.5, 15, 1),
    _PediatricDistribution(14, 16, 16, 9.5, 17, 1),
    _PediatricDistribution(12, 16, 16, 9.5, 18, 1),
    _PediatricDistribution(9, 18, 18, 9, 18, 1),
  ];

  static const List<_BurnZone> _adultFront = [
    _BurnZone('head_front', 'Голова и шея (спереди)', 4.5, 'Голова'),
    _BurnZone(
      'arm_r_front',
      'Правая верхняя конечность (спереди)',
      4.5,
      'Правая рука',
    ),
    _BurnZone(
      'trunk_front',
      'Передняя поверхность туловища',
      18,
      'Передняя часть туловища',
    ),
    _BurnZone(
      'arm_l_front',
      'Левая верхняя конечность (спереди)',
      4.5,
      'Левая рука',
    ),
    _BurnZone(
      'leg_r_front',
      'Правая нижняя конечность (спереди)',
      9,
      'Правая нога',
    ),
    _BurnZone(
      'perineum',
      'Промежность и наружные половые органы',
      1,
      'Промежность',
    ),
    _BurnZone(
      'leg_l_front',
      'Левая нижняя конечность (спереди)',
      9,
      'Левая нога',
    ),
  ];

  static const List<_BurnZone> _adultBack = [
    _BurnZone('head_back', 'Голова и шея (сзади)', 4.5, 'Голова'),
    _BurnZone(
      'arm_r_back',
      'Правая верхняя конечность (сзади)',
      4.5,
      'Правая рука',
    ),
    _BurnZone(
      'trunk_back',
      'Задняя поверхность туловища',
      18,
      'Задняя часть туловища',
    ),
    _BurnZone(
      'arm_l_back',
      'Левая верхняя конечность (сзади)',
      4.5,
      'Левая рука',
    ),
    _BurnZone(
      'leg_r_back',
      'Правая нижняя конечность (сзади)',
      9,
      'Правая нога',
    ),
    _BurnZone('leg_l_back', 'Левая нижняя конечность (сзади)', 9, 'Левая нога'),
  ];

  List<_BurnZone> get _frontZones {
    if (!_usePediatricTable || _ageBand == null) {
      if (!_adultWholeLimbMode) return _adultFront;
      return [
        _BurnZone('head_front', 'Голова и шея (спереди)', 4.5, 'Голова'),
        _BurnZone(
          'arm_r_all',
          'Правая верхняя конечность (вся поверхность)',
          9,
          'Правая рука',
        ),
        _BurnZone(
          'trunk_front',
          'Передняя поверхность туловища',
          18,
          'Передняя часть туловища',
        ),
        _BurnZone(
          'arm_l_all',
          'Левая верхняя конечность (вся поверхность)',
          9,
          'Левая рука',
        ),
        _BurnZone(
          'leg_r_all',
          'Правая нижняя конечность (вся поверхность)',
          18,
          'Правая нога',
        ),
        _BurnZone(
          'perineum',
          'Промежность и наружные половые органы',
          1,
          'Промежность',
        ),
        _BurnZone(
          'leg_l_all',
          'Левая нижняя конечность (вся поверхность)',
          18,
          'Левая нога',
        ),
      ];
    }
    final d = _pediatricTable[_ageBand!];
    return [
      _BurnZone(
        'head_all',
        'Голова и шея (вся поверхность)',
        d.head,
        'Голова и шея',
      ),
      _BurnZone(
        'arm_r_all',
        'Правая верхняя конечность (вся поверхность)',
        d.arm,
        'Правая рука',
      ),
      _BurnZone(
        'trunk_front',
        'Передняя поверхность туловища',
        d.frontTrunk,
        'Передняя часть туловища',
      ),
      _BurnZone(
        'arm_l_all',
        'Левая верхняя конечность (вся поверхность)',
        d.arm,
        'Левая рука',
      ),
      _BurnZone(
        'leg_r_all',
        'Правая нижняя конечность (вся поверхность)',
        d.leg,
        'Правая нога',
      ),
      _BurnZone(
        'perineum',
        'Промежность и гениталии',
        d.perineum,
        'Промежность',
      ),
      _BurnZone(
        'leg_l_all',
        'Левая нижняя конечность (вся поверхность)',
        d.leg,
        'Левая нога',
      ),
    ];
  }

  List<_BurnZone> get _backZones {
    if (!_usePediatricTable || _ageBand == null) {
      if (!_adultWholeLimbMode) return _adultBack;
      return [
        _BurnZone('head_back', 'Голова и шея (сзади)', 4.5, 'Голова'),
        _BurnZone(
          'arm_r_all',
          'Правая верхняя конечность (вся поверхность)',
          9,
          'Правая рука',
        ),
        _BurnZone(
          'trunk_back',
          'Задняя поверхность туловища',
          18,
          'Задняя часть туловища',
        ),
        _BurnZone(
          'arm_l_all',
          'Левая верхняя конечность (вся поверхность)',
          9,
          'Левая рука',
        ),
        _BurnZone(
          'leg_r_all',
          'Правая нижняя конечность (вся поверхность)',
          18,
          'Правая нога',
        ),
        _BurnZone(
          'leg_l_all',
          'Левая нижняя конечность (вся поверхность)',
          18,
          'Левая нога',
        ),
      ];
    }
    final d = _pediatricTable[_ageBand!];
    return [
      _BurnZone(
        'head_all',
        'Голова и шея (вся поверхность)',
        d.head,
        'Голова и шея',
      ),
      _BurnZone(
        'arm_r_all',
        'Правая верхняя конечность (вся поверхность)',
        d.arm,
        'Правая рука',
      ),
      _BurnZone(
        'trunk_back',
        'Задняя поверхность туловища',
        d.backTrunk,
        'Задняя часть туловища',
      ),
      _BurnZone(
        'arm_l_all',
        'Левая верхняя конечность (вся поверхность)',
        d.arm,
        'Левая рука',
      ),
      _BurnZone(
        'leg_r_all',
        'Правая нижняя конечность (вся поверхность)',
        d.leg,
        'Правая нога',
      ),
      _BurnZone(
        'leg_l_all',
        'Левая нижняя конечность (вся поверхность)',
        d.leg,
        'Левая нога',
      ),
    ];
  }

  Map<String, _BurnZone> get _allZonesById => {
    for (final zone in [..._frontZones, ..._backZones]) zone.id: zone,
  };

  double get _total {
    final zones = _allZonesById;
    return _coverage.entries.fold<double>(0, (sum, entry) {
      final zone = zones[entry.key];
      return sum + (zone == null ? 0 : zone.area * entry.value);
    });
  }

  void _changePatientMode(bool pediatric) {
    setState(() {
      _usePediatricTable = pediatric;
      _ageBand = null;
      _coverage.clear();
    });
  }

  void _changeAdultLimbMode(bool wholeLimb) {
    setState(() {
      _adultWholeLimbMode = wholeLimb;
      _coverage.clear();
    });
  }

  void _changeAgeBand(int? value) {
    if (value == null) return;
    setState(() {
      _ageBand = value;
      _coverage.clear();
    });
  }

  Future<void> _editZone(_BurnZone zone) async {
    double value = _coverage[zone.id] ?? 0;
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(zone.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Доля поражённой зоны: ${(value * 100).round()}%'),
              Slider(
                value: value,
                min: 0,
                max: 1,
                divisions: 20,
                label: '${(value * 100).round()}%',
                onChanged: (v) => setDialogState(() => value = v),
              ),
              Text(
                'Вклад в ОППТ: ${(zone.area * value).toStringAsFixed(2)}%',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                _usePediatricTable
                    ? 'Укажите долю поражения всей анатомической области. Для конечностей и головы учитывается вся окружность; эта область отображается и на виде спереди, и сзади, но в расчёт входит один раз.'
                    : 'Выберите долю поражённой поверхности именно этой анатомической зоны.',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, 0),
              child: const Text('Очистить'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, value),
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {
        if (result == 0) {
          _coverage.remove(zone.id);
        } else {
          _coverage[zone.id] = result;
        }
      });
    }
  }

  Widget _zoneTile(_BurnZone zone, {int flex = 1}) {
    final fraction = _coverage[zone.id] ?? 0;
    final contribution = zone.area * fraction;
    final selected = fraction > 0;
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _editZone(zone),
            child: Container(
              constraints: const BoxConstraints(minHeight: 76),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    zone.shortTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selected
                        ? '${contribution.toStringAsFixed(2)}% / ${zone.area}%'
                        : '${zone.area}%',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: selected
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                  if (selected)
                    Text(
                      '${(fraction * 100).round()}% зоны',
                      style: const TextStyle(fontSize: 10),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bodyMap(List<_BurnZone> zones) {
    final byId = {for (final z in zones) z.id: z};
    final head =
        byId[_usePediatricTable
            ? 'head_all'
            : (_showFront ? 'head_front' : 'head_back')]!;
    final rightArm =
        byId[_usePediatricTable || _adultWholeLimbMode
            ? 'arm_r_all'
            : (_showFront ? 'arm_r_front' : 'arm_r_back')]!;
    final leftArm =
        byId[_usePediatricTable || _adultWholeLimbMode
            ? 'arm_l_all'
            : (_showFront ? 'arm_l_front' : 'arm_l_back')]!;
    final trunk = byId[_showFront ? 'trunk_front' : 'trunk_back']!;
    final rightLeg =
        byId[_usePediatricTable || _adultWholeLimbMode
            ? 'leg_r_all'
            : (_showFront ? 'leg_r_front' : 'leg_r_back')]!;
    final leftLeg =
        byId[_usePediatricTable || _adultWholeLimbMode
            ? 'leg_l_all'
            : (_showFront ? 'leg_l_front' : 'leg_l_back')]!;

    return Column(
      children: [
        Row(
          children: [
            const Spacer(flex: 2),
            _zoneTile(head, flex: 3),
            const Spacer(flex: 2),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _zoneTile(rightArm),
            _zoneTile(trunk, flex: 2),
            _zoneTile(leftArm),
          ],
        ),
        Row(
          children: [
            _zoneTile(rightLeg),
            if (_showFront) _zoneTile(byId['perineum']!),
            _zoneTile(leftLeg),
          ],
        ),
      ],
    );
  }

  Widget _ageSelector() {
    return DropdownButtonFormField<int>(
      value: _ageBand,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Возраст пациента',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      hint: const Text('Выберите возрастную группу'),
      items: List.generate(
        _ageLabels.length,
        (index) =>
            DropdownMenuItem<int>(value: index, child: Text(_ageLabels[index])),
      ),
      onChanged: _changeAgeBand,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ready = !_usePediatricTable || _ageBand != null;
    final zones = _showFront ? _frontZones : _backZones;
    final selectedCount = _coverage.values.where((v) => v > 0).length;
    final selectedZones = _allZonesById.values
        .where((z) => (_coverage[z.id] ?? 0) > 0)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Расчёт площади ожога'),
        actions: [
          IconButton(
            tooltip: 'Сбросить расчёт',
            onPressed: _coverage.isEmpty
                ? null
                : () => setState(() => _coverage.clear()),
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Постановление МЗ РБ от 02.05.2025 № 40',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Взрослый'),
                        icon: Icon(Icons.person),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Ребёнок'),
                        icon: Icon(Icons.child_care),
                      ),
                    ],
                    selected: {_usePediatricTable},
                    onSelectionChanged: (value) =>
                        _changePatientMode(value.first),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _usePediatricTable
                        ? 'Приложение 3 — таблица Ланда—Браудера'
                        : 'Приложение 2 — правило «девяток»',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (_usePediatricTable) ...[
                    const SizedBox(height: 10),
                    _ageSelector(),
                    if (_ageBand != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Возрастная группа: ${_ageLabels[_ageBand!]}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                  if (!_usePediatricTable) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Учёт конечностей',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('Вся конечность'),
                          icon: Icon(Icons.accessibility_new),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text('По поверхностям'),
                          icon: Icon(Icons.view_agenda_outlined),
                        ),
                      ],
                      selected: {_adultWholeLimbMode},
                      onSelectionChanged: (v) => _changeAdultLimbMode(v.first),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _adultWholeLimbMode
                          ? 'Выбор руки или ноги отмечает её сразу на переднем и заднем виде. Учитывается вся конечность: рука — 9%, нога — 18%.'
                          : 'Передняя и задняя поверхности каждой конечности выбираются и рассчитываются отдельно.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (ready) ...[
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('Спереди'),
                          icon: Icon(Icons.person),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text('Сзади'),
                          icon: Icon(Icons.person_outline),
                        ),
                      ],
                      selected: {_showFront},
                      onSelectionChanged: (v) =>
                          setState(() => _showFront = v.first),
                    ),
                    const SizedBox(height: 12),
                    _bodyMap(zones),
                    const SizedBox(height: 8),
                    Text(
                      _usePediatricTable
                          ? 'Нажмите на область тела и укажите долю её поражения. Голова, руки и ноги учитываются целиком по всей поверхности; при переключении вида спереди/сзади эти же зоны не дублируются в расчёте.'
                          : (_adultWholeLimbMode
                                ? 'Нажмите на руку или ногу: выбранная конечность будет отмечена и спереди, и сзади. Для головы и туловища поверхности учитываются отдельно.'
                                : 'Нажмите на область тела и укажите, какая её часть поражена. Передняя и задняя поверхности конечностей учитываются отдельно. Для задней поверхности промежность не учитывается.'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ] else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Text(
                        'Для расчёта по приложению 3 сначала выберите возрастную группу пациента.',
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (ready) ...[
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Суммарная площадь поражения',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_total.toStringAsFixed(2)}% ОППТ',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text('Отмечено зон: $selectedCount'),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Учтённые участки',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (selectedCount == 0)
                      const Text('Пока не выбраны поражённые участки.')
                    else
                      ...selectedZones.map(
                        (z) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              Expanded(child: Text(z.title)),
                              Text(
                                '${(z.area * _coverage[z.id]!).toStringAsFixed(2)}%',
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: const Text(
              'Важно: для взрослых используется приложение 2 (правило «девяток»), для детей — приложение 3 (таблица Ланда—Браудера) с выбором возрастной группы. В детской таблице доли головы, шеи и конечностей относятся ко всей поверхности соответствующей области. Расчёт является вспомогательным инструментом и не заменяет клиническую оценку.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class _BurnZone {
  final String id;
  final String title;
  final double area;
  final String shortTitle;

  const _BurnZone(this.id, this.title, this.area, this.shortTitle);
}

class _PediatricDistribution {
  final double head;
  final double frontTrunk;
  final double backTrunk;
  final double arm;
  final double leg;
  final double perineum;

  const _PediatricDistribution(
    this.head,
    this.frontTrunk,
    this.backTrunk,
    this.arm,
    this.leg,
    this.perineum,
  );
}

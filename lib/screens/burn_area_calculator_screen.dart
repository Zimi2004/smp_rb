import 'package:flutter/material.dart';

/// Интерактивная схема приложения 2 к клиническому протоколу № 40.
/// Доли поверхности тела соответствуют правилу «девяток» для взрослых.
class BurnAreaCalculatorScreen extends StatefulWidget {
  const BurnAreaCalculatorScreen({super.key});

  @override
  State<BurnAreaCalculatorScreen> createState() =>
      _BurnAreaCalculatorScreenState();
}

class _BurnAreaCalculatorScreenState extends State<BurnAreaCalculatorScreen> {
  bool _showFront = true;
  final Map<String, double> _coverage = {};

  static const List<_BurnZone> _front = [
    _BurnZone('head_front', 'Голова и шея', 4.5, 'Голова'),
    _BurnZone('arm_r_front', 'Правая верхняя конечность', 4.5, 'Правая рука'),
    _BurnZone('trunk_front', 'Передняя поверхность туловища', 18, 'Передняя часть туловища'),
    _BurnZone('arm_l_front', 'Левая верхняя конечность', 4.5, 'Левая рука'),
    _BurnZone('leg_r_front', 'Правая нижняя конечность', 9, 'Правая нога'),
    _BurnZone('perineum', 'Промежность и наружные половые органы', 1, 'Промежность'),
    _BurnZone('leg_l_front', 'Левая нижняя конечность', 9, 'Левая нога'),
  ];

  static const List<_BurnZone> _back = [
    _BurnZone('head_back', 'Голова и шея', 4.5, 'Голова'),
    _BurnZone('arm_r_back', 'Правая верхняя конечность', 4.5, 'Правая рука'),
    _BurnZone('trunk_back', 'Задняя поверхность туловища', 18, 'Задняя часть туловища'),
    _BurnZone('arm_l_back', 'Левая верхняя конечность', 4.5, 'Левая рука'),
    _BurnZone('leg_r_back', 'Правая нижняя конечность', 9, 'Правая нога'),
    _BurnZone('leg_l_back', 'Левая нижняя конечность', 9, 'Левая нога'),
  ];

  double get _total => _coverage.entries.fold<double>(
        0,
        (sum, entry) {
          final zone = [..._front, ..._back]
              .where((z) => z.id == entry.key)
              .firstOrNull;
          return sum + (zone == null ? 0 : zone.area * entry.value);
        },
      );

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
              const Text(
                'Выберите долю поражённой поверхности именно этой анатомической зоны.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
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
    final isFront = _showFront;
    final head = byId[isFront ? 'head_front' : 'head_back']!;
    final rightArm = byId[isFront ? 'arm_r_front' : 'arm_r_back']!;
    final leftArm = byId[isFront ? 'arm_l_front' : 'arm_l_back']!;
    final trunk = byId[isFront ? 'trunk_front' : 'trunk_back']!;
    final rightLeg = byId[isFront ? 'leg_r_front' : 'leg_r_back']!;
    final leftLeg = byId[isFront ? 'leg_l_front' : 'leg_l_back']!;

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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _zoneTile(rightArm),
            _zoneTile(trunk, flex: 2),
            _zoneTile(leftArm),
          ],
        ),
        Row(
          children: [
            _zoneTile(rightLeg),
            if (isFront) _zoneTile(byId['perineum']!),
            _zoneTile(leftLeg),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final zones = _showFront ? _front : _back;
    final selectedCount = _coverage.values.where((v) => v > 0).length;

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
                    'Приложение 2 к постановлению МЗ РБ № 40',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text('Схема определения площади ожогов кожных покровов согласно правилу «девяток».'),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Спереди'), icon: Icon(Icons.person)),
                      ButtonSegment(value: false, label: Text('Сзади'), icon: Icon(Icons.person_outline)),
                    ],
                    selected: {_showFront},
                    onSelectionChanged: (v) => setState(() => _showFront = v.first),
                  ),
                  const SizedBox(height: 12),
                  _bodyMap(zones),
                  const SizedBox(height: 8),
                  const Text(
                    'Нажмите на область тела и укажите, какая её часть поражена. Для задней поверхности промежность не учитывается.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Суммарная площадь поражения', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(
                    '${_total.toStringAsFixed(2)}% ОППТ',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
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
                  const Text('Учтённые участки', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (selectedCount == 0)
                    const Text('Пока не выбраны поражённые участки.')
                  else
                    ...[..._front, ..._back]
                        .where((z) => (_coverage[z.id] ?? 0) > 0)
                        .map((z) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(
                                children: [
                                  Expanded(child: Text(z.title)),
                                  Text('${(z.area * _coverage[z.id]!).toStringAsFixed(2)}%'),
                                ],
                              ),
                            )),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: const Text(
              'Важно: схема приложения 2 предназначена для оценки площади ожогов у взрослых по правилу «девяток». Для детей до 18 лет используйте таблицу Ланда—Браудера из приложения 3. Оценка калькулятора не заменяет клиническую оценку и сверку с протоколом.',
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

import 'package:flutter/material.dart';

/// Интерактивный калькулятор площади ожоговой поверхности.
/// Возрастные коэффициенты детей соответствуют приложению 3 постановления
/// Минздрава Республики Беларусь от 02.05.2025 № 40.
/// Для пациентов 15 лет и старше применяется правило девяток.
class BurnAreaCalculatorScreen extends StatefulWidget {
  const BurnAreaCalculatorScreen({super.key});

  @override
  State<BurnAreaCalculatorScreen> createState() =>
      _BurnAreaCalculatorScreenState();
}

class _BurnAreaCalculatorScreenState extends State<BurnAreaCalculatorScreen> {
  static const _ageOptions = <String, String>{
    'under1': 'До 1 года',
    '1to4': '1–4 года',
    '5to9': '5–9 лет',
    '10to14': '10–14 лет',
    '15plus': '15 лет и старше',
  };

  String _ageGroup = '15plus';
  bool _showBack = false;
  final Set<String> _selected = <String>{};

  bool get _adult => _ageGroup == '15plus';

  List<_BurnRegion> get _regions =>
      _adult ? _adultRegions(_showBack) : _childRegions();

  List<_BurnRegion> _adultRegions(bool back) {
    final side = back ? 'back' : 'front';
    final sideLabel = back ? 'задняя' : 'передняя';
    return [
      _BurnRegion('head_$side', 'Голова и шея — $sideLabel поверхность',
          4.5, 'Голова и шея'),
      _BurnRegion('trunk_$side', 'Туловище — $sideLabel поверхность', 18,
          'Туловище'),
      _BurnRegion('arm_left_$side', 'Левая рука — $sideLabel поверхность',
          4.5, 'Левая рука'),
      _BurnRegion('arm_right_$side', 'Правая рука — $sideLabel поверхность',
          4.5, 'Правая рука'),
      _BurnRegion('leg_left_$side', 'Левая нога — $sideLabel поверхность',
          9, 'Левая нога'),
      _BurnRegion('leg_right_$side', 'Правая нога — $sideLabel поверхность',
          9, 'Правая нога'),
      const _BurnRegion('perineum', 'Промежность', 1, 'Промежность'),
    ];
  }

  List<_BurnRegion> _childRegions() {
    final values = switch (_ageGroup) {
      'under1' => const [21.0, 16.0, 16.0, 9.0, 14.0, 1.0],
      '1to4' => const [18.0, 16.0, 16.0, 9.5, 15.0, 1.0],
      '5to9' => const [14.0, 16.0, 16.0, 9.5, 17.0, 1.0],
      _ => const [12.0, 16.0, 16.0, 9.5, 18.0, 1.0],
    };
    return [
      _BurnRegion('head', 'Голова и шея (целиком)', values[0], 'Голова'),
      _BurnRegion('trunk_front', 'Туловище — передняя поверхность',
          values[1], 'Туловище спереди'),
      _BurnRegion('trunk_back', 'Туловище — задняя поверхность',
          values[2], 'Туловище сзади'),
      _BurnRegion('arm_left', 'Левая верхняя конечность (целиком)',
          values[3], 'Левая рука'),
      _BurnRegion('arm_right', 'Правая верхняя конечность (целиком)',
          values[3], 'Правая рука'),
      _BurnRegion('leg_left', 'Левая нижняя конечность (целиком)',
          values[4], 'Левая нога'),
      _BurnRegion('leg_right', 'Правая нижняя конечность (целиком)',
          values[4], 'Правая нога'),
      _BurnRegion('perineum', 'Промежность', values[5], 'Промежность'),
    ];
  }

  List<_BurnRegion> get _allRegions {
    if (!_adult) return _childRegions();
    final unique = <String, _BurnRegion>{};
    for (final region in [..._adultRegions(false), ..._adultRegions(true)]) {
      unique[region.id] = region;
    }
    return unique.values.toList();
  }

  double get _total => _allRegions
      .where((r) => _selected.contains(r.id))
      .fold<double>(0, (sum, r) => sum + r.percent);

  String _percent(double value) =>
      '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1).replaceAll('.', ',')}%';

  void _toggle(String id) {
    setState(() {
      if (_selected.remove(id)) {
      } else {
        _selected.add(id);
      }
    });
  }


  void _reset() {
    setState(() {
      _selected.clear();
    });
  }

  void _changeAge(String? value) {
    if (value == null || value == _ageGroup) return;
    setState(() {
      _ageGroup = value;
      _selected.clear();
      _showBack = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final over = _total > 100.0001;
    // Все области, включая промежность, доступны отдельными кнопками.
    final current = _regions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Площадь ожоговой поверхности'),
        actions: [
          IconButton(
            tooltip: 'Сбросить расчёт',
            onPressed: _reset,
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
        children: [
          _buildResult(theme, over),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('Возраст пациента'),
                  const SizedBox(height: 9),
                  DropdownButtonFormField<String>(
                    value: _ageGroup,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.cake_outlined),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    items: _ageOptions.entries.map((e) =>
                      DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: _changeAge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _adult
                      ? '15 лет и старше: правило девяток. Поверхности тела выбираются отдельно.'
                      : 'Детский возраст: коэффициенты таблицы Ланда—Браудера. Голова и конечности учитываются целиком.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('Отметьте зоны ожога'),
                  const SizedBox(height: 4),
                  Text('Нажимайте на области схемы. Выбранные зоны подсвечиваются.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Спереди'), icon: Icon(Icons.person_outline)),
                      ButtonSegment(value: true, label: Text('Сзади'), icon: Icon(Icons.accessibility_new)),
                    ],
                    selected: {_showBack},
                    onSelectionChanged: (v) => setState(() => _showBack = v.first),
                  ),
                  if (!_adult) ...[
                    const SizedBox(height: 8),
                    Text('У детей голова и конечности выбираются целиком; при переключении вида меняется только поверхность туловища.',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                  const SizedBox(height: 12),
                  Center(
                    child: SizedBox(
                      height: 350,
                      width: 300,
                      child: _BurnBodyDiagram(
                        isBack: _showBack,
                        adult: _adult,
                        selected: _selected,
                        onTap: _toggle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: current.map((r) => _RegionChip(
                      label: '${r.shortName} · ${_percent(r.percent)}',
                      selected: _selected.contains(r.id),
                      onTap: () => _toggle(r.id),
                    )).toList(),
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  const Text('Выбранные зоны', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  if (_selected.isEmpty)
                    Text('Пока ничего не выбрано', style: theme.textTheme.bodySmall)
                  else
                    ..._allRegions.where((r) => _selected.contains(r.id)).map((r) =>
                      _SelectedRegionTile(
                        region: r,
                        onRemove: () => _toggle(r.id),
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('Методика и ограничения'),
                  const SizedBox(height: 8),
                  const Text(
                    'Для взрослых используется правило девяток. Для детей — возрастные коэффициенты приложения 3 постановления № 40. '
                    'Доли головы и конечностей у детей не разделяются на переднюю и заднюю поверхности, поскольку таблица задаёт их целиком. '
                    'Калькулятор определяет только общую площадь ожоговой поверхности. Глубина ожога здесь не классифицируется.',
                    style: TextStyle(fontSize: 12, height: 1.45),
                  ),
                  const SizedBox(height: 8),
                  Text('Источник: постановление Министерства здравоохранения Республики Беларусь от 02.05.2025 № 40, приложения 2 и 3.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult(ThemeData theme, bool over) {
    final cs = theme.colorScheme;
    return Card(
      color: over ? cs.errorContainer : cs.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.analytics_outlined, color: over ? cs.error : cs.primary),
              const SizedBox(width: 8),
              const Text('Результат расчёта', style: TextStyle(fontWeight: FontWeight.w800)),
              const Spacer(),
              TextButton.icon(onPressed: _reset, icon: const Icon(Icons.clear, size: 16), label: const Text('Сбросить')),
            ]),
            const SizedBox(height: 6),
            Text(_percent(_total), style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w900, color: over ? cs.error : cs.onPrimaryContainer)),
            const Text('Общая площадь ожоговой поверхности'),
            const SizedBox(height: 12),
            if (over) ...[
              const SizedBox(height: 10),
              Text('Сумма превышает 100%. Проверьте выбор областей.',
                style: TextStyle(color: cs.error, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
      ),
    );
  }
}

class _BurnRegion {
  final String id;
  final String title;
  final double percent;
  final String shortName;
  const _BurnRegion(this.id, this.title, this.percent, this.shortName);
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800));
}

class _RegionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RegionChip({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    showCheckmark: true,
  );
}

class _SelectedRegionTile extends StatelessWidget {
  final _BurnRegion region;
  final VoidCallback onRemove;
  const _SelectedRegionTile({required this.region, required this.onRemove});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Expanded(child: Text(
        '${region.title} · ${region.percent.toString().replaceAll('.', ',')}%',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      )),
      IconButton(
        tooltip: 'Убрать зону',
        onPressed: onRemove,
        icon: const Icon(Icons.close),
      ),
    ]),
  );
}

/// Схематичная интерактивная карта тела. Зоны выбираются нажатием.
class _BurnBodyDiagram extends StatelessWidget {
  final bool isBack;
  final bool adult;
  final Set<String> selected;
  final ValueChanged<String> onTap;
  const _BurnBodyDiagram({required this.isBack, required this.adult,
    required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final side = isBack ? 'back' : 'front';
    final zones = <_DiagramZone>[
      // Промежность проверяется первой, чтобы туловище не перехватывало нажатие.
      const _DiagramZone('perineum', Rect.fromLTWH(.405, .405, .19, .13)),
      // Голова и шея — одна нормативная область с общей зоной нажатия.
      _DiagramZone(adult ? 'head_$side' : 'head', const Rect.fromLTWH(.385, .02, .23, .205)),
      _DiagramZone('trunk_${isBack ? 'back' : 'front'}', const Rect.fromLTWH(.32, .20, .36, .25)),
      _DiagramZone(adult ? 'arm_left_$side' : 'arm_left', const Rect.fromLTWH(.17, .22, .13, .34)),
      _DiagramZone(adult ? 'arm_right_$side' : 'arm_right', const Rect.fromLTWH(.70, .22, .13, .34)),
      _DiagramZone(adult ? 'leg_left_$side' : 'leg_left', const Rect.fromLTWH(.34, .48, .14, .48)),
      _DiagramZone(adult ? 'leg_right_$side' : 'leg_right', const Rect.fromLTWH(.52, .48, .14, .48)),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (details) {
          final p = details.localPosition;
          final normalized = Offset(p.dx / size.width, p.dy / size.height);
          // Проверяем зоны в порядке объявления: голова и шея должны
          // иметь приоритет над туловищем в области их соприкосновения.
          for (final zone in zones) {
            if (zone.rect.contains(Offset(normalized.dx, normalized.dy))) {
              onTap(zone.id);
              return;
            }
          }
        },
        child: CustomPaint(
          size: size,
          painter: _BodyPainter(zones: zones, selected: selected, adult: adult),
        ),
      );
    });
  }
}

class _DiagramZone {
  final String id;
  final Rect rect;
  const _DiagramZone(this.id, this.rect);
}

class _BodyPainter extends CustomPainter {
  final List<_DiagramZone> zones;
  final Set<String> selected;
  final bool adult;
  _BodyPainter({required this.zones, required this.selected, required this.adult});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width;
    final sy = size.height;
    Rect r(double x, double y, double w, double h) => Rect.fromLTWH(x*sx, y*sy, w*sx, h*sy);
    final outline = Paint()..color = const Color(0xFF64748B)..style = PaintingStyle.stroke..strokeWidth = 1.8;
    final base = Paint()..color = const Color(0xFFE2E8F0);
    final active = Paint()..color = const Color(0xFFF97316);
    final border = Paint()..color = const Color(0xFF94A3B8)..style = PaintingStyle.stroke..strokeWidth = 1.2;

    // Голова и шея — единая выбираемая область по таблице.
    // При выборе региона подсвечиваются и голова, и шея.
    // У взрослых передняя и задняя поверхности головы — разные области.
    // Берём точный ID головы текущего вида, а не startsWith('head_'):
    // иначе выбранная спереди голова ошибочно подсвечивается и сзади.
    final currentHeadId = zones.firstWhere((z) => z.id == 'head' || z.id.startsWith('head_')).id;
    final headSelected = adult
        ? selected.contains(currentHeadId)
        : selected.contains('head');
    final headPaint = headSelected ? active : base;
    final headRect = r(.405, .025, .19, .135);
    final neckRect = r(.455, .145, .09, .075);
    canvas.drawRect(neckRect, headPaint);
    canvas.drawRect(neckRect, outline);
    canvas.drawOval(headRect, headPaint);
    canvas.drawOval(headRect, outline);

    // Туловище
    final trunk = Path()
      ..moveTo(sx*.36, sy*.205)..quadraticBezierTo(sx*.5, sy*.18, sx*.64, sy*.205)
      ..lineTo(sx*.68, sy*.43)..quadraticBezierTo(sx*.5, sy*.47, sx*.32, sy*.43)..close();
    final trunkId = zones.firstWhere((z) => z.id.startsWith('trunk_')).id;
    canvas.drawPath(trunk, selected.contains(trunkId) ? active : base);
    canvas.drawPath(trunk, outline);
    canvas.drawLine(Offset(sx*.5,sy*.22), Offset(sx*.5,sy*.43), border);

    // Промежность — отдельная зона на схеме, 1% по таблице.
    final perineumRect = r(.445, .425, .11, .09);
    final perineumSelected = selected.contains('perineum');
    final perineumPaint = perineumSelected ? active : base;
    canvas.drawRRect(
      RRect.fromRectAndRadius(perineumRect, const Radius.circular(5)),
      perineumPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(perineumRect, const Radius.circular(5)),
      border,
    );

    // Руки и ноги
    void limb(Rect rect, String id, {bool oval = false}) {
      final paint = selected.contains(id) ? active : base;
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(sx*.045));
      if (oval) {
        canvas.drawOval(rect, paint);
        canvas.drawOval(rect, outline);
      } else {
        canvas.drawRRect(rr, paint);
        canvas.drawRRect(rr, outline);
      }
    }
    final leftArm = zones.firstWhere((z) => z.id.startsWith('arm_left')).id;
    final rightArm = zones.firstWhere((z) => z.id.startsWith('arm_right')).id;
    final leftLeg = zones.firstWhere((z) => z.id.startsWith('leg_left')).id;
    final rightLeg = zones.firstWhere((z) => z.id.startsWith('leg_right')).id;
    limb(r(.17,.22,.13,.34), leftArm);
    limb(r(.70,.22,.13,.34), rightArm);
    limb(r(.34,.48,.14,.48), leftLeg);
    limb(r(.52,.48,.14,.48), rightLeg);
    canvas.drawLine(Offset(sx*.41,sy*.68), Offset(sx*.41,sy*.91), border);
    canvas.drawLine(Offset(sx*.59,sy*.68), Offset(sx*.59,sy*.91), border);

    // Подписи сторон
    final tp = TextPainter(textDirection: TextDirection.ltr);
    void label(String text, double x, double y) {
      tp.text = TextSpan(text: text, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600));
      tp.layout();
      tp.paint(canvas, Offset(sx*x, sy*y));
    }
    label(isolateSideLabel(), .02, .02);
    label('ГОЛОВА + ШЕЯ', .66, .07);
    label('ПРОМЕЖНОСТЬ', .59, .44);
    label('ПРАВАЯ', .01, .58);
    label('ЛЕВАЯ', .84, .58);
  }

  String isolateSideLabel() => 'ВИД ${zones.any((z) => z.id.endsWith('_back')) ? 'СЗАДИ' : 'СПЕРЕДИ'}';

  @override
  bool shouldRepaint(covariant _BodyPainter oldDelegate) =>
      oldDelegate.selected != selected || oldDelegate.zones != zones || oldDelegate.adult != adult;
}

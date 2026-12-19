import 'package:flutter/material.dart';
import '../main.dart';
import '../data/scales_data.dart';
import 'calculators_screens.dart';
import 'burn_area_calculator_screen.dart';
import 'local_status_screen.dart';

class ScalesScreen extends StatefulWidget {
  const ScalesScreen({super.key});

  @override
  State<ScalesScreen> createState() => _ScalesScreenState();
}

class _ScalesScreenState extends State<ScalesScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filteredScales = allMedicalScales
        .where((s) =>
            s.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            s.subtitle.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Шкалы и таблицы СМП'),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'О приложении',
              onPressed: () => showAboutAppDialog(context),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(icon: Icon(Icons.calculate), text: 'Шкалы (${allMedicalScales.length})'),
              Tab(icon: Icon(Icons.table_chart), text: 'Таблицы и расчеты'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Поиск шкалы (Глазго, ТЭЛА, Сгарбосса, ХСН...)',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      isDense: true,
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filteredScales.length,
                    itemBuilder: (context, index) {
                      final scale = filteredScales[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red.shade50,
                            child: Icon(Icons.analytics, color: Colors.red.shade700),
                          ),
                          title: Text(scale.title,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${scale.category}\n${scale.subtitle}'),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ScaleDetailScreen(scale: scale),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const TablesAndCalculatorsTab(),
          ],
        ),
      ),
    );
  }
}

class ScaleDetailScreen extends StatefulWidget {
  final MedicalScale scale;
  const ScaleDetailScreen({super.key, required this.scale});

  @override
  State<ScaleDetailScreen> createState() => _ScaleDetailScreenState();
}

class _ScaleDetailScreenState extends State<ScaleDetailScreen> {
  final Map<int, int> _singleChoices = {};
  final Set<int> _checkedBoxes = {};

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.scale.criteria.length; i++) {
      if (widget.scale.criteria[i].isSingleChoice) {
        _singleChoices[i] = widget.scale.criteria[i].options.first.points;
      }
    }
  }

  int get _totalScore {
    int sum = 0;
    _singleChoices.forEach((_, pts) => sum += pts);
    for (final idx in _checkedBoxes) {
      sum += widget.scale.criteria[idx].options.first.points;
    }
    return sum;
  }

  ScaleResultRule? get _currentRule {
    final score = _totalScore;
    for (final rule in widget.scale.rules) {
      if (score >= rule.minScore && score <= rule.maxScore) {
        return rule;
      }
    }
    return widget.scale.rules.isNotEmpty ? widget.scale.rules.last : null;
  }

  @override
  Widget build(BuildContext context) {
    final rule = _currentRule;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scale.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении',
            onPressed: () => showAboutAppDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Сбросить',
            onPressed: () {
              setState(() {
                _checkedBoxes.clear();
                for (int i = 0; i < widget.scale.criteria.length; i++) {
                  if (widget.scale.criteria[i].isSingleChoice) {
                    _singleChoices[i] = widget.scale.criteria[i].options.first.points;
                  }
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (rule != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              color: rule.isCritical ? Colors.red.shade100 : Colors.blue.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Итого: $_totalScore баллов',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: rule.isCritical ? Colors.red.shade900 : Colors.blue.shade900,
                        ),
                      ),
                      if (rule.isCritical)
                        Icon(Icons.warning_amber_rounded, color: Colors.red.shade900, size: 28),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(rule.interpretation,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text('Тактика: ${rule.tactics}', style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: widget.scale.criteria.length,
              itemBuilder: (context, index) {
                final crit = widget.scale.criteria[index];
                if (crit.isSingleChoice) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(crit.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ...crit.options.map((opt) => RadioListTile<int>(
                                title: Text(opt.label, style: const TextStyle(fontSize: 14)),
                                value: opt.points,
                                groupValue: _singleChoices[index],
                                dense: true,
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _singleChoices[index] = val);
                                  }
                                },
                              )),
                        ],
                      ),
                    ),
                  );
                } else {
                  final opt = crit.options.first;
                  final isChecked = _checkedBoxes.contains(index);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      title: Text(crit.title, style: const TextStyle(fontSize: 14)),
                      subtitle: Text(opt.label,
                          style: TextStyle(
                              color: Colors.red.shade700, fontWeight: FontWeight.w600)),
                      value: isChecked,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _checkedBoxes.add(index);
                          } else {
                            _checkedBoxes.remove(index);
                          }
                        });
                      },
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
class TablesAndCalculatorsTab extends StatelessWidget {
  const TablesAndCalculatorsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.indigo.shade50,
              child: Icon(Icons.accessibility_new, color: Colors.indigo.shade700),
            ),
            title: const Text('Интерактивный локальный статус',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text(
                'Конструктор описания травм, ран, ожогов, вывихов и обморожений'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LocalStatusScreen()),
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.red.shade50,
              child: Icon(Icons.favorite, color: Colors.red.shade700),
            ),
            title: const Text('Шоковый индекс Альговера',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Калькулятор • Расчет ШИ, дефицита ОЦК и объема инфузии'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ShockIndexScreen()),
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.shade50,
              child: Icon(Icons.air, color: Colors.blue.shade700),
            ),
            title: const Text('Расчеты кислорода и МОД',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Калькулятор • Остаточный объем О2 в баллоне и МОД ИВЛ'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OxygenCalculatorScreen()),
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.purple.shade50,
              child: Icon(Icons.speed, color: Colors.purple.shade700),
            ),
            title: const Text('Инфузомат (вазопрессоры / инотропы)',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Калькулятор • Расчет скорости в мл/ч и кап/мин'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InfusionCalculatorScreen()),
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange.shade50,
              child: Icon(Icons.child_care, color: Colors.orange.shade700),
            ),
            title: const Text('Детские дозировки (на кг веса)',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Калькулятор • СЛР, анафилаксия, круп, судороги, лихорадка'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PediatricDosesScreen()),
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.deepOrange.shade50,
              child: Icon(Icons.local_fire_department,
                  color: Colors.deepOrange.shade700),
            ),
            title: const Text('Площадь ожоговой поверхности',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text(
                'Калькулятор • Правило девяток и таблица Ланда—Браудера'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const BurnAreaCalculatorScreen()),
            ),
          ),
        ),
        ...allMedicalTables.map((table) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.teal.shade50,
                  child: Icon(Icons.table_chart, color: Colors.teal.shade700),
                ),
                title: Text(table.title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Таблица • ${table.subtitle}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => TableDetailScreen(table: table)),
                ),
              ),
            )),
      ],
    );
  }
}

class TableDetailScreen extends StatelessWidget {
  final MedicalTableInfo table;
  const TableDetailScreen({super.key, required this.table});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(table.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении',
            onPressed: () => showAboutAppDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text(table.subtitle,
              style: const TextStyle(fontSize: 15, color: Colors.grey)),
          const SizedBox(height: 12),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16,
                columns: table.headers
                    .map((h) => DataColumn(
                        label: Text(h,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold))))
                    .toList(),
                rows: table.rows
                    .map((r) => DataRow(
                        cells: r.map((cell) => DataCell(Text(cell))).toList()))
                    .toList(),
              ),
            ),
          ),
          if (table.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(table.note,
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.red.shade900,
                        fontWeight: FontWeight.w500)),
              ),
            ),
        ],
      ),
    );
  }
}

class ShockIndexScreen extends StatefulWidget {
  const ShockIndexScreen({super.key});

  @override
  State<ShockIndexScreen> createState() => _ShockIndexScreenState();
}

class _ShockIndexScreenState extends State<ShockIndexScreen> {
  final _hrController = TextEditingController(text: '100');
  final _sbpController = TextEditingController(text: '100');

  @override
  void dispose() {
    _hrController.dispose();
    _sbpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hr = double.tryParse(_hrController.text) ?? 0;
    final sbp = double.tryParse(_sbpController.text) ?? 0;
    final double shockIndex = (sbp > 0) ? (hr / sbp) : 0;

    String shockDegree = 'Введите ЧСС и САД';
    String bloodLoss = '—';
    String infusionVolume = '—';
    bool isCritical = false;

    if (sbp > 0 && hr > 0) {
      if (shockIndex <= 0.7) {
        shockDegree = 'Норма (0,5–0,7) — признаков шока нет';
        bloodLoss = 'До 10% ОЦК (< 500 мл)';
        infusionVolume = 'Поддерживающая инфузия по показаниям';
      } else if (shockIndex <= 0.9) {
        shockDegree = 'Шок I ст. / компенсированная кровопотеря (0,8–0,9)';
        bloodLoss = '15–20% ОЦК (750–1000 мл)';
        infusionVolume = 'Кристаллоиды 1000–1500 мл в/в';
      } else if (shockIndex <= 1.4) {
        shockDegree = 'Шок II степени (1,0–1,4)';
        bloodLoss = '20–30% ОЦК (1000–1500 мл)';
        infusionVolume = 'Кристаллоиды + коллоиды 2000–2500 мл в/в струйно';
        isCritical = true;
      } else {
        shockDegree = 'Шок III–IV степени (≥ 1,5) — ТЯЖЕЛЫЙ ШОК!';
        bloodLoss = '> 35–40% ОЦК (> 1500–2000 мл)';
        infusionVolume =
            '≥ 2500–3000 мл в 2 вены + Норэпинефрин + Транексамовая кислота 1 г (Постановление № 100)';
        isCritical = true;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Шоковый индекс Альговера'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении',
            onPressed: () => showAboutAppDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text('Формула: ШИ = ЧСС / Систолическое АД',
              style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _hrController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'ЧСС (уд/мин)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _sbpController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'САД (мм рт. ст.)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isCritical ? Colors.red.shade50 : Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Индекс Альговера: ${shockIndex.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: isCritical
                          ? Colors.red.shade900
                          : Colors.green.shade900,
                    )),
                const SizedBox(height: 8),
                Text('Оценка: $shockDegree',
                    style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 4),
                Text('Дефицит ОЦК: $bloodLoss',
                    style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 8),
                Text('Инфузия: $infusionVolume',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class OxygenCalculatorScreen extends StatefulWidget {
  const OxygenCalculatorScreen({super.key});

  @override
  State<OxygenCalculatorScreen> createState() => _OxygenCalculatorScreenState();
}

class _OxygenCalculatorScreenState extends State<OxygenCalculatorScreen> {
  final _tankVolController = TextEditingController(text: '10');
  final _pressureController = TextEditingController(text: '150');
  final _weightController = TextEditingController(text: '70');
  bool _isMpa = false; // false = бар / атм / кгс/см², true = МПа (×10)
  bool _subtractReserve = true; // вычитать 10 бар неснижаемого остатка

  @override
  void dispose() {
    _tankVolController.dispose();
    _pressureController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tankVol = double.tryParse(_tankVolController.text) ?? 0;
    final pressureRaw = double.tryParse(_pressureController.text) ?? 0;
    final weight = double.tryParse(_weightController.text) ?? 0;

    // 1 МПа = 10 бар (атм, кгс/см²)
    final double pressureBar = _isMpa ? (pressureRaw * 10) : pressureRaw;
    final double workingPressure = _subtractReserve
        ? (pressureBar > 10 ? pressureBar - 10 : 0)
        : pressureBar;
    final double oxygenLiters = tankVol * workingPressure;

    // Классическая формула Дарбиняна: Вес / 10 + 1 (и + 2 с учетом мертвого пространства маски)
    final double modClassic = (weight > 0) ? (weight / 10 + 1) : 0;
    final double modMask = (weight > 0) ? (weight / 10 + 2) : 0;

    final double minByClassic =
        (modClassic > 0) ? (oxygenLiters / modClassic) : 0;
    final double minByMask = (modMask > 0) ? (oxygenLiters / modMask) : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Расчеты кислорода и МОД'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении',
            onPressed: () => showAboutAppDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const Text(
            'МОД (Дарбинян) = Вес / 10 + 1 (или + 2 для маски)',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tankVolController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Объем баллона (л)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _pressureController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _isMpa ? 'Давление (МПа)' : 'Давление (бар/атм)',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Бар / атм / кгс/см²')),
              ButtonSegment(value: true, label: Text('МПа (×10)')),
            ],
            selected: {_isMpa},
            onSelectionChanged: (val) => setState(() => _isMpa = val.first),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Вычитать неснижаемый остаток (10 бар)',
                style: TextStyle(fontSize: 14)),
            value: _subtractReserve,
            onChanged: (val) => setState(() => _subtractReserve = val),
          ),
          TextField(
            controller: _weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Вес пациента (кг)',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    'Рабочий запас О2: ${oxygenLiters.toStringAsFixed(0)} л (при ${workingPressure.toStringAsFixed(0)} бар)',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 17)),
                const Divider(height: 18),
                Text(
                    'МОД классический / поток ротаметра: ${modClassic.toStringAsFixed(1)} л/мин',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                Text(
                    '→ Хватит на: ${minByClassic.toStringAsFixed(0)} мин (~${(minByClassic / 60).toStringAsFixed(1)} ч)',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.blue.shade900)),
                const SizedBox(height: 8),
                Text(
                    'МОД с маской (Вес/10 + 2): ${modMask.toStringAsFixed(1)} л/мин',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(
                    '→ Хватит на: ${minByMask.toStringAsFixed(0)} мин (~${(minByMask / 60).toStringAsFixed(1)} ч)',
                    style: const TextStyle(fontSize: 14)),
                const Divider(height: 18),
                Text(
                    'Дыхательный объем ИВЛ (6–8 мл/кг): ${(weight * 6).toStringAsFixed(0)}–${(weight * 8).toStringAsFixed(0)} мл',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

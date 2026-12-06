import 'package:flutter/material.dart';

class InfusionPreset {
  final String name;
  final double mgInSyringe; // мг препарата в шприце/флаконе
  final double volumeMl; // общий объем раствора (мл)
  final double defaultDose; // стартовая доза
  final bool isPerKgMin; // true = мкг/кг/мин, false = мкг/мин
  final String hint;

  const InfusionPreset({
    required this.name,
    required this.mgInSyringe,
    required this.volumeMl,
    required this.defaultDose,
    required this.isPerKgMin,
    required this.hint,
  });
}

const List<InfusionPreset> _infusionPresets = [
  InfusionPreset(
    name: 'Норэпинефрин (Норадреналин)',
    mgInSyringe: 8, // 4 мл 0,2% (2 мг/мл) = 8 мг
    volumeMl: 50,
    defaultDose: 0.1,
    isPerKgMin: true,
    hint: '4 мл 0,2% (8 мг) до 50 мл NaCl 0,9% (конц. 160 мкг/мл). Доза: 0,05–0,5 мкг/кг/мин (Постановление № 100 / № 46).',
  ),
  InfusionPreset(
    name: 'Допамин (Дофамин)',
    mgInSyringe: 200, // 5 мл 4% (40 мг/мл) = 200 мг
    volumeMl: 50,
    defaultDose: 5.0,
    isPerKgMin: true,
    hint: '5 мл 4% (200 мг) до 50 мл (4000 мкг/мл). 2–10 мкг/кг/мин — инотропный; > 10 — вазопрессорный (Постановление № 46).',
  ),
  InfusionPreset(
    name: 'Добутамин',
    mgInSyringe: 250,
    volumeMl: 50,
    defaultDose: 5.0,
    isPerKgMin: true,
    hint: '250 мг до 50 мл (5000 мкг/мл). Доза: 2,5–20 (до 40) мкг/кг/мин при кардиогенном шоке (Постановление № 46).',
  ),
  InfusionPreset(
    name: 'Эпинефрин (Адреналин)',
    mgInSyringe: 5, // ~3 мл 0,18% (1,82 мг/мл) ≈ 5,46 мг (или 5 мг)
    volumeMl: 50,
    defaultDose: 0.1,
    isPerKgMin: true,
    hint: '5 мг до 50 мл (100 мкг/мл). Доза: 0,05–0,5 мкг/кг/мин (или 1–10 мкг/мин) при рефрактерном шоке (Постановление № 46).',
  ),
  InfusionPreset(
    name: 'Нитроглицерин (Глицерил тринитрат)',
    mgInSyringe: 10, // 10 мг в 50 мл
    volumeMl: 50,
    defaultDose: 20,
    isPerKgMin: false,
    hint: '10 мг (1 мл 1% или 2 мл 0,5%) до 50 мл (200 мкг/мл). Старт 10–20 мкг/мин, шаг +10–25 мкг/мин (Постановление № 46).',
  ),
];

class InfusionCalculatorScreen extends StatefulWidget {
  const InfusionCalculatorScreen({super.key});

  @override
  State<InfusionCalculatorScreen> createState() =>
      _InfusionCalculatorScreenState();
}

class _InfusionCalculatorScreenState extends State<InfusionCalculatorScreen> {
  InfusionPreset _selected = _infusionPresets.first;
  final _weightCtrl = TextEditingController(text: '70');
  final _mgCtrl = TextEditingController(text: '8');
  final _volCtrl = TextEditingController(text: '50');
  final _doseCtrl = TextEditingController(text: '0.1');

  void _applyPreset(InfusionPreset preset) {
    setState(() {
      _selected = preset;
      _mgCtrl.text = preset.mgInSyringe.toString();
      _volCtrl.text = preset.volumeMl.toString();
      _doseCtrl.text = preset.defaultDose.toString();
    });
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _mgCtrl.dispose();
    _volCtrl.dispose();
    _doseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weight = double.tryParse(_weightCtrl.text.replaceAll(',', '.')) ?? 0;
    final mg = double.tryParse(_mgCtrl.text.replaceAll(',', '.')) ?? 0;
    final vol = double.tryParse(_volCtrl.text.replaceAll(',', '.')) ?? 0;
    final dose = double.tryParse(_doseCtrl.text.replaceAll(',', '.')) ?? 0;

    // Концентрация в мкг/мл = (мг * 1000) / объем (мл)
    final double concMcgPerMl = (vol > 0) ? ((mg * 1000) / vol) : 0;

    // Расход в мкг/час
    final double mcgPerHour = _selected.isPerKgMin
        ? (dose * weight * 60)
        : (dose * 60);

    // Скорость инфузомата в мл/час
    final double rateMlPerHour =
        (concMcgPerMl > 0) ? (mcgPerHour / concMcgPerMl) : 0;

    // Скорость в каплях/мин для обычной капельницы (20 капель = 1 мл)
    final double dropsPerMin = (rateMlPerHour * 20) / 60;

    return Scaffold(
      appBar: AppBar(title: const Text('Инфузомат (вазопрессоры)')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          DropdownButtonFormField<InfusionPreset>(
            value: _selected,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Выберите препарат (пресет)',
              border: OutlineInputBorder(),
            ),
            items: _infusionPresets
                .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                .toList(),
            onChanged: (val) {
              if (val != null) _applyPreset(val);
            },
          ),
          const SizedBox(height: 8),
          Text(_selected.hint,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          const SizedBox(height: 12),
          Row(
            children: [
              if (_selected.isPerKgMin) ...[
                Expanded(
                  child: TextField(
                    controller: _weightCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Вес (кг)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: _doseCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: _selected.isPerKgMin
                        ? 'Доза (мкг/кг/мин)'
                        : 'Доза (мкг/мин)',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _mgCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Препарат в шприце (мг)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _volCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Объем раствора (мл)',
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
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Скорость инфузомата: ${rateMlPerHour.toStringAsFixed(1)} мл/час',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.red.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Для обычной системы: ~${dropsPerMin.toStringAsFixed(0)} кап/мин (20 кап = 1 мл)',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const Divider(height: 18),
                Text(
                  'Концентрация раствора: ${concMcgPerMl.toStringAsFixed(0)} мкг/мл',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'Суммарная подача: ${mcgPerHour.toStringAsFixed(0)} мкг/час (${(mcgPerHour / 1000).toStringAsFixed(2)} мг/час)',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class PediatricDosesScreen extends StatefulWidget {
  const PediatricDosesScreen({super.key});

  @override
  State<PediatricDosesScreen> createState() => _PediatricDosesScreenState();
}

class _PediatricDosesScreenState extends State<PediatricDosesScreen> {
  final _weightCtrl = TextEditingController(text: '15');
  final _ageCtrl = TextEditingController(text: '3');

  @override
  void dispose() {
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = double.tryParse(_weightCtrl.text.replaceAll(',', '.')) ?? 0;
    final age = double.tryParse(_ageCtrl.text.replaceAll(',', '.')) ?? 0;

    // Расчеты по весу (с ограничением максимальных взрослых доз)
    final double epiCprMg = (w * 0.01).clamp(0, 1.0); // 0,01 мг/кг (0,1 мл/кг р-ра 1:10000)
    final double epiAnaphMg = (w * 0.01).clamp(0, 0.5); // 0,01 мг/кг в/м (макс 0,5 мг)
    final double diazepamMg = (w * 0.3).clamp(0, 10.0); // 0,2-0,5 мг/кг (в среднем 0,3 мг/кг), макс 10 мг
    final double diazepamMl = diazepamMg / 5.0; // р-р 0,5% = 5 мг/мл
    final double predMg = (w * 2.0).clamp(0, 60.0); // 1-2 мг/кг (макс 60 мг)
    final double dexaMg = (w * 0.3).clamp(0, 8.0); // 0,15-0,6 мг/кг (круп/отек 0,3-0,6 мг/кг)
    final double paracetamolMg = (w * 15.0).clamp(0, 1000.0); // 15 мг/кг разово
    final double ibuprofenMg = (w * 10.0).clamp(0, 400.0); // 5-10 мг/кг разово
    final double metamizoleMl = (w * 0.02).clamp(0, 2.0); // 50% р-р: 0,1 мл на год жизни или 10 мг/кг (0,02 мл/кг)
    final double chloropyramineMl = (w * 0.015).clamp(0, 1.0); // 2% р-р: 0,015-0,02 мл/кг (макс 1 мл)
    final double bolusMl = (w * 20.0).clamp(0, 1000.0); // 20 мл/кг кристаллоидов при шоке
    final double defibJ = (w * 4.0).clamp(0, 200.0); // 4 Дж/кг при ФЖ/ЖТ

    // Размер ЭТТ без манжеты = возраст / 4 + 4 (с манжетой = возраст / 4 + 3.5)
    final double ettSize = (age > 0) ? (age / 4 + 4.0) : 3.5;
    final double ettDepth = ettSize * 3;

    return Scaffold(
      appBar: AppBar(title: const Text('Детские дозировки (на кг веса)')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _weightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Вес ребенка (кг)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _ageCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Возраст (лет)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDoseCard(
            title: 'Реанимация и шок (Постановление № 99 / № 100)',
            color: Colors.red.shade50,
            items: [
              'Эпинефрин при СЛР (0,01 мг/кг): ${epiCprMg.toStringAsFixed(2)} мг в/в (0,1 мл/кг разведения 1:10 000 = ${(w * 0.1).clamp(0, 10).toStringAsFixed(1)} мл)',
              'Дефибрилляция при ФЖ/ЖТ (4 Дж/кг): ${defibJ.toStringAsFixed(0)} Дж',
              'Болюс кристаллоидов при шоке (20 мл/кг): ${bolusMl.toStringAsFixed(0)} мл NaCl 0,9% за 10–20 мин',
              'ЭТТ без манжеты (Возраст/4 + 4): ${ettSize.toStringAsFixed(1)} мм (с манжетой: ${(ettSize - 0.5).toStringAsFixed(1)} мм), глубина у угла рта: ${ettDepth.toStringAsFixed(0)} см',
            ],
          ),
          const SizedBox(height: 10),
          _buildDoseCard(
            title: 'Анафилаксия, круп, судороги',
            color: Colors.orange.shade50,
            items: [
              'Эпинефрин при анафилаксии (0,01 мг/кг в/м): ${epiAnaphMg.toStringAsFixed(2)} мг (= ${(epiAnaphMg / 1.82).toStringAsFixed(2)} мл р-ра 0,18%)',
              'Диазепам при судорогах (0,3 мг/кг в/в или ректально): ${diazepamMg.toStringAsFixed(1)} мг (= ${diazepamMl.toStringAsFixed(2)} мл р-ра 0,5%)',
              'Преднизолон (2 мг/кг в/в, в/м): ${predMg.toStringAsFixed(0)} мг (= ${(predMg / 30).toStringAsFixed(1)} мл р-ра 30 мг/мл)',
              'Дексаметазон при крупе (0,3–0,6 мг/кг): ${dexaMg.toStringAsFixed(1)} мг (до ${(w * 0.6).clamp(0, 12).toStringAsFixed(1)} мг)',
              'Хлоропирамин 2% (0,015 мл/кг в/м): ${chloropyramineMl.toStringAsFixed(2)} мл',
            ],
          ),
          const SizedBox(height: 10),
          _buildDoseCard(
            title: 'Жаропонижающие и обезболивающие',
            color: Colors.blue.shade50,
            items: [
              'Парацетамол внутрь/ректально (15 мг/кг): ${paracetamolMg.toStringAsFixed(0)} мг (макс. 60 мг/кг/сут)',
              'Ибупрофен внутрь (10 мг/кг, с 3 мес): ${ibuprofenMg.toStringAsFixed(0)} мг (макс. 30 мг/кг/сут)',
              'Метамизол 50% в/м, в/в (10 мг/кг = 0,02 мл/кг): ${metamizoleMl.toStringAsFixed(2)} мл',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDoseCard({
    required String title,
    required Color color,
    required List<String> items,
  }) {
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const Divider(),
            ...items.map((text) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• $text', style: const TextStyle(fontSize: 14)),
                )),
          ],
        ),
      ),
    );
  }
}

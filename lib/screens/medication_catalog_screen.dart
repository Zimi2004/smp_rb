import 'package:flutter/material.dart';

class MedicationCatalogScreen extends StatefulWidget {
  final List<String> sourceParts;
  const MedicationCatalogScreen({super.key, required this.sourceParts});

  @override
  State<MedicationCatalogScreen> createState() => _MedicationCatalogScreenState();
}

class _MedicationCatalogScreenState extends State<MedicationCatalogScreen> {
  final _search = TextEditingController();
  late final List<_DrugRow> _rows;

  @override
  void initState() {
    super.initState();
    final source = widget.sourceParts.join('\n');
    final starts = RegExp(r'^\s*(\d{1,2}\.\d{1,2})\s+', multiLine: true).allMatches(source).toList();
    _rows = [];
    for (var i = 0; i < starts.length; i++) {
      final a = starts[i].start;
      final b = i + 1 < starts.length ? starts[i + 1].start : source.length;
      final raw = source.substring(a, b).trim();
      final code = starts[i].group(1)!;
      final first = raw.split('\n').first.trim();
      final name = first.replaceFirst(RegExp('^' + RegExp.escape(code) + r'\s*'), '').trim();
      if (name.isNotEmpty) _rows.add(_DrugRow(code, name, raw));
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final rows = _rows.where((r) => q.isEmpty || r.name.toLowerCase().contains(q) || r.source.toLowerCase().contains(q) || r.code.contains(q)).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Препараты • приложение 4'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Поиск препарата',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: rows.length,
        separatorBuilder: (_, __) => const SizedBox(height: 6),
        itemBuilder: (context, i) => Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.medication_outlined)),
            title: Text(rows[i].name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Открыть препарат, возраст и массу пациента'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _DrugDetail(row: rows[i]))),
          ),
        ),
      ),
    );
  }
}

class _DrugRow {
  final String code, name, source;
  const _DrugRow(this.code, this.name, this.source);
}

class _DrugDetail extends StatefulWidget {
  final _DrugRow row;
  const _DrugDetail({required this.row});
  @override
  State<_DrugDetail> createState() => _DrugDetailState();
}

class _DrugDetailState extends State<_DrugDetail> {
  final _age = TextEditingController();
  final _weight = TextEditingController();

  @override
  void dispose() {
    _age.dispose();
    _weight.dispose();
    super.dispose();
  }

  double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

  String _result() {
    final age = _parse(_age.text);
    final weight = _parse(_weight.text);
    if (age == null || age < 0 || age > 120) return 'Введите корректный возраст в годах.';
    if (weight == null || weight <= 0 || weight > 300) return 'Введите корректную массу тела в кг.';
    final matches = RegExp(r'(\d+(?:[.,]\d+)?)(?:\s*[–-]\s*(\d+(?:[.,]\d+)?))?\s*(мг|мкг|ЕД)\s*/\s*кг(\s*/\s*(сут|ч))?', caseSensitive: false).allMatches(widget.row.source).toList();
    if (matches.length != 1) return 'Автоматический расчёт не включён: в строке несколько дозовых режимов или формула неоднозначна. Сверьте возрастную ветку и исходную дозировку ниже.';
    final m = matches.single;
    final lo = _parse(m.group(1)!);
    final hi = m.group(2) == null ? lo : _parse(m.group(2)!);
    if (lo == null || hi == null) return 'Не удалось безопасно разобрать дозовую формулу.';
    final unit = m.group(3)!;
    final period = m.group(5);
    final lowDose = lo * weight;
    final highDose = hi * weight;
    final dose = lo == hi
        ? '${lowDose.toStringAsFixed(2)} $unit'
        : '${lowDose.toStringAsFixed(2)}–${highDose.toStringAsFixed(2)} $unit';
    final hasMax = RegExp(r'макс\.?|максимальн', caseSensitive: false).hasMatch(widget.row.source);
    return 'Расчёт по найденной формуле: $dose${period == 'сут' ? ' в сутки' : period == 'ч' ? ' в час' : ''}.'
        '${hasMax ? ' В строке также есть максимальная доза — ограничение не применено автоматически, проверьте его вручную.' : ' Проверьте возрастные ограничения, кратность и разовую/суточную схему.'}';
  }

  @override
  Widget build(BuildContext context) {
    final result = _result();
    return Scaffold(
      appBar: AppBar(title: Text(widget.row.name, maxLines: 2, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Данные пациента', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                const Text('Возраст нужен для сверки возрастной строки протокола: приложение не выбирает возрастную ветку автоматически.', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 10),
                TextField(controller: _age, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Возраст, лет', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _weight, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Масса тела, кг', border: OutlineInputBorder())),
                const SizedBox(height: 14),
                Text('Результат', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                SelectableText(result, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ]),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Исходная дозировка из постановления', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SelectableText(widget.row.source, style: const TextStyle(height: 1.45)),
              ]),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.amber.withOpacity(0.16), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber)),
            child: const Text('Справочный расчёт по тексту приложения 4, не назначение. Объём в мл не рассчитывается без подтверждённой концентрации выбранной формы. Перед введением обязательно проверьте возрастную ветку, показания, противопоказания, максимальную дозу, кратность и путь введения. Если схема неоднозначна — не используйте автоматический результат.', style: TextStyle(height: 1.4)),
          ),
        ],
      ),
    );
  }
}

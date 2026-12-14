import 'package:flutter/material.dart';

import '../data/protocol_model.dart';

/// Рабочий читатель. Исходные строки протокола не редактируются.
class ClinicalProtocolReaderScreen extends StatelessWidget {
  final ProtocolItem protocol;

  const ClinicalProtocolReaderScreen({super.key, required this.protocol});

  static const _tabs = <Tab>[
    Tab(icon: Icon(Icons.dashboard_outlined), text: 'Обзор'),
    Tab(icon: Icon(Icons.fact_check_outlined), text: 'Критерии'),
    Tab(icon: Icon(Icons.route_outlined), text: 'Алгоритм'),
    Tab(icon: Icon(Icons.medication_outlined), text: 'Лекарства'),
    Tab(icon: Icon(Icons.monitor_heart_outlined), text: 'Контроль'),
    Tab(icon: Icon(Icons.subject_outlined), text: 'Весь текст'),
  ];

  static final _criteriaPattern = RegExp(
    r'критер|показан|признак|диагност|оценк|шкг|rass|сад|чдд|spo2|глюкоз|пульс|сатурац|гипотенз|порог|менее|более|мм рт|ммоль|уд/мин|в/мин',
    caseSensitive: false,
  );

  static final _controlPattern = RegExp(
    r'контрол|монитор|наблюд|повтор|динамик|измер|каждые|через\s+\d|непрерыв|spo2|экг|\bад\b|чсс|чдд|диурез|водн.{0,8}баланс|термометр',
    caseSensitive: false,
  );

  List<_MedicineExcerpt> _medicineExcerpts() {
    final result = <_MedicineExcerpt>[];
    for (final step in protocol.steps) {
      final lines = step.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (!line.contains('💉') && !line.contains('💊')) continue;
        var detail = '';
        for (var j = i + 1; j < lines.length; j++) {
          if (lines[j].trim().isNotEmpty) {
            detail = lines[j].trim();
            break;
          }
        }
        result.add(_MedicineExcerpt(title: line, detail: detail));
      }
    }
    return result;
  }

  List<int> _matchingSteps(RegExp pattern) {
    return [
      for (var i = 0; i < protocol.steps.length; i++)
        if (pattern.hasMatch(protocol.steps[i])) i,
    ];
  }

  String _stepHeading(String value) {
    final first = value.split('\n').map((s) => s.trim()).firstWhere(
      (s) => s.isNotEmpty,
      orElse: () => 'Этап',
    );
    return first.replaceFirst(RegExp(r'^🔷\s*'), '');
  }

  Widget _sectionTitle(BuildContext context, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          )),
        ],
      ),
    );
  }

  Widget _stepCard(BuildContext context, int index) {
    final text = protocol.steps[index];
    final lines = text.split('\n');
    final firstIndex = lines.indexWhere((line) => line.trim().isNotEmpty);
    final heading = firstIndex < 0
        ? 'Этап ${index + 1}'
        : lines[firstIndex].trim().replaceFirst(RegExp(r'^🔷\s*'), '');
    final body = firstIndex < 0
        ? ''
        : lines.skip(firstIndex + 1).join('\n').trim();

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 5, 12, 7),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 15,
                  child: Text('${index + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 11),
                Expanded(child: Text(heading, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.35))),
              ],
            ),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 12),
              SelectableText(body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.55)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statCard(BuildContext context, IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          children: [
            Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 5),
            Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }

  Widget _buildOverview(BuildContext context) {
    final medicineCount = protocol.medications.length + _medicineExcerpts().length;
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(12, 14, 12, 8),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(protocol.category.toUpperCase(), style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              )),
              const SizedBox(height: 9),
              Text(protocol.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
                height: 1.25,
              )),
              if (protocol.mkbCode != null) ...[
                const SizedBox(height: 12),
                Text('МКБ-10: ${protocol.mkbCode}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              _statCard(context, Icons.list_alt, '${protocol.steps.length}', 'этапов'),
              const SizedBox(width: 8),
              _statCard(context, Icons.medication_outlined, '$medicineCount', 'лек. фрагментов'),
              const SizedBox(width: 8),
              _statCard(context, Icons.warning_amber_outlined, protocol.warning == null ? '0' : '1', 'предупреждений'),
            ],
          ),
        ),
        if (protocol.warning != null)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
                const SizedBox(width: 10),
                Expanded(child: SelectableText(protocol.warning!, style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                ))),
              ],
            ),
          ),
        _sectionTitle(context, 'Содержание записи', 'Выберите этап для перехода к алгоритму.'),
        ...List.generate(protocol.steps.length, (index) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          leading: CircleAvatar(radius: 16, child: Text('${index + 1}', style: const TextStyle(fontSize: 12))),
          title: Text(_stepHeading(protocol.steps[index]), maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => DefaultTabController.of(context).animateTo(2),
        )),
      ],
    );
  }

  Widget _buildStepCollection(BuildContext context, List<int> indices, String title, String description) {
    if (indices.isEmpty) {
      return Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.search_off, size: 38),
          const SizedBox(height: 10),
          Text('Подходящие фрагменты не найдены', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 5),
          const Text('Полная запись доступна во вкладке «Весь текст».', textAlign: TextAlign.center),
        ]),
      ));
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionTitle(context, title, description),
        ...indices.map((index) => _stepCard(context, index)),
      ],
    );
  }

  Widget _buildMedicines(BuildContext context) {
    final excerpts = _medicineExcerpts();
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionTitle(context, 'Лекарственные назначения', 'Фрагменты выделены из исходного текста автоматически. Формулировки и дозировки не редактируются.'),
        if (protocol.medicationNotice != null)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
            child: SelectableText(protocol.medicationNotice!),
          ),
        if (protocol.medications.isNotEmpty)
          ...protocol.medications.map((medication) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: ExpansionTile(
              leading: const Icon(Icons.medication),
              title: Text(medication.name, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('Открыть дозировку и примечание'),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                Align(alignment: Alignment.centerLeft, child: SelectableText(medication.dose)),
                if (medication.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerLeft, child: SelectableText(medication.note)),
                ],
              ],
            ),
          )),
        if (protocol.medications.isEmpty && excerpts.isNotEmpty)
          ...excerpts.map((item) => Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.medication_outlined),
                  const SizedBox(width: 9),
                  Expanded(child: SelectableText(item.title, style: const TextStyle(fontWeight: FontWeight.w800, height: 1.4))),
                ]),
                if (item.detail.isNotEmpty) ...[
                  const Divider(height: 20),
                  SelectableText(item.detail, style: const TextStyle(height: 1.5)),
                ],
              ]),
            ),
          )),
        if (protocol.medications.isEmpty && excerpts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Отдельные лекарственные карточки для этой записи пока не заведены. Назначения остаются в исходных этапах алгоритма.', textAlign: TextAlign.center),
          ),
      ],
    );
  }

  Widget _buildAllText(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(protocol.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('${protocol.orderTitle} • ${protocol.category}', style: Theme.of(context).textTheme.bodySmall),
        const Divider(height: 24),
        for (var i = 0; i < protocol.steps.length; i++) ...[
          SelectableText(protocol.steps[i], style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.55)),
          if (i != protocol.steps.length - 1) const Divider(height: 28),
        ],
        if (protocol.medicationNotice != null) ...[
          const Divider(height: 28),
          SelectableText(protocol.medicationNotice!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w700)),
        ],
        if (protocol.warning != null) ...[
          const Divider(height: 28),
          SelectableText(protocol.warning!, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w800)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final criteria = _matchingSteps(_criteriaPattern);
    final control = _matchingSteps(_controlPattern);
    return DefaultTabController(
      length: _tabs.length,
      child: Builder(builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text(protocol.category, maxLines: 1, overflow: TextOverflow.ellipsis),
          bottom: const TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: _tabs),
        ),
        body: SelectionArea(child: TabBarView(children: [
          _buildOverview(context),
          _buildStepCollection(context, criteria, 'Критерии и оценка', 'Подборка этапов с критериями, признаками, диагностическими показателями и пороговыми значениями. Полная запись — во вкладке «Весь текст».'),
          ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              _sectionTitle(context, 'Алгоритм действий', 'Все этапы в исходном порядке. Текст не сокращён и не перефразирован.'),
              ...List.generate(protocol.steps.length, (index) => _stepCard(context, index)),
              if (protocol.imageAsset != null)
                Padding(padding: const EdgeInsets.all(12), child: InteractiveViewer(
                  minScale: 1, maxScale: 4,
                  child: Image.asset(protocol.imageAsset!, fit: BoxFit.contain),
                )),
            ],
          ),
          _buildMedicines(context),
          _buildStepCollection(context, control, 'Мониторинг и контроль', 'Подборка этапов с упоминанием наблюдения, мониторинга и контрольных параметров. Сверяйте с полной записью.'),
          _buildAllText(context),
        ])),
      )),
    );
  }
}

class _MedicineExcerpt {
  final String title;
  final String detail;
  const _MedicineExcerpt({required this.title, required this.detail});
}

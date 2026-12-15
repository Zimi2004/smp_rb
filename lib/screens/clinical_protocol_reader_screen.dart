import 'package:flutter/material.dart';

import '../data/protocol_model.dart';

/// Рабочий читатель. Исходные строки протокола не редактируются.
class ClinicalProtocolReaderScreen extends StatefulWidget {
  final ProtocolItem protocol;

  const ClinicalProtocolReaderScreen({super.key, required this.protocol});

  @override
  State<ClinicalProtocolReaderScreen> createState() => _ClinicalProtocolReaderScreenState();
}

class _ClinicalProtocolReaderScreenState extends State<ClinicalProtocolReaderScreen> {
  ProtocolItem get protocol => widget.protocol;
  final ScrollController _algorithmController = ScrollController();
  final Map<int, GlobalKey> _stepKeys = {};

  @override
  void dispose() {
    _algorithmController.dispose();
    super.dispose();
  }

  Future<void> _openStep(int index) async {
    if (index < 0 || index >= protocol.steps.length) return;

    // Сначала открываем вкладку, затем ждём, пока TabBarView построит её
    // содержимое. Карточки алгоритма размещены в Column, а не в ленивом
    // ListView: GlobalKey существует даже у ещё не видимых пунктов.
    DefaultTabController.of(context).animateTo(1);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final targetContext = _stepKeys[index]?.currentContext;
    if (targetContext == null) {
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted) return;

    final resolvedContext = _stepKeys[index]?.currentContext;
    if (resolvedContext == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось найти выбранный раздел. Повторите нажатие.')),
      );
      return;
    }

    await Scrollable.ensureVisible(
      resolvedContext,
      alignment: 0.38,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeInOut,
    );
  }

  static const _tabs = <Tab>[
    Tab(icon: Icon(Icons.dashboard_outlined), text: 'Обзор'),
    Tab(icon: Icon(Icons.route_outlined), text: 'Алгоритм'),
    Tab(icon: Icon(Icons.medication_outlined), text: 'Лекарства'),
    Tab(icon: Icon(Icons.picture_as_pdf_outlined), text: 'Оригинал приказа'),
  ];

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
      key: _stepKeys.putIfAbsent(index, () => GlobalKey()),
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
    final medicineCount = protocol.medications.isNotEmpty
        ? protocol.medications.length
        : _medicineExcerpts().length;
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
              _statCard(context, Icons.medication_outlined, '$medicineCount', 'препаратов'),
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
        _sectionTitle(context, 'Содержание записи', 'Выберите раздел, чтобы открыть его полный текст.'),
        ...List.generate(protocol.steps.length, (index) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          leading: CircleAvatar(radius: 16, child: Text('${index + 1}', style: const TextStyle(fontSize: 12))),
          title: Text(_stepHeading(protocol.steps[index]), maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openStep(index),
        )),
      ],
    );
  }

  Widget _medicationField(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w800,
          )),
          const SizedBox(height: 3),
          Align(
            alignment: Alignment.centerLeft,
            child: SelectableText(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45)),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicines(BuildContext context) {
    final excerpts = _medicineExcerpts();
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _sectionTitle(context, 'Лекарственные назначения', 'Показаны структурированные назначения и строки с явными маркерами лекарств. Это навигационная выборка, а не полный перечень назначений. Для проверки всегда открывайте исходный текст.'),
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
                _medicationField(context, 'Доза и схема', medication.dose),
                if (medication.concentration != null) _medicationField(context, 'Концентрация', medication.concentration!),
                if (medication.dilution != null) _medicationField(context, 'Разведение', medication.dilution!),
                if (medication.route != null) _medicationField(context, 'Путь введения', medication.route!),
                if (medication.repetition != null) _medicationField(context, 'Повторение / скорость', medication.repetition!),
                if (medication.restrictions != null) _medicationField(context, 'Ограничения и примечания', medication.restrictions!),
                if (medication.note.isNotEmpty) _medicationField(context, 'Примечание', medication.note),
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
            child: Text('Автоматически выделяемых лекарственных строк нет. Проверьте назначения в исходных этапах алгоритма во вкладке «Алгоритм».', textAlign: TextAlign.center),
          ),
      ],
    );
  }

  Widget _buildOriginalDocument(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Icon(Icons.picture_as_pdf_outlined, size: 64, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text('Оригинал постановления № 99', textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text(
          'Постановление Министерства здравоохранения Республики Беларусь от 23 августа 2021 г. № 99 '
          '«Об утверждении клинического протокола “Оказание медицинской помощи пациентам в критических для жизни состояниях”».',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.info_outline),
                SizedBox(width: 8),
                Expanded(child: Text('Локальный документ приложения')),
              ]),
              const SizedBox(height: 8),
              const Text(
                'Оригинальный PDF должен быть включён в комплект приложения и доступен без интернета. '
                'Сам файл ещё не добавлен в репозиторий: для точного воспроизведения официального документа '
                'нужен исходный PDF (51 страница). Внешние сайты при открытии этой вкладки не используются.',
              ),
            ]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Builder(builder: (context) => Scaffold(
        backgroundColor: const Color(0xFFEAF0F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFF173B57),
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: Text(protocol.category, maxLines: 1, overflow: TextOverflow.ellipsis),
          bottom: const TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: _tabs),
        ),
        body: SelectionArea(child: TabBarView(children: [
          _buildOverview(context),
          SingleChildScrollView(
            controller: _algorithmController,
            padding: const EdgeInsets.only(bottom: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionTitle(context, 'Алгоритм действий', 'Все разделы в исходном порядке. Текст этапов не сокращается и не перефразируется.'),
                ...List.generate(protocol.steps.length, (index) => _stepCard(context, index)),
                if (protocol.imageAsset != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: Image.asset(protocol.imageAsset!, fit: BoxFit.contain),
                    ),
                  ),
              ],
            ),
          ),
          _buildMedicines(context),
          _buildOriginalDocument(context),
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

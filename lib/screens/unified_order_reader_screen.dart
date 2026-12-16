import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../data/protocol_model.dart';

/// Совместимое представление нормативного документа.
/// MedicalOrder и ProtocolItem остаются источником медицинского текста.
class UnifiedOrderDocument {
  final MedicalOrder source;
  final String? originalPdfAsset;
  final String? officialSourceUrl;
  final String? effectiveDate;

  const UnifiedOrderDocument({
    required this.source,
    this.originalPdfAsset,
    this.officialSourceUrl,
    this.effectiveDate,
  });

  factory UnifiedOrderDocument.fromMedicalOrder(MedicalOrder order) {
    final metadata = _documentMetadata[order.id];
    return UnifiedOrderDocument(
      source: order,
      originalPdfAsset: metadata?.pdfAsset,
      officialSourceUrl: metadata?.officialSourceUrl,
      effectiveDate: metadata?.effectiveDate,
    );
  }

  List<UnifiedOrderChapter> get chapters {
    final grouped = <String, List<ProtocolItem>>{};
    for (final protocol in source.protocols) {
      grouped.putIfAbsent(protocol.category, () => <ProtocolItem>[]).add(protocol);
    }
    return grouped.entries
        .map((entry) => UnifiedOrderChapter(
              title: entry.key,
              protocols: List.unmodifiable(entry.value),
            ))
        .toList(growable: false);
  }

  List<({ProtocolItem protocol, MedicationItem medication})> get medications {
    final result = <({ProtocolItem protocol, MedicationItem medication})>[];
    for (final protocol in source.protocols) {
      for (final medication in protocol.medications) {
        result.add((protocol: protocol, medication: medication));
      }
    }
    return result;
  }
}

class _UnifiedOrderMetadata {
  final String? pdfAsset;
  final String? officialSourceUrl;
  final String? effectiveDate;

  const _UnifiedOrderMetadata({
    this.pdfAsset,
    this.officialSourceUrl,
    this.effectiveDate,
  });
}

/// Проверенные реквизиты источников подключаются отдельно от медицинского текста.
const Map<String, _UnifiedOrderMetadata> _documentMetadata = {
  'order_99': _UnifiedOrderMetadata(
    pdfAsset: 'assets/documents/order_99_original.pdf',
    officialSourceUrl: 'https://pravo.by/document/?guid=3961&p0=W22137288p',
    effectiveDate: '23.08.2021',
  ),
};

class UnifiedOrderChapter {
  final String title;
  final List<ProtocolItem> protocols;

  const UnifiedOrderChapter({required this.title, required this.protocols});
}

/// Единый читатель для старых и новых документов.
class UnifiedOrderReaderScreen extends StatelessWidget {
  final MedicalOrder order;
  final String? originalPdfAsset;
  final String? officialSourceUrl;
  final String? effectiveDate;

  const UnifiedOrderReaderScreen({
    super.key,
    required this.order,
    this.originalPdfAsset,
    this.officialSourceUrl,
    this.effectiveDate,
  });

  @override
  Widget build(BuildContext context) {
    final defaults = UnifiedOrderDocument.fromMedicalOrder(order);
    final document = UnifiedOrderDocument(
      source: order,
      originalPdfAsset: originalPdfAsset ?? defaults.originalPdfAsset,
      officialSourceUrl: officialSourceUrl ?? defaults.officialSourceUrl,
      effectiveDate: effectiveDate ?? defaults.effectiveDate,
    );
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(order.shortTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.info_outline), text: 'Обзор'),
              Tab(icon: Icon(Icons.menu_book), text: 'Оглавление'),
              Tab(icon: Icon(Icons.medication_outlined), text: 'Лекарства'),
              Tab(icon: Icon(Icons.picture_as_pdf_outlined), text: 'Оригинал'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _DocumentOverview(document: document),
            _DocumentContents(document: document),
            _DocumentMedications(document: document),
            _DocumentOriginal(document: document),
          ],
        ),
      ),
    );
  }
}

class _DocumentOverview extends StatelessWidget {
  final UnifiedOrderDocument document;
  const _DocumentOverview({required this.document});

  @override
  Widget build(BuildContext context) {
    final order = document.source;
    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.shortTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(order.fullTitle),
                  if (document.effectiveDate != null) ...[
                    const SizedBox(height: 8),
                    Text('Дата действия: ${document.effectiveDate}'),
                  ],
                  const SizedBox(height: 12),
                  Text(order.description),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _SummaryMetric(value: '${order.protocols.length}', label: 'разделов', icon: Icons.list_alt)),
              const SizedBox(width: 8),
              Expanded(child: _SummaryMetric(value: '${document.chapters.length}', label: 'глав/категорий', icon: Icons.folder_open)),
              const SizedBox(width: 8),
              Expanded(child: _SummaryMetric(value: '${document.medications.length}', label: 'карточек ЛС', icon: Icons.medication)),
            ],
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.offline_pin_outlined),
              title: Text('Работа с содержанием'),
              subtitle: Text('Текст документа и доступные разделы хранятся в данных приложения и доступны офлайн.'),
            ),
          ),
          if (document.medications.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Нет отдельных карточек лекарств'),
                subtitle: Text('Дозировки пока представлены в тексте разделов. Они не извлекаются автоматически, чтобы не исказить назначения.'),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const _SummaryMetric({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _DocumentContents extends StatelessWidget {
  final UnifiedOrderDocument document;
  const _DocumentContents({required this.document});

  @override
  Widget build(BuildContext context) {
    if (document.chapters.isEmpty) return const Center(child: Text('В документе пока нет разделов.'));
    return SelectionArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          for (final chapter in document.chapters)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: const Icon(Icons.folder_open),
                title: Text(chapter.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Разделов: ${chapter.protocols.length}'),
                children: [for (final protocol in chapter.protocols) _ProtocolContentTile(protocol: protocol)],
              ),
            ),
        ],
      ),
    );
  }
}

class _ProtocolContentTile extends StatelessWidget {
  final ProtocolItem protocol;
  const _ProtocolContentTile({required this.protocol});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      title: Text(protocol.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: protocol.mkbCode == null ? null : Text('МКБ-10: ${protocol.mkbCode}'),
      children: [
        if (protocol.imageAsset != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(protocol.imageAsset!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Text('Изображение недоступно.')),
          ),
          const SizedBox(height: 12),
        ],
        for (final step in protocol.steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SelectableText(step, style: const TextStyle(height: 1.5)),
          ),
        if (protocol.medications.isNotEmpty) ...[
          const Divider(),
          const Align(alignment: Alignment.centerLeft, child: Text('Структурированные карточки лекарств', style: TextStyle(fontWeight: FontWeight.bold))),
          for (final medication in protocol.medications) _MedicationCard(medication: medication),
        ],
        if (protocol.medicationNotice != null) _NoticeCard(text: protocol.medicationNotice!),
        if (protocol.warning != null) _NoticeCard(text: protocol.warning!),
      ],
    );
  }
}

class _DocumentMedications extends StatelessWidget {
  final UnifiedOrderDocument document;
  const _DocumentMedications({required this.document});

  @override
  Widget build(BuildContext context) {
    final entries = document.medications;
    if (entries.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'В этом документе нет отдельно заполненных карточек лекарств. Дозировки, встречающиеся в тексте, остаются в исходных разделах и не переносятся сюда автоматически.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final entry in entries) ...[
          Padding(padding: const EdgeInsets.fromLTRB(4, 10, 4, 4), child: Text(entry.protocol.title, style: Theme.of(context).textTheme.labelLarge)),
          if (entry.protocol.warning != null)
            _NoticeCard(text: entry.protocol.warning!),
          _MedicationCard(medication: entry.medication),
        ],
      ],
    );
  }
}

class _MedicationCard extends StatelessWidget {
  final MedicationItem medication;
  const _MedicationCard({required this.medication});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.medication_outlined),
        title: Text(medication.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Открыть дозировку и примечания'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Align(alignment: Alignment.centerLeft, child: SelectableText(medication.dose, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.45))),
          if (medication.sourceReference != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Источник: ${medication.sourceReference}', style: Theme.of(context).textTheme.labelSmall),
            ),
          ],
          if (medication.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: SelectableText(medication.note, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
          ],
        ],
      ),
    );
  }
}

class _DocumentOriginal extends StatelessWidget {
  final UnifiedOrderDocument document;
  const _DocumentOriginal({required this.document});

  @override
  Widget build(BuildContext context) {
    final asset = document.originalPdfAsset;
    final url = document.officialSourceUrl;
    if (asset == null && url == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.picture_as_pdf_outlined, size: 48),
              const SizedBox(height: 12),
              Text('Оригинал PDF пока не подключён', style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'В текущем репозитории для этого документа нет файла оригинала. Раздел подготовлен, но приложение не показывает фиктивную ссылку и не обещает офлайн-доступ к отсутствующему PDF.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    if (asset != null) {
      return PdfViewer.asset(asset);
    }
    return Center(child: Padding(padding: const EdgeInsets.all(20), child: SelectableText('Официальный источник: $url')));
  }
}

class _NoticeCard extends StatelessWidget {
  final String text;
  const _NoticeCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, borderRadius: BorderRadius.circular(10)),
      child: SelectableText(text, style: const TextStyle(height: 1.4)),
    );
  }
}

import 'package:flutter/material.dart';
import '../main.dart';
import '../data/protocol_model.dart';
import '../data/protocols_data.dart';
import '../data/abbreviations_data.dart';
import 'burn_area_calculator_screen.dart';

void showAbbreviationsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => const _AbbreviationsBottomSheet(),
  );
}

class _AbbreviationsBottomSheet extends StatefulWidget {
  const _AbbreviationsBottomSheet();

  @override
  State<_AbbreviationsBottomSheet> createState() =>
      _AbbreviationsBottomSheetState();
}

class _AbbreviationsBottomSheetState extends State<_AbbreviationsBottomSheet> {
  String _abbrQuery = '';

  @override
  Widget build(BuildContext context) {
    final q = _abbrQuery.trim().toLowerCase();
    final filtered = q.isEmpty
        ? allAbbreviations
        : allAbbreviations
            .where((a) =>
                a.abbr.toLowerCase().contains(q) ||
                a.full.toLowerCase().contains(q))
            .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Словарь сокращений (${filtered.length})',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Введите сокращение (АРНИ, БМТ, ЧКВ, ДСН...)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _abbrQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _abbrQuery = ''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _abbrQuery = v),
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final item = filtered[i];
                return ListTile(
                  dense: true,
                  title: Text(
                    item.abbr,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.red.shade800,
                    ),
                  ),
                  subtitle: Text(item.full, style: const TextStyle(fontSize: 14)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProtocolSection {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<String> orderIds;

  const _ProtocolSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.orderIds,
  });
}

const List<_ProtocolSection> _mainSections = [
  _ProtocolSection(
    title: 'Критические состояния и реанимация',
    subtitle:
        '№ 99 (СЛР, ИВЛ, комы, анафилаксия), № 100 (Шоки и интенсивная терапия критических состояний)',
    icon: Icons.monitor_heart,
    color: Colors.redAccent,
    orderIds: [
      'order_99',
      'order_100',
    ],
  ),
  _ProtocolSection(
    title: 'Кардиология и болезни системы кровообращения (БСК)',
    subtitle:
        '№ 44 (ОКС/ОИМ), № 34 (Аритмии), № 38 (Артериальная гипертензия), № 43 от 2026 (ТЭЛА), № 46 от 2026 (ХСН), № 47 (Стенокардия), № 825 (Дорожная карта ОКС/ОНМК)',
    icon: Icons.favorite,
    color: Colors.red,
    orderIds: [
      'order_44',
      'order_34',
      'order_38',
      'order_43',
      'order_46',
      'order_47',
      'order_825',
    ],
  ),
  _ProtocolSection(
    title: 'Неврология (Инсульт, судороги, эпистатус)',
    subtitle:
        '№ 1 от 2026 (Ишемический инсульт и ТИА), № 119 (Эпилепсия, эпистатус, судороги), № 825 (Дорожная карта ОКС/ОНМК)',
    icon: Icons.psychology,
    color: Colors.indigo,
    orderIds: [
      'order_1',
      'order_119',
      'order_825',
    ],
  ),
  _ProtocolSection(
    title: 'Травмы, ожоги и хирургия',
    subtitle:
        '№ 40 от 2025 (Ожоги, электротравма, ингаляционная травма, гипотермия, отморожения), № 1110 (ЧМТ у взрослых)',
    icon: Icons.medical_services,
    color: Colors.deepOrange,
    orderIds: [
      'order_40',
      'order_1110',
    ],
  ),
  _ProtocolSection(
    title: 'Педиатрия (Экстренная помощь, ЧМТ, инородные тела)',
    subtitle:
        '№ 118 (Неотложная помощь детям), № 17 (ЧМТ у детей), № 12 от 2025 (Инородные тела НДП у детей), № 40 от 2025 (Ожоги и отморожения)',
    icon: Icons.child_care,
    color: Colors.lightBlue,
    orderIds: [
      'order_118',
      'order_17',
      'order_12',
      'order_40',
    ],
  ),
  _ProtocolSection(
    title: 'Акушерство, роды и беременные',
    subtitle:
        '№ 73 от 2026 (Родоразрешение), № 17 (Пособия в родах / Цовьянов), № 90 от 2026 (БСК при беременности и в родах)',
    icon: Icons.pregnant_woman,
    color: Colors.pink,
    orderIds: [
      'order_73',
      'order_17_obstetrics',
      'order_90_preg_cvd',
    ],
  ),
  _ProtocolSection(
    title: 'Пульмонология',
    subtitle: '№ 64 от 29.05.2026 (Хронический бронхит у взрослых)',
    icon: Icons.air,
    color: Colors.teal,
    orderIds: [
      'order_64_2026',
    ],
  ),
];

const List<_ProtocolSection> _serviceSections = [
  _ProtocolSection(
    title: 'Организация СМП, оснащение, ПВР и этика',
    subtitle:
        '№ 179 от 2025 (Деятельность СМП), № 1796 (Немедленный доклад о ЧС), № 978/925 (Оснащение), № 737 (Видеорегистраторы), № 64 (Этика)',
    icon: Icons.assignment_turned_in,
    color: Colors.blueGrey,
    orderIds: [
      'order_179',
      'order_1796',
      'order_978',
      'order_737',
      'order_64',
    ],
  ),
];

class OrdersListScreen extends StatefulWidget {
  const OrdersListScreen({super.key});

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  String _query = '';

  MedicalOrder? _findOrderById(String id) {
    for (final o in allMedicalOrders) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final allProtocols =
        allMedicalOrders.expand((order) => order.protocols).toList();
    final filtered = q.isEmpty
        ? <ProtocolItem>[]
        : allProtocols
            .where((p) =>
                p.title.toLowerCase().contains(q) ||
                p.orderTitle.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q) ||
                (p.mkbCode?.toLowerCase().contains(q) ?? false) ||
                (p.warning?.toLowerCase().contains(q) ?? false) ||
                p.steps.any((s) => s.toLowerCase().contains(q)))
            .toList();

    final order118 = _findOrderById('order_118');
    final order1030 = _findOrderById('order_1030');
    final order1085 = _findOrderById('order_1085');

    final knownIds = <String>{
      ..._mainSections.expand((s) => s.orderIds),
      ..._serviceSections.expand((s) => s.orderIds),
      'order_118',
      'order_1030',
      'order_1085',
    };
    final extraOrders =
        allMedicalOrders.where((o) => !knownIds.contains(o.id)).toList();


    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Приказы и протоколы', style: TextStyle(fontSize: 18)),
            Text(
              'Разработчик: Зимницкий Евгений',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Словарь сокращений',
            onPressed: () => showAbbreviationsSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении (by_Zimi)',
            onPressed: () => showAboutAppDialog(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Поиск по диагнозу, препарату или № приказа...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _query = ''),
                      )
                    : null,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (_query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Row(
                children: [
                  Text(
                    'Найдено протоколов: ${filtered.length}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _query.isNotEmpty
                ? filtered.isEmpty
                    ? const Center(
                        child: Text('По вашему запросу ничего не найдено'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) =>
                            _buildProtocolTile(context, filtered[i]),
                      )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 4, bottom: 6, left: 4),
                        child: Text(
                          'Клинические профили:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey),
                        ),
                      ),
                      ..._mainSections
                          .map((sec) => _buildSectionCard(context, sec)),
                      const Padding(
                        padding: EdgeInsets.only(top: 8, bottom: 6, left: 4),
                        child: Text(
                          'Организация работы, право и оснащение:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey),
                        ),
                      ),
                      ..._serviceSections
                          .map((sec) => _buildSectionCard(context, sec)),
                      if (extraOrders.isNotEmpty)
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading:
                                const CircleAvatar(child: Icon(Icons.folder)),
                            title: const Text('Другие постановления МЗ РБ',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Документов: ${extraOrders.length}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SectionOrdersScreen(
                                  title: 'Другие постановления МЗ РБ',
                                  orders: extraOrders,
                                ),
                              ),
                            ),
                          ),
                        ),
                      const Padding(
                        padding: EdgeInsets.only(top: 8, bottom: 6, left: 4),
                        child: Text(
                          'Базовые приказы и алгоритмы СМП:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.grey),
                        ),
                      ),
                      if (order118 != null)
                        Card(
                          color: Colors.blue.shade50,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade700,
                              child: const Icon(Icons.child_care,
                                  color: Colors.white),
                            ),
                            title: Text(order118.shortTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                '${order118.fullTitle}\nПротоколов: ${order118.protocols.length}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    OrderProtocolsScreen(order: order118),
                              ),
                            ),
                          ),
                        ),
                      if (order1030 != null)
                        Card(
                          color: Colors.red.shade50,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.red.shade700,
                              child: const Icon(Icons.emergency,
                                  color: Colors.white),
                            ),
                            title: Text(order1030.shortTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                '${order1030.fullTitle}\nАлгоритмов: ${order1030.protocols.length}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    OrderProtocolsScreen(order: order1030),
                              ),
                            ),
                          ),
                        ),
                      if (order1085 != null)
                        Card(
                          color: Colors.blueGrey.shade50,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blueGrey.shade800,
                              child: const Icon(
                                  Icons.assignment_late_outlined,
                                  color: Colors.white),
                            ),
                            title: Text(order1085.shortTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text(
                                '${order1085.fullTitle}\nНаружный осмотр трупа и констатация смерти'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    OrderProtocolsScreen(order: order1085),
                              ),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 10, 0, 20),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Жизнь человека бесценна.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.red.shade800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Офлайн-справочник СМП Республики Беларусь.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(BuildContext context, _ProtocolSection sec) {
    final ordersInSection = <MedicalOrder>[];
    for (final id in sec.orderIds) {
      final found = _findOrderById(id);
      if (found != null) ordersInSection.add(found);
    }
    if (ordersInSection.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: sec.color.withValues(alpha: 0.12),
          child: Icon(sec.icon, color: sec.color),
        ),
        title: Text(sec.title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle:
            Text('${sec.subtitle}\nДокументов: ${ordersInSection.length}'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SectionOrdersScreen(
              title: sec.title,
              orders: ordersInSection,
            ),
          ),
        ),
      ),
    );
  }
}

class SectionOrdersScreen extends StatelessWidget {
  final String title;
  final List<MedicalOrder> orders;

  const SectionOrdersScreen({
    super.key,
    required this.title,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Словарь сокращений',
            onPressed: () => showAbbreviationsSheet(context),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: orders.length,
        itemBuilder: (_, i) {
          final order = orders[i];
          final isPostmortem = order.id == 'order_1085';

          if (isPostmortem) {
            return Card(
              color: Colors.blueGrey.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.blueGrey.shade300, width: 1.2),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blueGrey.shade800,
                  child: const Icon(Icons.assignment_late_outlined,
                      color: Colors.white),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.shortTitle,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey.shade900,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blueGrey.shade800,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Документация',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${order.fullTitle}\nНаружный осмотр трупа и бланк посмертного эпикриза',
                  style: TextStyle(color: Colors.blueGrey.shade800),
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderProtocolsScreen(order: order),
                  ),
                ),
              ),
            );
          }

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.folder)),
              title: Text(order.shortTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  '${order.fullTitle}\nПротоколов: ${order.protocols.length}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderProtocolsScreen(order: order),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
Widget _buildProtocolTile(BuildContext context, ProtocolItem item) {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    child: ListTile(
      title:
          Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('${item.orderTitle} • ${item.category}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProtocolDetailScreen(protocol: item)),
      ),
    ),
  );
}

class OrderProtocolsScreen extends StatefulWidget {
  final MedicalOrder order;
  const OrderProtocolsScreen({super.key, required this.order});

  @override
  State<OrderProtocolsScreen> createState() => _OrderProtocolsScreenState();
}

class _OrderProtocolsScreenState extends State<OrderProtocolsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filteredProtocols = q.isEmpty
        ? widget.order.protocols
        : widget.order.protocols
            .where((p) =>
                p.title.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q) ||
                (p.mkbCode?.toLowerCase().contains(q) ?? false) ||
                (p.warning?.toLowerCase().contains(q) ?? false) ||
                p.steps.any((s) => s.toLowerCase().contains(q)))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.order.shortTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Словарь сокращений',
            onPressed: () => showAbbreviationsSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Поиск по протоколам и алгоритмам...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _query = ''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: filteredProtocols.isEmpty
                ? const Center(child: Text('Ничего не найдено'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: filteredProtocols.length,
                    itemBuilder: (_, i) =>
                        _buildProtocolTile(context, filteredProtocols[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class ProtocolDetailScreen extends StatefulWidget {
  final ProtocolItem protocol;
  const ProtocolDetailScreen({super.key, required this.protocol});

  @override
  State<ProtocolDetailScreen> createState() => _ProtocolDetailScreenState();
}

class _ProtocolDetailScreenState extends State<ProtocolDetailScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<MedicalOrder> _extractLinkedOrders(String? warningText) {
    if (warningText == null || warningText.isEmpty) return [];

    // Карта: регулярное выражение в тексте warning -> id приказа в allMedicalOrders
    final Map<RegExp, String> numberToOrderId = {
      RegExp(r'№\s*99\b'): 'order_99',
      RegExp(r'№\s*100\b'): 'order_100',
      RegExp(r'№\s*34\b'): 'order_34',
      RegExp(r'№\s*44\b'): 'order_44',
      RegExp(r'№\s*38\b'): 'order_38',
      RegExp(r'№\s*40\b'): 'order_40',
      RegExp(r'№\s*43\b'): 'order_43',
      RegExp(r'№\s*46\b'): 'order_46',
      RegExp(r'№\s*47\b'): 'order_47',
      RegExp(r'№\s*1\b'): 'order_1',
      RegExp(r'№\s*12\b'): 'order_12',
      RegExp(r'№\s*17\b'): 'order_17_obstetrics',
      RegExp(r'№\s*90\b'): 'order_90_preg_cvd',
      RegExp(r'№\s*118\b'): 'order_118',
      RegExp(r'№\s*119\b'): 'order_119',
      RegExp(r'№\s*179\b'): 'order_179',
      RegExp(r'№\s*1110\b'): 'order_1110',
      RegExp(r'№\s*1085\b'): 'order_1085',
    };

    final foundIds = <String>{};
    numberToOrderId.forEach((regex, orderId) {
      if (regex.hasMatch(warningText)) {
        foundIds.add(orderId);
      }
    });

    final result = <MedicalOrder>[];
    for (final id in foundIds) {
      for (final order in allMedicalOrders) {
        if (order.id == id) {
          result.add(order);
          break;
        }
      }
    }
    return result;
  }

  Widget _buildOrder40Step(String rawStep) {
    final lines = rawStep
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const SizedBox.shrink();

    final heading = lines.first;
    final numberMatch = RegExp(r'^(\d+)\.\s*(.*)$').firstMatch(heading);
    final number = numberMatch?.group(1);
    final title = numberMatch?.group(2) ?? heading;
    final bodyLines = lines.skip(1).toList();

    Widget buildBodyLine(String line) {
      final isBullet = line.startsWith('•');
      final text = isBullet ? line.substring(1).trim() : line;
      final separator = text.indexOf(' — ');
      final lead = separator > 0 ? text.substring(0, separator) : null;
      final rest = separator > 0 ? text.substring(separator + 3) : text;

      return Padding(
        padding: EdgeInsets.only(left: isBullet ? 4 : 0, top: 5, bottom: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isBullet)
              Padding(
                padding: const EdgeInsets.only(right: 7, top: 1),
                child: Icon(Icons.circle, size: 6, color: Theme.of(context).colorScheme.primary),
              ),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 14,
                    height: 1.48,
                  ),
                  children: [
                    if (lead != null)
                      TextSpan(
                        text: '$lead — ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    TextSpan(text: rest),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (number != null) ...[
                  Container(
                    constraints: const BoxConstraints(minWidth: 30),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      number,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.35),
                  ),
                ),
              ],
            ),
            if (bodyLines.isNotEmpty) ...[
              const SizedBox(height: 7),
              ...bodyLines.map(buildBodyLine),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFormattedStep(String rawStep) {
    final lines = rawStep.split('\n');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: lines.map((line) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) return const SizedBox(height: 4);
          final isBullet = trimmed.startsWith('•') ||
              trimmed.startsWith('–') ||
              trimmed.startsWith('-');
          final text = trimmed.replaceFirst(RegExp(r'^[•–-]\s*'), '');
          return Padding(
            padding: EdgeInsets.only(left: isBullet ? 8 : 0, top: 3, bottom: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isBullet) const Text('•  '),
                Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.5))),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMedicationReference(ProtocolItem protocol) {
    if (protocol.medications.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(top: 8, bottom: 12),
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 4),
            child: Row(
              children: [
                Icon(Icons.medication_outlined),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Лекарства и дозировки', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
          if (protocol.medicationNotice != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              child: Text(
                protocol.medicationNotice!,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const Divider(height: 1),
          ...protocol.medications.map((medication) => ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                leading: const Icon(Icons.medication, size: 20),
                title: Text(medication.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Нажмите, чтобы открыть дозировку'),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      medication.dose,
                      style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (medication.note.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        medication.note,
                        style: TextStyle(fontSize: 12, height: 1.4, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ],
              )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final protocol = widget.protocol;
    final linkedOrders = _extractLinkedOrders(protocol.warning);

    return Scaffold(
      appBar: AppBar(
        title: Text(protocol.category),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Словарь сокращений',
            onPressed: () => showAbbreviationsSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Наверх',
        onPressed: () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        },
        child: const Icon(Icons.arrow_upward),
      ),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 64),
        children: [
          Text(protocol.title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(height: 24),
          if (protocol.id == 'burn_skin_40') ...[
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.calculate_outlined, size: 30),
                title: const Text(
                  'Интерактивный расчёт площади ожога',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Правило девяток для взрослых • Ланда—Браудер для детей',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BurnAreaCalculatorScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (protocol.imageAsset != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.asset(
                    protocol.imageAsset!,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Подсказка: схему можно приблизить двумя пальцами',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
          ],
          ...protocol.steps.map((step) =>
              protocol.orderTitle.contains('№ 40')
                  ? _buildOrder40Step(step)
                  : _buildFormattedStep(step)),
          if (protocol.medications.isNotEmpty) _buildMedicationReference(protocol),
          if (protocol.warning != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    protocol.warning!,
                    style: TextStyle(
                      color: Colors.red.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (linkedOrders.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: linkedOrders.map((targetOrder) {
                        return ActionChip(
                          avatar: const Icon(
                            Icons.open_in_new,
                            size: 16,
                            color: Colors.white,
                          ),
                          backgroundColor: Colors.red.shade700,
                          side: BorderSide.none,
                          label: Text(
                            'Открыть: ${targetOrder.shortTitle}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OrderProtocolsScreen(order: targetOrder),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

);
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        if (body.isNotEmpty && body.last.isNotEmpty) body.add('');
        continue;
      }
      final match = clausePattern.firstMatch(line);
      if (match != null) {
        flush();
        number = match.group(1)!;
        heading = match.group(2)!;
      } else {
        body.add(line);
      }
    }
    flush();

    if (blocks.isEmpty) return _buildFormattedStep(rawStep);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: blocks.map((block) {
          final clauseNumber = block['number'] as String;
          final clauseHeading = block['heading'] as String;
          final content = block['body'] as String;
          if (clauseNumber.isEmpty && clauseHeading.isEmpty) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Text(content, style: const TextStyle(fontSize: 15, height: 1.5)),
            );
          }
          return Card(
            margin: const EdgeInsets.only(bottom: 9),
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        constraints: const BoxConstraints(minWidth: 42),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          clauseNumber,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          clauseHeading,
                          style: const TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  if (content.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(content, style: const TextStyle(fontSize: 14, height: 1.55)),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFormattedStep(String rawStep) {
    final lines = rawStep.split('\n');
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: lines.map((line) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) return const SizedBox(height: 5);
          final isSubItem = trimmed.startsWith('•') || trimmed.startsWith('–') || trimmed.startsWith('-');
          final isAlert = trimmed.startsWith('⚠️') || trimmed.startsWith('Критически важное ограничение:');
          if (isAlert) {
            return Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Text(
                trimmed,
                style: TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w600, color: Colors.amber.shade900),
              ),
            );
          }
          final dashIdx = line.indexOf(' — ');
          if (isSubItem && dashIdx != -1) {
            final itemName = line.substring(0, dashIdx).trim();
            final detail = line.substring(dashIdx + 3).trim();
            return Padding(
              padding: const EdgeInsets.only(top: 5, left: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  ', style: TextStyle(fontSize: 15)),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
                        children: [
                          TextSpan(text: itemName, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade900)),
                          TextSpan(text: ' — $detail'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return Padding(
            padding: EdgeInsets.only(top: isSubItem ? 5 : 0, left: isSubItem ? 8 : 0),
            child: Text(
              isSubItem ? '•  ' + trimmed.replaceFirst(RegExp(r'^[•–-]\s*'), '') : trimmed,
              style: TextStyle(fontSize: 14, height: 1.5, fontWeight: isSubItem ? FontWeight.normal : FontWeight.w500),
            ),
          );
        }).toList(),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final protocol = widget.protocol;
    final linkedOrders = _extractLinkedOrders(protocol.warning);

    return Scaffold(
      appBar: AppBar(
        title: Text(protocol.category),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book),
            tooltip: 'Словарь сокращений',
            onPressed: () => showAbbreviationsSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Наверх',
        onPressed: () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        },
        child: const Icon(Icons.arrow_upward),
      ),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 64),
        children: [
          Text(protocol.title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Divider(height: 24),
          if (protocol.id == 'burn_skin_40') ...[
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.calculate_outlined, size: 30),
                title: const Text(
                  'Интерактивный расчёт площади ожога',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Схема приложения 2 • правило «девяток»',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BurnAreaCalculatorScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (protocol.imageAsset != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.asset(
                    protocol.imageAsset!,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Подсказка: схему можно приблизить двумя пальцами',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
          ],
          ...protocol.steps.map((step) =>
              protocol.orderTitle.contains('№ 40')
                  ? _buildOrder40Step(step)
                  : _buildFormattedStep(step)),
          if (protocol.warning != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    protocol.warning!,
                    style: TextStyle(
                      color: Colors.red.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (linkedOrders.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: linkedOrders.map((targetOrder) {
                        return ActionChip(
                          avatar: const Icon(
                            Icons.open_in_new,
                            size: 16,
                            color: Colors.white,
                          ),
                          backgroundColor: Colors.red.shade700,
                          side: BorderSide.none,
                          label: Text(
                            'Открыть: ${targetOrder.shortTitle}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OrderProtocolsScreen(order: targetOrder),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}


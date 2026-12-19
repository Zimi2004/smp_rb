import 'package:flutter/material.dart';
import '../main.dart';
import 'package:flutter/services.dart';
import '../data/mkb10_data.dart';

class Mkb10Screen extends StatefulWidget {
  const Mkb10Screen({super.key});

  @override
  State<Mkb10Screen> createState() => _Mkb10ScreenState();
}

class _Mkb10ScreenState extends State<Mkb10Screen> {
  String _query = '';
  String _selectedCategory = 'Все';

  final List<String> _categories = const [
    'Все',
    'Кардиология',
    'Неврология',
    'Пульмонология',
    'Хирургия',
    'Травмы и отравления',
    'Акушерство и эндокринология',
    'Симптомы (R)',
  ];

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = allMkbItems.where((item) {
      final matchesCat =
          _selectedCategory == 'Все' || item.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          item.code.toLowerCase().contains(q) ||
          item.title.toLowerCase().contains(q) ||
          item.note.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('МКБ-10 СМП (${filtered.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении',
            onPressed: () => showAboutAppDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Код (I21, S06) или диагноз (инфаркт, кома...)',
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
              onChanged: (val) => setState(() => _query = val),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Ничего не найдено'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Text(
                              item.code,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade900,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          title: Text(item.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: item.note.isNotEmpty
                              ? Text('${item.category} • ${item.note}',
                                  style: TextStyle(
                                      color: Colors.blue.shade800,
                                      fontSize: 12))
                              : Text(item.category,
                                  style: const TextStyle(fontSize: 12)),
                          trailing: IconButton(
                            icon: const Icon(Icons.copy, size: 20),
                            tooltip: 'Скопировать код',
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: '${item.code} ${item.title}'));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Скопировано: ${item.code} ${item.title}'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

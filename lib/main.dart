import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/orders_screen.dart';
import 'screens/mkb10_screen.dart';
import 'screens/scales_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/ecg_scanner_screen.dart';

void main() => runApp(const AmbulanceDocsApp());

void showAboutAppDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          Icon(Icons.local_hospital, color: Colors.red.shade700),
          const SizedBox(width: 8),
          const Expanded(child: Text('СМП Справочник РБ')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Разработчик: Зимницкий Евгений\n'
                  'Редактор: Мышейко Анастасия',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.red.shade900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Бесплатный офлайн-справочник для работников скорой медицинской помощи Республики Беларусь.',
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Содержит актуальные клинические протоколы МЗ РБ, алгоритмы СНМП, офлайн-справочник МКБ-10, медицинские шкалы, калькуляторы инфузий, детские дозировки и ИИ-анализ ЭКГ.',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 8),
          const Text(
            'Версия 1.1 • Работает полностью без интернета.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Закрыть'),
        ),
      ],
    ),
  );
}

class AmbulanceDocsApp extends StatelessWidget {
  const AmbulanceDocsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'СМП Справочник • Зимницкий Евгений',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Bundle the text font so CanvasKit can render text without network access.
        fontFamily: 'NotoSans',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF173B57),
          primary: const Color(0xFF173B57),
          secondary: const Color(0xFF008C83),
          error: const Color(0xFFD32F2F),
          surface: const Color(0xFFEAF0F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFEAF0F5),
        cardTheme: const CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 1,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF173B57),
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _index = 0;

  static const _labels = ['Протоколы', 'МКБ-10', 'Шкалы', 'ЭКГ ИИ', 'Тесты'];
  static const _icons = [
    Icons.folder_special,
    Icons.medical_information,
    Icons.calculate,
    Icons.monitor_heart,
    Icons.quiz,
  ];

  void _selectSection(int index) {
    if (index >= 0 && index < _labels.length) {
      setState(() => _index = index);
    }
  }

  Future<void> _showSectionPicker() async {
    final selected = await showDialog<int>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Перейти к разделу'),
        children: List.generate(
          _labels.length,
          (i) => SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, i),
            child: Row(
              children: [
                Icon(_icons[i], size: 22),
                const SizedBox(width: 12),
                Expanded(child: Text(_labels[i])),
                if (i == _index)
                  const Icon(Icons.check, color: Colors.green),
              ],
            ),
          ),
        ),
      ),
    );

    if (selected != null && mounted) {
      _selectSection(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Телефоны и узкие окна: нижняя навигация.
        // Планшеты, Windows и широкий браузер: боковая навигация.
        final wideLayout = constraints.maxWidth >= 800;
        final extendedRail = constraints.maxWidth >= 1200;

        const pages = [
          OrdersListScreen(),
          Mkb10Screen(),
          ScalesScreen(),
          EcgScannerScreen(),
          QuizScreen(),
        ];

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(
              LogicalKeyboardKey.keyK,
              alt: true,
              shift: true,
            ): _showSectionPicker,
            const SingleActivator(
              LogicalKeyboardKey.keyK,
              meta: true,
              alt: true,
              shift: true,
            ): _showSectionPicker,
            const SingleActivator(
              LogicalKeyboardKey.digit1,
              control: true,
              alt: true,
            ): () => _selectSection(0),
            const SingleActivator(
              LogicalKeyboardKey.digit2,
              control: true,
              alt: true,
            ): () => _selectSection(1),
            const SingleActivator(
              LogicalKeyboardKey.digit3,
              control: true,
              alt: true,
            ): () => _selectSection(2),
            const SingleActivator(
              LogicalKeyboardKey.digit4,
              control: true,
              alt: true,
            ): () => _selectSection(3),
            const SingleActivator(
              LogicalKeyboardKey.digit5,
              control: true,
              alt: true,
            ): () => _selectSection(4),
            const SingleActivator(
              LogicalKeyboardKey.digit1,
              meta: true,
              alt: true,
            ): () => _selectSection(0),
            const SingleActivator(
              LogicalKeyboardKey.digit2,
              meta: true,
              alt: true,
            ): () => _selectSection(1),
            const SingleActivator(
              LogicalKeyboardKey.digit3,
              meta: true,
              alt: true,
            ): () => _selectSection(2),
            const SingleActivator(
              LogicalKeyboardKey.digit4,
              meta: true,
              alt: true,
            ): () => _selectSection(3),
            const SingleActivator(
              LogicalKeyboardKey.digit5,
              meta: true,
              alt: true,
            ): () => _selectSection(4),
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              body: Row(
                children: [
                  if (wideLayout)
                    NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: _selectSection,
                      extended: extendedRail,
                      labelType: extendedRail
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Tooltip(
                          message:
                              'Быстрый переход: Alt+Shift+K или Ctrl+Alt+1…5',
                          child: Icon(
                            Icons.local_hospital,
                            size: 30,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      destinations: List.generate(
                        _labels.length,
                        (i) => NavigationRailDestination(
                          icon: Icon(_icons[i]),
                          label: Text(_labels[i]),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1440),
                        child: IndexedStack(
                          index: _index,
                          children: pages,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: wideLayout
                  ? null
                  : NavigationBar(
                      selectedIndex: _index,
                      onDestinationSelected: _selectSection,
                      destinations: List.generate(
                        _labels.length,
                        (i) => NavigationDestination(
                          icon: Icon(_icons[i]),
                          label: _labels[i],
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

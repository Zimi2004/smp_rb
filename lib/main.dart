import 'package:flutter/material.dart';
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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD32F2F)),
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

  Widget _getCurrentPage() {
    switch (_index) {
      case 0:
        return const OrdersListScreen();
      case 1:
        return const Mkb10Screen();
      case 2:
        return const ScalesScreen();
      case 3:
        return const EcgScannerScreen();
      case 4:
        return const QuizScreen();
      default:
        return const OrdersListScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          OrdersListScreen(),
          Mkb10Screen(),
          ScalesScreen(),
          EcgScannerScreen(),
          QuizScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.folder_special), label: 'Протоколы'),
          NavigationDestination(
              icon: Icon(Icons.medical_information), label: 'МКБ-10'),
          NavigationDestination(
              icon: Icon(Icons.calculate), label: 'Шкалы'),
          NavigationDestination(
              icon: Icon(Icons.monitor_heart), label: 'ЭКГ ИИ'),
          NavigationDestination(
              icon: Icon(Icons.quiz), label: 'Тесты'),
        ],
      ),
    );
  }
}

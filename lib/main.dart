import 'package:flutter/material.dart';

import 'package:flutter/services.dart';

import 'screens/orders_screen.dart';
import 'screens/mkb10_screen.dart';
import 'screens/scales_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/ecg_scanner_screen.dart';
import 'screens/installation_guide_screen.dart';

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
      content: SingleChildScrollView(
        child: Column(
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
              'Содержит клинические протоколы МЗ РБ, офлайн-справочник МКБ-10, медицинские шкалы, калькуляторы и линейку ЭКГ.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            const Text(
              'Версия 1.1 • Работает полностью без интернета.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.volunteer_activism,
                  color: Colors.green.shade700,
                  size: 25,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Поддержать развитие проекта',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Если справочник оказался полезен в вашей работе, '
              'вы можете добровольно поддержать его дальнейшее развитие.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Text(
              'Как перевести помощь через ЕРИП:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            _buildEripStep(
              '1.',
              'Откройте интернет-банк или приложение своего банка.',
            ),
            _buildEripStep('2.', 'Перейдите в раздел ЕРИП.'),
            _buildEripStep('3.', 'Выберите последовательно:'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withValues(alpha: 0.25)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Банковские, финансовые услуги'),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 3),
                    child: Icon(
                      Icons.arrow_downward,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ),
                  Text('Банки. НКФО'),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 3),
                    child: Icon(
                      Icons.arrow_downward,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ),
                  Text('Белгазпромбанк'),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 3),
                    child: Icon(
                      Icons.arrow_downward,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ),
                  Text('Пополнение текущего счёта'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '4. Введите номер договора:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'RS/217085',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Скопировать номер договора',
                    icon: const Icon(Icons.copy, color: Colors.green),
                    onPressed: () async {
                      await Clipboard.setData(
                        const ClipboardData(text: 'RS/217085'),
                      );
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text('Номер договора скопирован'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '5. Укажите сумму и подтвердите перевод.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Спасибо за поддержку!\n'
                'Любая помощь добровольна. Приложение остаётся бесплатным '
                'и доступным всем медицинским работникам.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            Navigator.pop(ctx);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const InstallationGuideScreen(),
              ),
            );
          },
          icon: const Icon(Icons.install_mobile),
          label: const Text('Как установить'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Закрыть'),
        ),
      ],
    ),
  );
}

Widget _buildEripStep(String number, String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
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

  // Keep every destination alive. This preserves the ECG image, calibration,
  // zoom, rotation and measurements when the user changes app sections.
  final List<Widget> _pages = const [
    OrdersListScreen(),
    Mkb10Screen(),
    ScalesScreen(),
    EcgScannerScreen(),
    QuizScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.folder_special),
            label: 'Протоколы',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_information),
            label: 'МКБ-10',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate),
            label: 'Шкалы, таблицы, расчеты',
          ),
          NavigationDestination(
            icon: Icon(Icons.straighten),
            label: 'Линейка ЭКГ',
          ),
          NavigationDestination(icon: Icon(Icons.quiz), label: 'Тесты'),
        ],
      ),
    );
  }
}

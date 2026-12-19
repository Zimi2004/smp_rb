import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InstallationGuideScreen extends StatelessWidget {
  const InstallationGuideScreen({super.key});

  static const String _appUrl = 'https://zimi2004.github.io/smp_rb/';

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: _appUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ссылка на приложение скопирована'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Установка и автономная работа'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.install_mobile, size: 28),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Установите справочник на устройство',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Приложение открывается через браузер и добавляется на главный экран. '
                    'Скачивать его из Google Play или App Store не требуется.',
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    _appUrl,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _copyLink(context),
                      icon: const Icon(Icons.copy),
                      label: const Text('Скопировать ссылку'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _InstructionCard(
            icon: Icons.android,
            title: 'Android — Google Chrome',
            steps: const [
              'Откройте ссылку на приложение в браузере Google Chrome.',
              'Дождитесь полной загрузки страницы.',
              'Нажмите меню ⋮ в правом верхнем углу.',
              'Выберите «Установить приложение» или «Добавить на главный экран».',
              'Подтвердите установку. Значок справочника появится на главном экране.',
            ],
            note: 'Если пункта «Установить приложение» нет, используйте «Добавить на главный экран».',
          ),
          _InstructionCard(
            icon: Icons.phone_iphone,
            title: 'iPhone и iPad — Safari',
            steps: const [
              'Откройте ссылку именно в браузере Safari.',
              'Нажмите кнопку «Поделиться» (квадрат со стрелкой вверх).',
              'Прокрутите список действий и выберите «На экран Домой».',
              'При необходимости включите параметр «Открывать как веб-приложение».',
              'Нажмите «Добавить». Значок справочника появится на экране устройства.',
            ],
            note: 'В iPhone и iPad добавление на экран Домой выполняется через меню «Поделиться» в Safari.',
          ),
          _InstructionCard(
            icon: Icons.computer,
            title: 'Компьютер — Google Chrome или Microsoft Edge',
            steps: const [
              'Откройте ссылку на приложение в Chrome или Edge.',
              'Найдите значок установки в адресной строке. Если его нет, откройте меню браузера.',
              'В Chrome выберите «Трансляция, сохранение и отправка» → «Установить страницу как приложение» (название пункта может отличаться).',
              'В Edge выберите «Приложения» → «Установить этот сайт как приложение».',
              'Подтвердите установку. После этого справочник можно запускать отдельно, как обычное приложение.',
            ],
            note: 'Если установка недоступна в вашем браузере, сохраните страницу в закладки.',
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.wifi_off, color: Colors.green),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Как пользоваться без интернета',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '1. Первый раз откройте приложение при подключённом интернете.\n'
                    '2. Дождитесь полной загрузки и не закрывайте страницу, пока она загружается.\n'
                    '3. Для надёжности откройте основные разделы при наличии интернета.\n'
                    '4. Затем запустите справочник с добавленного значка. Проверьте работу, временно отключив интернет.',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Важно: обновления приложения и новые материалы загружаются при подключении к интернету. '
                    'После публикации обновления откройте приложение онлайн, чтобы браузер получил актуальную версию.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Если приложение не открывается офлайн, подключитесь к интернету, откройте его ещё раз и дождитесь завершения загрузки.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _InstructionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> steps;
  final String note;

  const _InstructionCard({
    required this.icon,
    required this.title,
    required this.steps,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 26, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...List.generate(
              steps.length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 11,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(steps[index])),
                  ],
                ),
              ),
            ),
            const Divider(),
            Text(
              note,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

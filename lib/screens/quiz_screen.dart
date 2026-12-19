import 'package:flutter/material.dart';
import '../main.dart';
import '../data/quiz_data.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  void _startQuiz(BuildContext context, String title, List<QuizQuestion> questions) {
    final shuffled = List<QuizQuestion>.from(questions)..shuffle();
    final selected = shuffled.take(15).toList();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizRunnerScreen(title: title, questions: selected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Реанимация и шок',
      'Кардиология',
      'Неврология и комы',
      'Травмы и отравления',
      'Акушерство и педиатрия',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Проверка знаний СМП', style: TextStyle(fontSize: 18)),
            Text('by Zimi_SLONIM',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении',
            onPressed: () => showAboutAppDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            color: Colors.red.shade50,
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                backgroundColor: Colors.red.shade700,
                child: const Icon(Icons.play_arrow, color: Colors.white),
              ),
              title: const Text(
                'Экспресс-тест СМП (15 случайных вопросов)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: const Text(
                'Смешанный тест по всем актуальным постановлениям МЗ РБ (№ 99, 100, 1, 12, 34, 46, 90, 141)',
              ),
              onTap: () => _startQuiz(
                context,
                'Экспресс-тест СМП',
                allQuizQuestions,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Тесты по разделам:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...categories.map((cat) {
            final count =
                allQuizQuestions.where((q) => q.category == cat).length;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade50,
                  child: Icon(Icons.quiz, color: Colors.blue.shade700),
                ),
                title: Text(cat,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Вопросов в базе: $count'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _startQuiz(
                  context,
                  cat,
                  allQuizQuestions.where((q) => q.category == cat).toList(),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Container(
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
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.red.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Бесплатный справочник для работников скорой медицинской помощи РБ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuizRunnerScreen extends StatefulWidget {
  final String title;
  final List<QuizQuestion> questions;

  const QuizRunnerScreen({
    super.key,
    required this.title,
    required this.questions,
  });

  @override
  State<QuizRunnerScreen> createState() => _QuizRunnerScreenState();
}
class _QuizRunnerScreenState extends State<QuizRunnerScreen> {
  int _currentIndex = 0;
  int _correctCount = 0;
  int? _selectedOption;
  bool _isAnswered = false;

  void _selectOption(int index) {
    if (_isAnswered) return;
    setState(() {
      _selectedOption = index;
      _isAnswered = true;
      if (index == widget.questions[_currentIndex].correctIndex) {
        _correctCount++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex + 1 < widget.questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _isAnswered = false;
      });
    } else {
      _showResultDialog();
    }
  }

  void _showResultDialog() {
    final total = widget.questions.length;
    final percent = ((_correctCount / total) * 100).round();
    String verdict;
    if (percent >= 90) {
      verdict = 'Отлично! Уровень эксперта СМП.';
    } else if (percent >= 75) {
      verdict = 'Хорошо! Уверенное знание протоколов МЗ РБ.';
    } else if (percent >= 60) {
      verdict = 'Удовлетворительно. Рекомендуется повторить приказы.';
    } else {
      verdict = 'Требуется повторение актуальных протоколов МЗ РБ.';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Результат теста'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Правильных ответов: $_correctCount из $total ($percent%)',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(verdict),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('К списку тем'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_currentIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} (${_currentIndex + 1}/${widget.questions.length})'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'О приложении',
            onPressed: () => showAboutAppDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          LinearProgressIndicator(
            value: (_currentIndex + 1) / widget.questions.length,
          ),
          const SizedBox(height: 12),
          Text(
            q.category,
            style: TextStyle(
              color: Colors.red.shade700,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            q.question,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 14),
          ...List.generate(q.options.length, (idx) {
            Color? cardColor;
            IconData? icon;
            Color? iconColor;

            if (_isAnswered) {
              if (idx == q.correctIndex) {
                cardColor = Colors.green.shade50;
                icon = Icons.check_circle;
                iconColor = Colors.green.shade700;
              } else if (idx == _selectedOption) {
                cardColor = Colors.red.shade50;
                icon = Icons.cancel;
                iconColor = Colors.red.shade700;
              }
            }

            return Card(
              color: cardColor,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(q.options[idx], style: const TextStyle(fontSize: 15)),
                trailing: icon != null ? Icon(icon, color: iconColor) : null,
                onTap: () => _selectOption(idx),
              ),
            );
          }),
          if (_isAnswered) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Обоснование (МЗ РБ):',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(q.explanation, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _nextQuestion,
              icon: const Icon(Icons.arrow_forward),
              label: Text(_currentIndex + 1 < widget.questions.length
                  ? 'Следующий вопрос'
                  : 'Завершить тест'),
            ),
          ],
        ],
      ),
    );
  }
}

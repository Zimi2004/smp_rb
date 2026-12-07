import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import '../services/ecg_classifier_service.dart';
import '../data/protocols_data.dart';
import '../data/protocol_model.dart';
import 'orders_screen.dart';

class EcgScannerScreen extends StatefulWidget {
  const EcgScannerScreen({super.key});

  @override
  State<EcgScannerScreen> createState() => _EcgScannerScreenState();
}

class _EcgScannerScreenState extends State<EcgScannerScreen> {
  final _picker = ImagePicker();
  final _classifier = EcgClassifierService();

  Uint8List? _imageBytes;
  List<EcgPrediction>? _predictions;
  bool _isLoading = false;

  bool _is50mm = true;
  bool _showRuler = false;
  int _activeRulerMode = 0;

  double _gridX1 = 0.15;
  double _gridX2 = 0.25;
  double _rrX1 = 0.30;
  double _rrX2 = 0.65;
  double _qrsX1 = 0.42;
  double _qrsX2 = 0.47;

  @override
  void dispose() {
    _classifier.dispose();
    super.dispose();
  }

  Future<void> _runAnalysis(Uint8List bytes) async {
    if (!_classifier.isSupported) {
      setState(() {
        _showRuler = true;
        _predictions = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _predictions = null;
    });

    try {
      final results = await _classifier.analyzeBytes(bytes, is50mm: _is50mm);
      if (mounted) {
        setState(() => _predictions = results);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка анализа ЭКГ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  Future<void> _pickAndAnalyze(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 90);
    if (picked == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Обрежьте строго по границам ЭКГ',
          toolbarColor: const Color(0xFFD32F2F),
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: false,
        ),
        WebUiSettings(
          context: context,
          presentStyle: WebPresentStyle.dialog,
        ),
      ],
    );

    if (cropped == null) return;

    final bytes = await cropped.readAsBytes();
    setState(() => _imageBytes = bytes);
    await _runAnalysis(bytes);
  }

  void _onSpeedChanged(bool is50) {
    if (_is50mm == is50) return;
    setState(() => _is50mm = is50);
    if (_imageBytes != null) {
      _runAnalysis(_imageBytes!);
    }
  }

  void _openProtocol(String orderId, String protocolId) {
    ProtocolItem? target;
    for (final order in allMedicalOrders) {
      if (order.id == orderId) {
        for (final p in order.protocols) {
          if (p.id == protocolId) {
            target = p;
            break;
          }
        }
      }
    }
    if (target != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProtocolDetailScreen(protocol: target!),
        ),
      );
    }
  }

  double get _msPerBigBox => _is50mm ? 100.0 : 200.0;

  double? get _calculatedHr {
    final boxWidth = (_gridX2 - _gridX1).abs();
    final rrWidth = (_rrX2 - _rrX1).abs();
    if (boxWidth < 0.005 || rrWidth < 0.005) return null;

    final boxesInRR = rrWidth / boxWidth;
    final rrMs = boxesInRR * _msPerBigBox;
    if (rrMs <= 0) return null;
    return 60000.0 / rrMs;
  }

  double? get _calculatedQrsMs {
    final boxWidth = (_gridX2 - _gridX1).abs();
    final qrsWidth = (_qrsX2 - _qrsX1).abs();
    if (boxWidth < 0.005 || qrsWidth < 0.002) return null;

    final boxesInQrs = qrsWidth / boxWidth;
    return boxesInQrs * _msPerBigBox;
  }
  @override
  Widget build(BuildContext context) {
    final top = (_predictions != null && _predictions!.isNotEmpty)
        ? _predictions!.first
        : null;

    final hr = _calculatedHr;
    final qrsMs = _calculatedQrsMs;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Анализ ЭКГ (ИИ + Линейка)', style: TextStyle(fontSize: 18)),
            Text(
              'Офлайн-скрининг • by Zimi_SLONIM',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (!_classifier.isSupported)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: const Text(
                'Веб-версия (iOS / браузер): загрузите фото ЭКГ для точного измерения ЧСС и ширины QRS по ЭКГ-линейке. Автоматический ИИ-скрининг доступен в Android-версии.',
                style: TextStyle(fontSize: 12.5),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.speed, color: Colors.red),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Скорость ленты:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('50 мм/с')),
                      ButtonSegment(value: false, label: Text('25 мм/с')),
                    ],
                    selected: {_is50mm},
                    onSelectionChanged: (val) => _onSpeedChanged(val.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndAnalyze(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Сфотографировать'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndAnalyze(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Из галереи'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_imageBytes != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Снимок ленты:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                FilterChip(
                  avatar: const Icon(Icons.straighten, size: 18),
                  label: Text(_showRuler ? 'Скрыть линейку' : 'ЭКГ-линейка'),
                  selected: _showRuler,
                  onSelected: (v) => setState(() => _showRuler = v),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              height: 240,
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(_imageBytes!, fit: BoxFit.contain),
                        if (_showRuler) ...[
                          if (_activeRulerMode == 0) ...[
                            _buildDraggableLine(
                              width: w,
                              normX: _gridX1,
                              color: Colors.blue,
                              label: '5мм',
                              onChanged: (v) => setState(() => _gridX1 = v),
                            ),
                            _buildDraggableLine(
                              width: w,
                              normX: _gridX2,
                              color: Colors.blue,
                              label: '5мм',
                              onChanged: (v) => setState(() => _gridX2 = v),
                            ),
                          ],
                          if (_activeRulerMode == 1) ...[
                            _buildDraggableLine(
                              width: w,
                              normX: _rrX1,
                              color: Colors.red,
                              label: 'R1',
                              onChanged: (v) => setState(() => _rrX1 = v),
                            ),
                            _buildDraggableLine(
                              width: w,
                              normX: _rrX2,
                              color: Colors.red,
                              label: 'R2',
                              onChanged: (v) => setState(() => _rrX2 = v),
                            ),
                          ],
                          if (_activeRulerMode == 2) ...[
                            _buildDraggableLine(
                              width: w,
                              normX: _qrsX1,
                              color: Colors.green,
                              label: 'Q',
                              onChanged: (v) => setState(() => _qrsX1 = v),
                            ),
                            _buildDraggableLine(
                              width: w,
                              normX: _qrsX2,
                              color: Colors.green,
                              label: 'S',
                              onChanged: (v) => setState(() => _qrsX2 = v),
                            ),
                          ],
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
            if (_showRuler) ...[
              const SizedBox(height: 8),
              Card(
                color: Colors.blueGrey.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(
                            value: 0,
                            label: Text('1. Клетка 5мм',
                                style: TextStyle(fontSize: 12)),
                          ),
                          ButtonSegment(
                            value: 1,
                            label: Text('2. R–R (ЧСС)',
                                style: TextStyle(fontSize: 12)),
                          ),
                          ButtonSegment(
                            value: 2,
                            label: Text('3. QRS (мс)',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                        selected: {_activeRulerMode},
                        onSelectionChanged: (s) =>
                            setState(() => _activeRulerMode = s.first),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _activeRulerMode == 0
                            ? 'Шаг 1: Сдвиньте синие линии ровно по краям ОДНОЙ большой клетки сетки (5 мм = ${_msPerBigBox.toInt()} мс).'
                            : _activeRulerMode == 1
                                ? 'Шаг 2: Наведите красные линии на вершины двух соседних зубцов R.'
                                : 'Шаг 3: Наведите зелёные линии на начало зубца Q (или R) и конец зубца S.',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text('ЧСС (по линейке)',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                              Text(
                                hr != null ? '${hr.round()} уд/мин' : '—',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('Ширина QRS',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                              Text(
                                qrsMs != null
                                    ? '${qrsMs.round()} мс (${qrsMs >= 120 ? "широкий" : "узкий"})'
                                    : '—',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: (qrsMs != null && qrsMs >= 120)
                                      ? Colors.deepOrange
                                      : Colors.green.shade800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (top != null) ...[
            const SizedBox(height: 14),
            Card(
              color: top.classIndex == 0
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ИИ-скрининг (${_is50mm ? "50 мм/с" : "25 мм/с"} • ${(top.confidence * 100).toStringAsFixed(1)}%):',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: top.classIndex == 0
                            ? Colors.green.shade900
                            : Colors.red.shade900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      top.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openProtocol(
                          top.recommendedOrderId,
                          top.recommendedProtocolId,
                        ),
                        icon: const Icon(Icons.menu_book),
                        label: Text(top.actionLabel),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Вероятности по всем классам (нажмите для перехода в протокол):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            ..._predictions!.map(
              (p) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  dense: true,
                  title: Text(p.title, style: const TextStyle(fontSize: 13.5)),
                  trailing: Text(
                    '${(p.confidence * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  onTap: () => _openProtocol(
                    p.recommendedOrderId,
                    p.recommendedProtocolId,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: const Text(
              'Справочно: предварительный ИИ-анализ и линейка не заменяют врачебную интерпретацию ЭКГ. '
              'Для лучшей точности обрежьте фото строго по границам сетки ЭКГ без бликов.',
              style: TextStyle(fontSize: 12, height: 1.35),
            ),
          ),
        ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraggableLine({
    required double width,
    required double normX,
    required Color color,
    required String label,
    required ValueChanged<double> onChanged,
  }) {
    final leftPos = (normX * width).clamp(0.0, width - 28);
    return Positioned(
      left: leftPos,
      top: 0,
      bottom: 0,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) {
          final newNorm =
              ((normX * width + details.delta.dx) / width).clamp(0.02, 0.98);
          onChanged(newNorm);
        },
        child: SizedBox(
          width: 28,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  width: 2,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

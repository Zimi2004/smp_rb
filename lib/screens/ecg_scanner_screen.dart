import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

enum _MeasureType { rr, pq, qrs, qt, manual }

extension on _MeasureType {
  String get title => switch (this) {
    _MeasureType.rr => 'RR',
    _MeasureType.pq => 'PQ',
    _MeasureType.qrs => 'QRS',
    _MeasureType.qt => 'QT',
    _MeasureType.manual => 'Произвольный',
  };

  Color get color => switch (this) {
    _MeasureType.rr => const Color(0xFFFF5D73),
    _MeasureType.pq => const Color(0xFF4BD5B0),
    _MeasureType.qrs => const Color(0xFF62B5FF),
    _MeasureType.qt => const Color(0xFFC59BFF),
    _MeasureType.manual => Colors.white,
  };
}

class _Point {
  const _Point(this.x, this.y);

  final double x;
  final double y;
}

class _Measurement {
  const _Measurement(this.type, this.a, this.b, this.mm, this.ms, this.speed);

  final _MeasureType type;
  final _Point a;
  final _Point b;
  final double mm;
  final double ms;
  final int speed;
}

class EcgScannerScreen extends StatefulWidget {
  const EcgScannerScreen({super.key});

  @override
  State<EcgScannerScreen> createState() => _EcgScannerScreenState();
}

class _EcgScannerScreenState extends State<EcgScannerScreen> {
  final ImagePicker _picker = ImagePicker();

  double? _calibrationRotation;
  double? _calibrationViewScale;
  Offset? _calibrationViewOffset;

  ui.Image? _image;
  bool _busy = false;

  int _speed = 25;
  _MeasureType _measureType = _MeasureType.rr;

  String _mode = 'idle';
  String _status = 'Загрузите фотографию или скан ЭКГ.';
  bool _statusError = false;

  final List<_Point> _pending = [];
  final List<_Measurement> _measurements = [];
  final List<_Point> _qrsMarks = [];

  double? _pxPerMm;
  double _rotation = 0;

  double _viewScale = 1;
  Offset _viewOffset = Offset.zero;
  Size _viewport = Size.zero;

  double _scaleAtStart = 1;
  _Point? _focalImagePoint;

  Offset? _qrsWindowScreenTopLeft;
  bool _dragQrsWindow = false;
  Offset _qrsDragOffset = Offset.zero;
  bool _qrsMarkMode = false;

  double get _msPerMm => 1000 / _speed;

  double? get _lastDuration =>
      _measurements.isEmpty ? null : _measurements.last.ms;

  double? get _heartRate {
    final rr = _measurements.where((m) => m.type == _MeasureType.rr).toList();

    if (rr.isEmpty || rr.last.ms <= 0) return null;

    return 60000 / rr.last.ms;
  }

  double? get _qt {
    final values = _measurements.where((m) => m.type == _MeasureType.qt);

    return values.isEmpty ? null : values.last.ms;
  }

  Offset get _imageAxisX {
    final a = _rotation * math.pi / 180;
    return Offset(math.cos(a), -math.sin(a));
  }

  Offset get _imageAxisY {
    final x = _imageAxisX;
    return Offset(-x.dy, x.dx);
  }

  double _axisX(_Point p) {
    final u = _imageAxisX;
    return p.x * u.dx + p.y * u.dy;
  }

  Size get _qrsWindowSize {
    if (_pxPerMm == null) return Size.zero;

    return Size(_pxPerMm! * 150 * _viewScale, _pxPerMm! * 40 * _viewScale);
  }

  Rect? get _qrsWindowRect {
    final topLeft = _qrsWindowScreenTopLeft;

    if (topLeft == null || _pxPerMm == null) return null;

    final size = _qrsWindowSize;

    return Rect.fromLTWH(topLeft.dx, topLeft.dy, size.width, size.height);
  }

  void _setStatus(String value, {bool error = false}) {
    if (!mounted) return;

    setState(() {
      _status = value;
      _statusError = error;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      setState(() => _busy = true);

      final file = await _picker.pickImage(
        source: source,
        imageQuality: 95,
        maxWidth: 6000,
        maxHeight: 6000,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();

      if (!mounted) {
        frame.image.dispose();
        return;
      }

      _image?.dispose();

      setState(() {
        _image = frame.image;

        _pxPerMm = null;
        _rotation = 0;
        _viewScale = 1;
        _viewOffset = Offset.zero;

        _measurements.clear();
        _pending.clear();
        _qrsMarks.clear();

        _qrsWindowScreenTopLeft = null;
        _qrsMarkMode = false;
        _dragQrsWindow = false;
        _mode = 'idle';

        _status = 'Изображение загружено. Выполните калибровку по известному отрезку 25 мм.';
        _statusError = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitImage();
      });
    } catch (e) {
      if (mounted) {
        _setStatus('Не удалось открыть изображение: $e', error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Size get _rotatedImageSize {
    if (_image == null) return Size.zero;

    final a = _rotation * math.pi / 180;

    return Size(
      (_image!.width * math.cos(a).abs() + _image!.height * math.sin(a).abs())
          .toDouble(),
      (_image!.width * math.sin(a).abs() + _image!.height * math.cos(a).abs())
          .toDouble(),
    );
  }

  void _fitImage() {
    if (_image == null || _viewport.isEmpty) return;

    final size = _rotatedImageSize;

    setState(() {
      _viewScale =
          (math.min(
                    _viewport.width / size.width,
                    _viewport.height / size.height,
                  ) *
                  .94)
              .clamp(.01, 12)
              .toDouble();

      _viewOffset = Offset.zero;
    });
  }

  _Point _screenToImage(Offset screen) {
    final image = _image!;

    final local =
        (screen -
            Offset(_viewport.width / 2, _viewport.height / 2) -
            _viewOffset) /
        _viewScale;

    final a = -_rotation * math.pi / 180;
    final center = Offset(image.width / 2, image.height / 2);

    final rotated = Offset(
      local.dx * math.cos(a) - local.dy * math.sin(a),
      local.dx * math.sin(a) + local.dy * math.cos(a),
    );

    return _Point(center.dx + rotated.dx, center.dy + rotated.dy);
  }

  Offset _imageToScreen(_Point point) {
    final image = _image!;
    final a = _rotation * math.pi / 180;

    final dx = point.x - image.width / 2;
    final dy = point.y - image.height / 2;

    final rotated = Offset(
      dx * math.cos(a) - dy * math.sin(a),
      dx * math.sin(a) + dy * math.cos(a),
    );

    return Offset(_viewport.width / 2, _viewport.height / 2) +
        _viewOffset +
        rotated * _viewScale;
  }

  void _zoomAt(Offset focalPoint, double newScale) {
    if (_image == null) return;

    if (_mode == 'calibration' || _mode == 'measure') {
      return;
    }

    final anchor = _screenToImage(focalPoint);
    final image = _image!;

    final dx = anchor.x - image.width / 2;
    final dy = anchor.y - image.height / 2;

    final a = _rotation * math.pi / 180;

    final rotated = Offset(
      dx * math.cos(a) - dy * math.sin(a),
      dx * math.sin(a) + dy * math.cos(a),
    );

    final center = Offset(_viewport.width / 2, _viewport.height / 2);

    setState(() {
      _viewScale = newScale.clamp(.03, 12).toDouble();
      _viewOffset = focalPoint - center - rotated * _viewScale;
    });
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || _image == null) return;

    final factor = event.scrollDelta.dy < 0 ? 1.12 : 1 / 1.12;

    _zoomAt(event.localPosition, _viewScale * factor);
  }

  void _beginGesture(ScaleStartDetails details) {
    if (_image == null) return;

    _scaleAtStart = _viewScale;
    _focalImagePoint = _screenToImage(details.localFocalPoint);

    _dragQrsWindow = false;

    final rect = _qrsWindowRect;

    if (rect != null &&
        rect.contains(details.localFocalPoint) &&
        !_qrsMarkMode) {
      _dragQrsWindow = true;

      _qrsDragOffset = details.localFocalPoint - rect.topLeft;
    }
  }

  void _updateGesture(ScaleUpdateDetails details) {
    if (_image == null) return;
    if (_mode == 'calibration' || _mode == 'measure') {
      return;
    }
    if (_dragQrsWindow && _qrsWindowScreenTopLeft != null) {
      setState(() {
        _qrsWindowScreenTopLeft = details.localFocalPoint - _qrsDragOffset;
      });

      return;
    }

    final newScale = (_scaleAtStart * details.scale).clamp(.03, 12).toDouble();

    final anchor = _focalImagePoint;
    if (anchor == null) return;

    final image = _image!;

    final dx = anchor.x - image.width / 2;
    final dy = anchor.y - image.height / 2;

    final a = _rotation * math.pi / 180;

    final rotated = Offset(
      dx * math.cos(a) - dy * math.sin(a),
      dx * math.sin(a) + dy * math.cos(a),
    );

    final center = Offset(_viewport.width / 2, _viewport.height / 2);

    setState(() {
      _viewScale = newScale;
      _viewOffset = details.localFocalPoint - center - rotated * newScale;
    });
  }

  void _rotate(double degrees) {
    if (_image == null) return;
    if (_mode == 'calibration' || _mode == 'measure') return;

    setState(() {
      _rotation += degrees;
    });
  }

  void _startCalibration() {
    if (_image == null) return;

    setState(() {
      _calibrationRotation = _rotation;
      _calibrationViewScale = _viewScale;
      _calibrationViewOffset = _viewOffset;

      _mode = 'calibration';
      _pending.clear();
      _qrsMarkMode = false;
      _dragQrsWindow = false;
    });

    _setStatus(
      'Отметьте две точки на одной линии сетки на расстоянии ровно 25 мм.',
    );
  }

  void _startMeasurement() {
    if (_pxPerMm == null) {
      _setStatus('Сначала выполните калибровку.', error: true);
      return;
    }

    setState(() {
      _mode = 'measure';
      _pending.clear();
      _qrsMarkMode = false;
    });

    _setStatus('Установите две точки измеряемого интервала.');
  }

  void _onTap(Offset local) {
    if (_image == null) return;

    if (_mode == 'calibration' || _mode == 'measure') {
      final p = _screenToImage(local);

      setState(() {
        _pending.add(p);
      });

      if (_pending.length == 2) {
        if (_mode == 'calibration') {
          _completeCalibration();
        } else {
          _completeMeasurement();
        }
      }

      return;
    }

    final rect = _qrsWindowRect;

    if (rect != null && rect.contains(local)) {
      if (_qrsMarkMode) {
        setState(() {
          _qrsMarks.add(_screenToImage(local));
        });
      }

      return;
    }
  }

  void _completeCalibration() {
    if (_pending.length < 2) return;

    final a = _pending[0];
    final b = _pending[1];

    final dx = b.x - a.x;
    final dy = b.y - a.y;
    final distance = math.sqrt(dx * dx + dy * dy);

    if (distance < 10 || !distance.isFinite) {
      setState(() {
        _pending.clear();
      });

      _setStatus(
        'Точки расположены слишком близко. Выберите более длинный отрезок 25 мм.',
        error: true,
      );

      return;
    }

    setState(() {
      _pxPerMm = distance / 25;

      if (_calibrationRotation != null) {
        _rotation = _calibrationRotation!;
      }

      if (_calibrationViewScale != null) {
        _viewScale = _calibrationViewScale!;
      }

      if (_calibrationViewOffset != null) {
        _viewOffset = _calibrationViewOffset!;
      }

      _calibrationRotation = null;
      _calibrationViewScale = null;
      _calibrationViewOffset = null;

      _pending.clear();
      _mode = 'idle';

      _qrsWindowScreenTopLeft ??= const Offset(16, 16);
    });

    _setStatus(
      'Калибровка выполнена: '
      '${_pxPerMm!.toStringAsFixed(3)} пикс/мм. '
      'Создано окно 150 мм.',
    );
  }

  void _completeMeasurement() {
    final a = _pending[0];
    final b = _pending[1];

    final mm = (_axisX(b) - _axisX(a)).abs() / _pxPerMm!;
    final ms = mm * _msPerMm;

    if (ms <= 0 || !ms.isFinite) {
      _pending.clear();

      _setStatus(
        'Не удалось рассчитать интервал. Проверьте точки.',
        error: true,
      );

      return;
    }

    setState(() {
      _measurements.add(_Measurement(_measureType, a, b, mm, ms, _speed));

      _pending.clear();
      _mode = 'idle';
    });

    _setStatus(
      '${_measureType.title}: ${ms.toStringAsFixed(0)} мс (${mm.toStringAsFixed(2)} мм).',
    );
  }

  void _resetMeasurements() {
    setState(() {
      _measurements.clear();
      _pending.clear();
      _qrsMarks.clear();

      _qrsMarkMode = false;
      _mode = 'idle';

      _pxPerMm = null;
      _qrsWindowScreenTopLeft = null;
    });

    _setStatus('Измерения и калибровка сброшены.');
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 850;

            // Сохраняем прежнюю высоту области ЭКГ.
            // Учитываем высоту прежней панели AppBar (56 px),
            // чтобы после её удаления изображение не стало выше.
            final previousBodyHeight = (constraints.maxHeight - kToolbarHeight)
                .clamp(0.0, constraints.maxHeight);

            final viewerHeight = (previousBodyHeight * .65)
                .clamp(wide ? 350.0 : 300.0, wide ? 700.0 : 600.0)
                .toDouble();

            return Column(
              children: [
                SizedBox(height: viewerHeight, child: _buildViewer(cs, wide)),
                const Divider(height: 1),
                Expanded(child: _buildControls(cs)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildViewer(ColorScheme cs, bool wide) {
    return Column(
      children: [
        // Компактная верхняя панель: камера и галерея подняты вверх.
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _busy
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt, size: 16),
                  label: const Text('Камера', style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: _busy
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library, size: 16),
                  label: const Text(
                    'Изображение',
                    style: TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton.outlined(
                tooltip: 'Повернуть влево на 90°',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 32,
                ),
                padding: EdgeInsets.zero,
                onPressed: _image == null ? null : () => _rotate(-90),
                icon: const Icon(Icons.rotate_left, size: 18),
              ),
              const SizedBox(width: 3),
              IconButton.outlined(
                tooltip: 'Повернуть вправо на 90°',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 32,
                ),
                padding: EdgeInsets.zero,
                onPressed: _image == null ? null : () => _rotate(90),
                icon: const Icon(Icons.rotate_right, size: 18),
              ),
              const SizedBox(width: 3),
              IconButton.outlined(
                tooltip: 'Вписать изображение',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 32,
                ),
                padding: EdgeInsets.zero,
                onPressed: _image == null ? null : _fitImage,
                icon: const Icon(Icons.fit_screen, size: 18),
              ),
            ],
          ),
        ),

        if (_image != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            child: Row(
              children: [
                const Text('Угол', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: _rotation.clamp(-180, 180).toDouble(),
                    min: -180,
                    max: 180,
                    divisions: 360,
                    label: '${_rotation.round()}°',
                    onChanged: (_mode == 'calibration' || _mode == 'measure')
                        ? null
                        : (v) {
                            setState(() => _rotation = v);
                          },
                  ),
                ),
                SizedBox(
                  width: 42,
                  child: Text(
                    '${_rotation.toStringAsFixed(0)}°',
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),

        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              _viewport = Size(c.maxWidth, c.maxHeight);

              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Listener(
                  onPointerSignal: _onPointerSignal,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onScaleStart: _beginGesture,
                    onScaleUpdate: _updateGesture,
                    onScaleEnd: (_) {
                      _dragQrsWindow = false;
                    },
                    onTapUp: (d) => _onTap(d.localPosition),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _EcgPainter(
                        image: _image,
                        rotation: _rotation,
                        scale: _viewScale,
                        offset: _viewOffset,
                        viewport: _viewport,
                        pxPerMm: _pxPerMm,
                        qrsWindowRect: _qrsWindowRect,
                        qrsMarks: _qrsMarks,
                        measurements: _measurements,
                        pending: _pending,
                        pendingMode: _mode,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(10, 4, 10, 5),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _statusError
                ? cs.errorContainer
                : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _status,
            style: TextStyle(
              color: _statusError ? cs.onErrorContainer : cs.onSurfaceVariant,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildControls(ColorScheme cs) {
    final rr = _measurements.where((m) => m.type == _MeasureType.rr).toList();

    final qt = _qt;
    final rrMs = rr.isEmpty ? null : rr.last.ms;

    final qtcB = rrMs != null && qt != null && rrMs > 0
        ? qt / math.sqrt(rrMs / 1000)
        : null;

    final qtcF = rrMs != null && qt != null && rrMs > 0
        ? qt / math.pow(rrMs / 1000, 1 / 3)
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Калибровка и скорость',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 25, label: Text('25 мм/с')),
                    ButtonSegment(value: 50, label: Text('50 мм/с')),
                  ],
                  selected: {_speed},
                  onSelectionChanged: (v) {
                    setState(() => _speed = v.first);
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: _startCalibration,
                    icon: const Icon(Icons.straighten),
                    label: const Text('Калибровать по 25 мм'),
                  ),
                ),
                Text(
                  _pxPerMm == null
                      ? 'Калибровка не выполнена.'
                      : 'Масштаб: ${_pxPerMm!.toStringAsFixed(3)} пикс/мм',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Измерения',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<_MeasureType>(
                  value: _measureType,
                  decoration: const InputDecoration(
                    labelText: 'Тип интервала',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: _MeasureType.values
                      .map(
                        (v) => DropdownMenuItem(value: v, child: Text(v.title)),
                      )
                      .toList(),
                  onChanged: (v) {
                    setState(() => _measureType = v ?? _measureType);
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _startMeasurement,
                    icon: const Icon(Icons.add),
                    label: const Text('Новое измерение'),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _metric(
                      'Последнее',
                      _lastDuration == null
                          ? '—'
                          : '${_lastDuration!.round()} мс',
                    ),
                    _metric(
                      'ЧСС по RR',
                      _heartRate == null
                          ? '—'
                          : '${_heartRate!.round()} уд/мин',
                    ),
                    _metric(
                      'QTc Bazett',
                      qtcB == null ? '—' : '${qtcB.round()} мс',
                    ),
                    _metric(
                      'QTc Fridericia',
                      qtcF == null ? '—' : '${qtcF.round()} мс',
                    ),
                  ],
                ),
                const Divider(),
                if (_measurements.isEmpty)
                  const Text(
                    'Измерений пока нет.',
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  ..._measurements.asMap().entries.map((entry) {
                    final i = entry.key;
                    final m = entry.value;

                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        radius: 13,
                        backgroundColor: m.type.color.withOpacity(.2),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(color: cs.onSurface, fontSize: 11),
                        ),
                      ),
                      title: Text(
                        '${m.type.title}: ${m.ms.toStringAsFixed(1)} мс',
                      ),
                      subtitle: Text(
                        '${m.mm.toStringAsFixed(2)} мм • ${m.speed} мм/с',
                      ),
                      trailing: IconButton(
                        tooltip: 'Удалить',
                        onPressed: () {
                          setState(() => _measurements.removeAt(i));
                        },
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        if (_pxPerMm != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Окно 150 мм — ручной подсчёт QRS',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Используйте окно для ручного подсчёта комплексов QRS '
                    'при неправильном (нерегулярном) ритме. '
                    '150 мм при $_speed мм/с = '
                    '${(150 / _speed).toStringAsFixed(1)} с. '
                    'Перетащите окно непосредственно на изображении ЭКГ.',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Комплексов QRS: ${_qrsMarks.length}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        'ЧСС ≈ ${_qrsMarks.isEmpty ? '—' : (_qrsMarks.length * 60 / (150 / _speed)).round()} уд/мин',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonal(
                        onPressed: () {
                          setState(() {
                            _qrsMarkMode = !_qrsMarkMode;
                          });
                        },
                        child: Text(
                          _qrsMarkMode ? 'Завершить подсчёт' : 'Отмечать QRS',
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          setState(() => _qrsMarks.clear());
                        },
                        child: const Text('Очистить отметки'),
                      ),
                    ],
                  ),
                  if (_qrsMarkMode)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Касайтесь каждого комплекса QRS внутри окна. '
                        'Чтобы переместить окно, сначала завершите подсчёт.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _measurements.isEmpty
                    ? null
                    : () {
                        setState(() => _measurements.removeLast());
                      },
                icon: const Icon(Icons.undo),
                label: const Text('Удалить последнее'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _image == null ? null : _resetMeasurements,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Сбросить всё'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metric(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _EcgPainter extends CustomPainter {
  _EcgPainter({
    required this.image,
    required this.rotation,
    required this.scale,
    required this.offset,
    required this.viewport,
    required this.pxPerMm,
    required this.qrsWindowRect,
    required this.qrsMarks,
    required this.measurements,
    required this.pending,
    required this.pendingMode,
  });

  final ui.Image? image;
  final double rotation;
  final double scale;
  final Offset offset;
  final Size viewport;
  final double? pxPerMm;

  final Rect? qrsWindowRect;
  final List<_Point> qrsMarks;
  final List<_Measurement> measurements;
  final List<_Point> pending;
  final String pendingMode;

  Offset _map(_Point p) {
    final a = rotation * math.pi / 180;

    final dx = p.x - image!.width / 2;
    final dy = p.y - image!.height / 2;

    return Offset(viewport.width / 2, viewport.height / 2) +
        offset +
        Offset(
              dx * math.cos(a) - dy * math.sin(a),
              dx * math.sin(a) + dy * math.cos(a),
            ) *
            scale;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFF171717), BlendMode.src);

    if (image == null) {
      final tp = TextPainter(
        text: const TextSpan(
          text:
              'Загрузите фотографию или скан ЭКГ\n\n'
              'Камера и галерея работают локально',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.5),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: size.width - 40);

      tp.paint(
        canvas,
        Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2),
      );

      return;
    }

    canvas.save();

    canvas.translate(
      viewport.width / 2 + offset.dx,
      viewport.height / 2 + offset.dy,
    );

    canvas.scale(scale);
    canvas.rotate(rotation * math.pi / 180);
    canvas.translate(-image!.width / 2, -image!.height / 2);

    canvas.drawImage(
      image!,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.high,
    );

    canvas.restore();

    for (final m in measurements) {
      _line(canvas, _map(m.a), _map(m.b), m.type.color);
      _dot(canvas, _map(m.a), m.type.color, '');
      _dot(canvas, _map(m.b), m.type.color, '');

      final mid = (_map(m.a) + _map(m.b)) / 2;

      _text(
        canvas,
        '${m.type.title}: ${m.ms.round()} мс',
        mid + const Offset(5, -17),
        m.type.color,
        11,
      );
    }

    for (var i = 0; i < pending.length; i++) {
      _dot(
        canvas,
        _map(pending[i]),
        pendingMode == 'calibration' ? const Color(0xFFFFD166) : Colors.white,
        '${i + 1}',
      );
    }

    for (var i = 0; i < qrsMarks.length; i++) {
      _dot(canvas, _map(qrsMarks[i]), const Color(0xFF49D49A), '${i + 1}');
    }

    if (qrsWindowRect != null && pxPerMm != null) {
      final rect = qrsWindowRect!;

      canvas.drawRect(rect, Paint()..color = const Color(0x29D32F2F));

      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFFD32F2F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      final handle = Rect.fromLTWH(
        rect.left,
        rect.top,
        rect.width,
        math.min(24, rect.height),
      );

      canvas.drawRect(handle, Paint()..color = const Color(0x45D32F2F));

      _text(
        canvas,
        '150 мм',
        rect.topLeft + const Offset(6, 4),
        const Color(0xFFFF7777),
        12,
      );
    }
  }

  void _line(Canvas canvas, Offset a, Offset b, Color color) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  void _dot(Canvas canvas, Offset p, Color color, String label) {
    canvas.drawCircle(p, 5, Paint()..color = color);

    canvas.drawCircle(
      p,
      5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    if (label.isNotEmpty) {
      _text(canvas, label, p + const Offset(7, -13), color, 10);
    }
  }

  void _text(Canvas canvas, String value, Offset p, Color color, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black, blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, p);
  }

  @override
  bool shouldRepaint(covariant _EcgPainter old) => true;
}

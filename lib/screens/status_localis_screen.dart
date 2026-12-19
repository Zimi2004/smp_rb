import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/status_localis_data.dart';

/// Конструктор локального статуса.
/// Все выбранные признаки попадают в текст только после явного выбора.
class StatusLocalisScreen extends StatefulWidget {
  const StatusLocalisScreen({super.key});

  @override
  State<StatusLocalisScreen> createState() => _StatusLocalisScreenState();
}

/// Совместимость со старой карточкой в scales_screen.dart.
typedef LocalStatusScreen = StatusLocalisScreen;

class _StatusLocalisScreenState extends State<StatusLocalisScreen> {
  InjuryType _type = InjuryType.wound;
  BodySide _side = BodySide.right;
  AnatomicalRegion _region = StatusLocalisData.regions.first;
  AnatomicalSite? _site;

  final TextEditingController _detailsController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _sizeController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _depthController = TextEditingController();
  final TextEditingController _mechanismController = TextEditingController();

  String? _woundType;
  String? _woundShape;
  String? _woundEdges;
  String? _bleeding;
  String? _burnCause;
  String? _burnDegree;
  String? _frostbiteDegree;
  String _fractureCertainty = 'Подозрение на перелом';
  String _dislocationCertainty = 'Подозрение на вывих';

  final Set<String> _selectedSigns = {};
  final Set<String> _selectedSurrounding = {};
  final Set<String> _selectedNeurovascular = {};
  final List<String> _entries = [];

  final TextEditingController _finalTextController = TextEditingController();
  final FocusNode _finalTextFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _site = _region.sites.first;
  }

  @override
  void dispose() {
    _detailsController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _sizeController.dispose();
    _areaController.dispose();
    _depthController.dispose();
    _mechanismController.dispose();
    _finalTextController.dispose();
    _finalTextFocusNode.dispose();
    super.dispose();
  }

  void _changeRegion(AnatomicalRegion region) {
    setState(() {
      _region = region;
      _site = region.sites.first;
    });
  }

  void _resetFields({bool clearLocation = false}) {
    _detailsController.clear();
    _lengthController.clear();
    _widthController.clear();
    _sizeController.clear();
    _areaController.clear();
    _depthController.clear();
    _mechanismController.clear();
    _woundType = null;
    _woundShape = null;
    _woundEdges = null;
    _bleeding = null;
    _burnCause = null;
    _burnDegree = null;
    _frostbiteDegree = null;
    _fractureCertainty = 'Подозрение на перелом';
    _dislocationCertainty = 'Подозрение на вывих';
    _selectedSigns.clear();
    _selectedSurrounding.clear();
    _selectedNeurovascular.clear();
    if (clearLocation) {
      _type = InjuryType.wound;
      _side = BodySide.right;
      _region = StatusLocalisData.regions.first;
      _site = _region.sites.first;
    }
  }

  void _applyPreset(QuickPreset preset) {
    final region = StatusLocalisData.regions.firstWhere(
      (item) => item.id == preset.regionId,
    );
    final site = region.sites.firstWhere(
      (item) => item.id == preset.siteId,
      orElse: () => region.sites.first,
    );
    setState(() {
      _resetFields();
      _type = preset.type;
      _side = preset.side;
      _region = region;
      _site = site;
      _detailsController.text = preset.details;
    });
  }

  String _formatNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return '';

    final parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite) {
      return value.trim().replaceAll('.', ',');
    }

    // Не округляем введённое значение, убираем только незначащие нули.
    var result = parsed.toString();
    if (result.contains('.')) {
      result = result.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return result.replaceAll('.', ',');
  }

  String _number(String value, String unit) {
    final formatted = _formatNumber(value);
    return formatted.isEmpty ? '' : '$formatted $unit';
  }

  String _measurements() {
    final length = _lengthController.text.trim();
    final width = _widthController.text.trim();
    final depth = _depthController.text.trim();

    final parts = <String>[];
    if (length.isNotEmpty && width.isNotEmpty) {
      parts.add(
        'размерами ${_formatNumber(length)} × ${_formatNumber(width)} см',
      );
    } else if (length.isNotEmpty) {
      parts.add('длиной ${_number(length, 'см')}');
    } else if (width.isNotEmpty) {
      parts.add('шириной ${_number(width, 'см')}');
    }

    if (_sizeController.text.trim().isNotEmpty) {
      parts.add('размером ${_number(_sizeController.text, 'см')}');
    }
    if (depth.isNotEmpty) {
      parts.add('глубиной ${_number(depth, 'см')}');
    }
    return parts.join(', ');
  }

  String _shapePhrase(String value) {
    switch (value.toLowerCase().trim()) {
      case 'линейная':
      case 'линейная форма':
        return 'линейной формы';
      case 'овальная':
      case 'овальная форма':
        return 'овальной формы';
      case 'округлая':
      case 'округлая форма':
        return 'округлой формы';
      case 'звёздчатая':
      case 'звездчатая':
        return 'звёздчатой формы';
      case 'неправильная':
      case 'неправильная форма':
        return 'неправильной формы';
      default:
        final cleaned = value.trim().replaceFirst(
          RegExp(r'\s+форма$', caseSensitive: false),
          '',
        );
        return '$cleaned формы';
    }
  }

  String _lowerFirst(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toLowerCase()}${value.substring(1)}';
  }

  String _sentence(String value) {
    final cleaned = value.trim().replaceAll(RegExp(r'[.;,\s]+$'), '');
    if (cleaned.isEmpty) return '';
    return '${cleaned[0].toUpperCase()}${cleaned.substring(1)}';
  }

  String _buildWoundEntry(String location, String details) {
    final parts = <String>[];
    final woundName = _woundType?.trim();
    final shape = _woundShape;
    final edges = _woundEdges;
    final measurements = _measurements();

    final woundDescription = StringBuffer();
    if (woundName != null && woundName.isNotEmpty) {
      woundDescription.write('${_lowerFirst(woundName)} рана');
    } else {
      woundDescription.write('рана');
    }
    if (shape != null) {
      woundDescription.write(' ${_shapePhrase(shape)}');
    }
    if (edges != null) {
      woundDescription.write(' с ${_edgeGrammar(edges)} краями');
    }
    if (measurements.isNotEmpty) {
      woundDescription.write(', $measurements');
    }

    parts.add(
      '${_capitalize(location)} имеется ${woundDescription.toString()}',
    );

    if (_bleeding != null && _bleeding!.trim().isNotEmpty) {
      final bleeding = _lowerFirst(_bleeding!.trim());
      if (bleeding.toLowerCase().contains('кровотеч')) {
        parts.add(_sentence('Из раны отмечается $bleeding'));
      } else {
        parts.add(_sentence('Из раны отмечается $bleeding кровотечение'));
      }
    }

    if (details.isNotEmpty) {
      parts.add(_sentence(details));
    }

    for (final item in _selectedSurrounding) {
      final normalized = item.trim().toLowerCase();
      if (normalized.isEmpty) continue;
      if (normalized.contains('кожа вокруг') ||
          normalized.contains('перифокаль')) {
        if (normalized.contains('не измен') ||
            normalized.contains('отсутств')) {
          parts.add('Перифокальные изменения кожи отсутствуют');
        } else {
          parts.add(_sentence(item));
        }
      } else {
        parts.add(_sentence(item));
      }
    }

    return '${parts.join('. ')}.';
  }

  String _buildEntry() {
    final site = _site;
    if (site == null) return '';
    final location = site.phrase(_side);
    final details = _detailsController.text.trim();
    final measurements = _measurements();
    final signs = _selectedSigns.toList();
    final neurovascular = _selectedNeurovascular.toList();
    final clauses = <String>[];

    switch (_type) {
      case InjuryType.wound:
        return _buildWoundEntry(location, details);

      case InjuryType.bruise:
        clauses.add('ушиб мягких тканей');
        final bruiseSize = _sizeController.text.trim();
        if (bruiseSize.isNotEmpty)
          clauses.add('размер участка ${_number(bruiseSize, 'см')}');
        if (signs.isNotEmpty) clauses.add(signs.join(', '));
        if (details.isNotEmpty) clauses.add(details);
        return '$location: ${clauses.join('; ')}.';

      case InjuryType.burn:
        final cause = _burnCause;
        final degree = _burnDegree;
        clauses.add(cause == null ? 'ожог' : 'ожог ($cause)');
        if (degree != null) clauses.add(degree);
        final area = _areaController.text.trim();
        if (area.isNotEmpty)
          clauses.add('площадь поражения ${_formatNumber(area)}% поверхности тела');
        if (signs.isNotEmpty) clauses.add(signs.join(', '));
        if (details.isNotEmpty) clauses.add(details);
        return '$location: ${clauses.join('; ')}.';

      case InjuryType.fracture:
        clauses.add(_fractureCertainty.toLowerCase());
        if (signs.isNotEmpty) clauses.add('отмечаются ${_joinSigns(signs)}');
        if (measurements.isNotEmpty) clauses.add(measurements);
        if (neurovascular.isNotEmpty) clauses.add(neurovascular.join(', '));
        if (details.isNotEmpty) clauses.add(details);
        return '$location: ${clauses.join('; ')}.';

      case InjuryType.dislocation:
        clauses.add(_dislocationCertainty.toLowerCase());
        if (signs.isNotEmpty) clauses.add('отмечаются ${_joinSigns(signs)}');
        if (neurovascular.isNotEmpty) clauses.add(neurovascular.join(', '));
        if (details.isNotEmpty) clauses.add(details);
        return '$location: ${clauses.join('; ')}.';

      case InjuryType.frostbite:
        final mechanism = _mechanismController.text.trim();
        clauses.add('признаки холодового повреждения тканей (отморожения)');
        if (_frostbiteDegree != null) clauses.add(_frostbiteDegree!);
        if (mechanism.isNotEmpty) clauses.add('обстоятельства: $mechanism');
        if (signs.isNotEmpty) clauses.add(signs.join(', '));
        if (details.isNotEmpty) clauses.add(details);
        return '$location: ${clauses.join('; ')}.';
    }
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  String _edgeGrammar(String value) {
    switch (value) {
      case 'ровные':
        return 'ровные';
      case 'неровные':
        return 'неровные';
      case 'осаднённые':
        return 'осаднённые';
      case 'размозжённые':
        return 'размозжённые';
      default:
        return value;
    }
  }

  String _joinSigns(List<String> signs) {
    if (signs.length == 1) return signs.first;
    if (signs.length == 2) return '${signs[0]} и ${signs[1]}';
    return '${signs.sublist(0, signs.length - 1).join(', ')} и ${signs.last}';
  }

  void _addEntry() {
    final text = _buildEntry().trim();
    if (text.isEmpty) return;
    setState(() {
      _entries.add(text);
      _syncFinalText();
      _resetFields();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Повреждение добавлено в локальный статус'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _syncFinalText() {
    _finalTextController.text = _entries.isEmpty
        ? ''
        : 'Локальный статус:\n${_entries.join('\n')}';
  }

  Future<void> _editEntry(int index) async {
    final controller = TextEditingController(text: _entries[index]);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактирование записи'),
        content: TextField(
          controller: controller,
          minLines: 3,
          maxLines: 8,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.isNotEmpty) {
      setState(() {
        _entries[index] = result;
        _syncFinalText();
      });
    }
  }

  void _removeEntry(int index) {
    setState(() {
      _entries.removeAt(index);
      _syncFinalText();
    });
  }

  Future<void> _copyText() async {
    final text = _finalTextController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сначала добавьте повреждение в локальный статус')),
      );
      return;
    }

    try {
      await Clipboard.setData(ClipboardData(text: text));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Локальный статус скопирован'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      // Резервный вариант для браузеров, запрещающих прямую запись
      // в буфер обмена: выделяем весь текст для ручного копирования.
      _finalTextController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _finalTextController.text.length,
      );
      _finalTextFocusNode.requestFocus();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Браузер не разрешил автоматическое копирование. '
            'Текст выделен — нажмите Ctrl+C (или «Копировать» на телефоне).',
          ),
          duration: Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Конструктор локального статуса'),
        actions: [
          IconButton(
            tooltip: 'Очистить форму',
            onPressed: () => setState(() => _resetFields(clearLocation: true)),
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            _sectionTitle(
              'Быстрые шаблоны',
              'Выбери заготовку и уточни признаки',
            ),
            _presetGrid(),
            const SizedBox(height: 20),
            _sectionTitle('1. Вид повреждения'),
            _choiceWrap<InjuryType>(
              values: InjuryType.values,
              selected: _type,
              title: (value) => value.shortTitle,
              onSelected: (value) {
                setState(() {
                  _type = value;
                  _selectedSigns.clear();
                  _selectedSurrounding.clear();
                  _selectedNeurovascular.clear();
                });
              },
            ),
            const SizedBox(height: 20),
            _sectionTitle('2. Анатомическая локализация'),
            _choiceWrap<AnatomicalRegion>(
              values: StatusLocalisData.regions,
              selected: _region,
              title: (value) => value.title,
              onSelected: (value) => _changeRegion(value),
            ),
            const SizedBox(height: 10),
            _choiceWrap<AnatomicalSite>(
              values: _region.sites,
              selected: _site,
              title: (value) => value.title,
              onSelected: (value) => setState(() => _site = value),
              dense: true,
            ),
            const SizedBox(height: 12),
            _choiceWrap<BodySide>(
              values: BodySide.values,
              selected: _side,
              title: (value) => value.title,
              onSelected: (value) => setState(() => _side = value),
            ),
            if (_site != null)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.secondaryContainer.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Локализация в тексте: ${_site!.phrase(_side)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            const SizedBox(height: 20),
            _sectionTitle('3. Характеристики повреждения'),
            ..._buildSpecificFields(),
            const SizedBox(height: 12),
            _textField(
              _detailsController,
              'Дополнительное описание',
              hint: 'Уточняющие сведения, не вошедшие в параметры выше',
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _addEntry,
              icon: const Icon(Icons.add),
              label: const Text('Добавить повреждение в локальный статус'),
            ),
            const SizedBox(height: 24),
            _sectionTitle('Сформированный локальный статус'),
            if (_entries.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: colors.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Добавь одно или несколько повреждений. Каждую запись можно отредактировать или удалить.',
                ),
              )
            else
              ..._entries.asMap().entries.map(
                (entry) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text('${entry.key + 1}. ${entry.value}'),
                    isThreeLine: false,
                    trailing: PopupMenuButton<String>(
                      tooltip: 'Действия',
                      onSelected: (value) {
                        if (value == 'edit') _editEntry(entry.key);
                        if (value == 'delete') _removeEntry(entry.key);
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Редактировать'),
                        ),
                        PopupMenuItem(value: 'delete', child: Text('Удалить')),
                      ],
                    ),
                  ),
                ),
              ),
            if (_entries.isNotEmpty) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _finalTextController,
                focusNode: _finalTextFocusNode,
                minLines: 4,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: 'Итоговый текст (можно дополнительно изменить)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) {},
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _copyText,
                icon: const Icon(Icons.copy),
                label: const Text('Скопировать локальный статус'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, [String? subtitle]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _presetGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: StatusLocalisData.presets.map((preset) {
        return ActionChip(
          label: Text(preset.title),
          onPressed: () => _applyPreset(preset),
        );
      }).toList(),
    );
  }

  Widget _choiceWrap<T>({
    required List<T> values,
    required T? selected,
    required String Function(T) title,
    required ValueChanged<T> onSelected,
    bool dense = false,
  }) {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: values.map((value) {
        final isSelected = value == selected;
        return ChoiceChip(
          label: Text(title(value)),
          selected: isSelected,
          visualDensity: dense ? VisualDensity.compact : VisualDensity.standard,
          onSelected: (_) => onSelected(value),
        );
      }).toList(),
    );
  }

  List<Widget> _buildSpecificFields() {
    switch (_type) {
      case InjuryType.wound:
        return [
          _dropdown(
            label: 'Вид раны',
            value: _woundType,
            items: StatusLocalisData.woundTypes,
            onChanged: (value) => setState(() => _woundType = value),
          ),
          _dropdown(
            label: 'Форма',
            value: _woundShape,
            items: StatusLocalisData.woundShapes,
            onChanged: (value) => setState(() => _woundShape = value),
          ),
          _dropdown(
            label: 'Края раны',
            value: _woundEdges,
            items: StatusLocalisData.woundEdges,
            onChanged: (value) => setState(() => _woundEdges = value),
          ),
          _textField(
            _lengthController,
            'Длина, см',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          _textField(
            _widthController,
            'Ширина, см',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          _textField(
            _depthController,
            'Глубина, см',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          _dropdown(
            label: 'Кровотечение',
            value: _bleeding,
            items: StatusLocalisData.bleedingOptions,
            onChanged: (value) => setState(() => _bleeding = value),
          ),
          _multiSelectSection(
            'Окружающие ткани',
            StatusLocalisData.woundSurroundingOptions,
            _selectedSurrounding,
          ),
        ];
      case InjuryType.bruise:
        return [
          _textField(
            _sizeController,
            'Размер участка, см',
            keyboardType: TextInputType.number,
          ),
          _multiSelectSection(
            'Выявленные признаки',
            StatusLocalisData.bruiseSigns,
            _selectedSigns,
          ),
        ];
      case InjuryType.burn:
        return [
          _dropdown(
            label: 'Причина',
            value: _burnCause,
            items: StatusLocalisData.burnCauses,
            onChanged: (value) => setState(() => _burnCause = value),
          ),
          _dropdown(
            label: 'Степень (если определена)',
            value: _burnDegree,
            items: StatusLocalisData.burnDegrees,
            onChanged: (value) => setState(() => _burnDegree = value),
          ),
          _textField(
            _areaController,
            'Площадь поражения, % поверхности тела',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          _multiSelectSection(
            'Местные признаки',
            StatusLocalisData.burnSigns,
            _selectedSigns,
          ),
        ];
      case InjuryType.fracture:
        return [
          _dropdown(
            label: 'Оценка',
            value: _fractureCertainty,
            items: const [
              'Подозрение на перелом',
              'Перелом подтверждён по имеющимся данным',
            ],
            onChanged: (value) => setState(
              () => _fractureCertainty = value ?? 'Подозрение на перелом',
            ),
          ),
          _multiSelectSection(
            'Выявленные признаки',
            StatusLocalisData.fractureSigns,
            _selectedSigns,
          ),
          _multiSelectSection(
            'Дистальный нейрососудистый статус',
            StatusLocalisData.neurovascularOptions,
            _selectedNeurovascular,
          ),
        ];
      case InjuryType.dislocation:
        return [
          _dropdown(
            label: 'Оценка',
            value: _dislocationCertainty,
            items: const [
              'Подозрение на вывих',
              'Вывих подтверждён по имеющимся данным',
            ],
            onChanged: (value) => setState(
              () => _dislocationCertainty = value ?? 'Подозрение на вывих',
            ),
          ),
          _multiSelectSection(
            'Выявленные признаки',
            StatusLocalisData.dislocationSigns,
            _selectedSigns,
          ),
          _multiSelectSection(
            'Дистальный нейрососудистый статус',
            StatusLocalisData.neurovascularOptions,
            _selectedNeurovascular,
          ),
        ];
      case InjuryType.frostbite:
        return [
          _dropdown(
            label: 'Степень (если установлена)',
            value: _frostbiteDegree,
            items: const [
              'I степень',
              'II степень',
              'III степень',
              'IV степень',
            ],
            onChanged: (value) => setState(() => _frostbiteDegree = value),
          ),
          _textField(
            _mechanismController,
            'Воздействие холода / обстоятельства',
            hint: 'Например: длительное пребывание на холоде',
            maxLines: 2,
          ),
          _multiSelectSection(
            'Местные признаки',
            StatusLocalisData.frostbiteSigns,
            _selectedSigns,
          ),
        ];
    }
  }

  Widget _multiSelectSection(
    String title,
    List<String> options,
    Set<String> selected,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: options.map((option) {
              final active = selected.contains(option);
              return FilterChip(
                label: Text(option),
                selected: active,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      selected.add(option);
                    } else {
                      selected.remove(option);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        minLines: maxLines == 1 ? 1 : maxLines,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

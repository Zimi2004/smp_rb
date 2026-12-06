import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'ecg_prediction.dart';

class EcgClassifierService {
  Interpreter? _interpreter;
  bool get isSupported => true;

  Future<void> loadModel() async {
    _interpreter ??=
        await Interpreter.fromAsset('assets/models/ecg_classifier.tflite');
  }

  Future<List<EcgPrediction>> analyzeBytes(
    Uint8List rawBytes, {
    bool is50mm = true,
  }) async {
    await loadModel();

    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw Exception('Не удалось прочитать изображение');
    }

    // Если скорость ленты 50 мм/с, сжимаем ширину в 2 раза,
    // чтобы привести пропорции зубцов к стандарту 25 мм/с, на котором училась модель
    img.Image scaled = decoded;
    if (is50mm && decoded.width > 10) {
      scaled = img.copyResize(
        decoded,
        width: decoded.width ~/ 2,
        height: decoded.height,
      );
    }

    final resized = img.copyResize(scaled, width: 224, height: 224);

    // Входной тензор [1, 224, 224, 3]
    final input = List.generate(
      1,
      (_) => List.generate(
        224,
        (y) => List.generate(
          224,
          (x) {
            final pixel = resized.getPixel(x, y);
            return [
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          },
        ),
      ),
    );

    // Выходной тензор [1, 4]
    final output = List.generate(1, (_) => List.filled(4, 0.0));
    _interpreter!.run(input, output);

    final probs = output[0];

    final results = <EcgPrediction>[
      EcgPrediction(
        classIndex: 0,
        title: 'Вариант нормы (синусовый ритм без острой очаговой патологии)',
        confidence: probs[0],
        recommendedOrderId: 'order_47',
        recommendedProtocolId: 'stable_angina_diag_2026',
        actionLabel: 'Проверить критерии стенокардии (Пост. № 47)',
      ),
      EcgPrediction(
        classIndex: 1,
        title: 'Признаки острого повреждения / элевации ST (подозрение на STEMI)',
        confidence: probs[1],
        recommendedOrderId: 'order_44',
        recommendedProtocolId: 'oks_st_smp_2026',
        actionLabel: 'Открыть протокол ОКСспсST (Пост. № 44)',
      ),
      EcgPrediction(
        classIndex: 2,
        title: 'Нарушение ритма / проводимости (ФП, ТП, тахи-/брадиаритмия)',
        confidence: probs[2],
        recommendedOrderId: 'order_34',
        recommendedProtocolId: 'afib_flutter_34',
        actionLabel: 'Открыть протокол аритмий (Пост. № 34)',
      ),
      EcgPrediction(
        classIndex: 3,
        title: 'Рубцовые изменения / перенесенный ИМ / ишемия (исключить ОКСбпST)',
        confidence: probs[3],
        recommendedOrderId: 'order_44',
        recommendedProtocolId: 'oks_non_st_smp_2026',
        actionLabel: 'Открыть протокол ОКСбпсST (Пост. № 44)',
      ),
    ];

    results.sort((a, b) => b.confidence.compareTo(a.confidence));
    return results;
  }

  void dispose() {
    _interpreter?.close();
  }
}

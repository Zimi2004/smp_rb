import 'dart:typed_data';
import 'ecg_prediction.dart';

class EcgClassifierService {
  bool get isSupported => false;

  Future<void> loadModel() async {}

  Future<List<EcgPrediction>> analyzeBytes(
    Uint8List rawBytes, {
    bool is50mm = true,
  }) async {
    return [];
  }

  void dispose() {}
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ambulance_docs_free/ecg/domain/ecg_analysis_models.dart';

void main() {
  group('EcgLeadCoverage', () {
    test('six limb leads are not reported as a complete 12-lead ECG', () {
      final coverage = EcgLeadCoverage(
        detectedLeads: {
          EcgLead.i, EcgLead.ii, EcgLead.iii,
          EcgLead.avr, EcgLead.avl, EcgLead.avf,
        },
      );
      expect(coverage.isComplete12Lead, isFalse);
      expect(coverage.missingLeads, contains(EcgLead.v1));
      expect(coverage.missingLeads, contains(EcgLead.v6));
    });

    test('all standard leads are recognized as complete', () {
      final coverage = EcgLeadCoverage(
        detectedLeads: EcgLead.values.toSet(),
      );
      expect(coverage.isComplete12Lead, isTrue);
      expect(coverage.missingLeads, isEmpty);
    });

    test('rejects a detected lead outside the expected layout', () {
      expect(
        () => EcgLeadCoverage(
          detectedLeads: {EcgLead.v1},
          expectedLeads: {EcgLead.i, EcgLead.ii},
        ),
        throwsArgumentError,
      );
    });
  });

  group('EcgSignal', () {
    test('validates sample rate and finite sample values', () {
      expect(
        () => EcgSignal(
          samplesByLead: {EcgLead.ii: [0.1, 0.2]},
          samplingRateHz: 0,
          paperSpeed: EcgPaperSpeed.mm25,
          gain: EcgGain.mmPerMv10,
        ),
        throwsArgumentError,
      );
      expect(
        () => EcgSignal(
          samplesByLead: {EcgLead.ii: [0.1, double.nan]},
          samplingRateHz: 500,
          paperSpeed: EcgPaperSpeed.mm25,
          gain: EcgGain.mmPerMv10,
        ),
        throwsArgumentError,
      );
    });

    test('calculates signal duration from the longest lead', () {
      final signal = EcgSignal(
        samplesByLead: {
          EcgLead.i: List.filled(500, 0.0),
          EcgLead.ii: List.filled(1000, 0.0),
        },
        samplingRateHz: 500,
        paperSpeed: EcgPaperSpeed.mm25,
        gain: EcgGain.mmPerMv10,
      );
      expect(signal.duration, const Duration(seconds: 2));
    });
  });

  test('unreadable quality blocks automated measurements', () {
    final quality = EcgQualityAssessment(
      status: EcgQualityStatus.unreadable,
      issues: const ['Сильное размытие'],
    );
    expect(quality.permitsAutomatedMeasurements, isFalse);
  });

  test('measurement without a valid numeric value is not usable', () {
    const measurement = EcgMeasurement(
      code: 'qtc',
      label: 'QTc',
      unit: 'мс',
      method: 'Не удалось определить конец зубца T',
      isValid: false,
      limitation: 'Низкое качество сигнала',
    );
    expect(measurement.hasUsableValue, isFalse);
  });
}

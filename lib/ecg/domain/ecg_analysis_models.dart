import 'dart:collection';

/// Paper recording speed selected by the operator or read from the ECG export.
enum EcgPaperSpeed { mm25, mm50 }

/// Paper calibration. Do not assume 10 mm/mV when it has not been verified.
enum EcgGain { mmPerMv5, mmPerMv10, mmPerMv20 }

enum EcgLead { i, ii, iii, avr, avl, avf, v1, v2, v3, v4, v5, v6 }

enum EcgQualityStatus { acceptable, limited, unreadable }

enum EcgAnalysisSource { local, server }

enum EcgAnalysisStatus { completed, incomplete, rejected, failed }

enum EcgFindingSeverity { informational, attention, urgent }

/// Describes which leads were actually detected or supplied.
/// Missing leads are never inferred from the recording layout.
class EcgLeadCoverage {
  EcgLeadCoverage({
    required Set<EcgLead> detectedLeads,
    Iterable<EcgLead> expectedLeads = EcgLead.values,
  }) : detectedLeads = UnmodifiableSetView(Set<EcgLead>.of(detectedLeads)),
       expectedLeads = UnmodifiableSetView(Set<EcgLead>.of(expectedLeads)) {
    if (this.detectedLeads.any((lead) => !this.expectedLeads.contains(lead))) {
      throw ArgumentError('Detected leads must be part of expectedLeads.');
    }
  }

  final Set<EcgLead> detectedLeads;
  final Set<EcgLead> expectedLeads;

  Set<EcgLead> get missingLeads =>
      UnmodifiableSetView(expectedLeads.difference(detectedLeads));

  bool get isComplete => missingLeads.isEmpty;
  bool get isComplete12Lead => EcgLead.values.every(detectedLeads.contains);
}

/// Digitized voltage samples for one or more leads.
/// Values are expressed in millivolts; calibration must be verified upstream.
class EcgSignal {
  EcgSignal({
    required Map<EcgLead, List<double>> samplesByLead,
    required this.samplingRateHz,
    required this.paperSpeed,
    required this.gain,
  }) : samplesByLead = UnmodifiableMapView({
         for (final entry in samplesByLead.entries)
           entry.key: List<double>.unmodifiable(entry.value),
       }) {
    if (!samplingRateHz.isFinite || samplingRateHz <= 0) {
      throw ArgumentError.value(samplingRateHz, 'samplingRateHz');
    }
    if (this.samplesByLead.isEmpty) {
      throw ArgumentError('At least one ECG lead is required.');
    }
    for (final entry in this.samplesByLead.entries) {
      if (entry.value.isEmpty ||
          entry.value.any((sample) => !sample.isFinite)) {
        throw ArgumentError(
          'ECG samples must be non-empty finite values for lead ${entry.key}.',
        );
      }
    }
  }

  final Map<EcgLead, List<double>> samplesByLead;
  final double samplingRateHz;
  final EcgPaperSpeed paperSpeed;
  final EcgGain gain;

  Duration get duration {
    final longest = samplesByLead.values
        .map((samples) => samples.length)
        .reduce((a, b) => a > b ? a : b);
    return Duration(
      microseconds: (longest / samplingRateHz * Duration.microsecondsPerSecond)
          .round(),
    );
  }
}

/// Quality is categorical; it is not diagnostic confidence.
class EcgQualityAssessment {
  EcgQualityAssessment({
    required this.status,
    required List<String> issues,
    this.details,
  }) : issues = List.unmodifiable(issues);

  final EcgQualityStatus status;
  final List<String> issues;
  final String? details;

  bool get permitsAutomatedMeasurements =>
      status != EcgQualityStatus.unreadable;
}

class EcgMeasurement {
  const EcgMeasurement({
    required this.code,
    required this.label,
    required this.unit,
    required this.method,
    required this.isValid,
    this.value,
    this.limitation,
    this.lead,
  });

  final String code;
  final String label;
  final String unit;
  final String method;
  final bool isValid;
  final double? value;
  final String? limitation;
  final EcgLead? lead;

  bool get hasUsableValue => isValid && value != null && value!.isFinite;
}

class EcgFinding {
  EcgFinding({
    required this.code,
    required this.title,
    required this.description,
    required this.severity,
    required List<EcgLead> leads,
    required List<String> evidence,
  }) : leads = List.unmodifiable(leads),
       evidence = List.unmodifiable(evidence);

  final String code;
  final String title;
  final String description;
  final EcgFindingSeverity severity;
  final List<EcgLead> leads;
  final List<String> evidence;
}

/// Shared result envelope for local and server analysis.
/// The sources remain separately identifiable in the UI.
class EcgAnalysisResult {
  EcgAnalysisResult({
    required this.analysisId,
    required this.source,
    required this.status,
    required this.createdAt,
    required this.quality,
    required this.leadCoverage,
    required List<EcgMeasurement> measurements,
    required List<EcgFinding> findings,
    required List<String> limitations,
    this.modelVersion,
  }) : measurements = List.unmodifiable(measurements),
       findings = List.unmodifiable(findings),
       limitations = List.unmodifiable(limitations) {
    if (analysisId.trim().isEmpty) {
      throw ArgumentError.value(analysisId, 'analysisId');
    }
    if (modelVersion != null && modelVersion!.trim().isEmpty) {
      throw ArgumentError.value(modelVersion, 'modelVersion');
    }
  }

  final String analysisId;
  final EcgAnalysisSource source;
  final EcgAnalysisStatus status;
  final DateTime createdAt;
  final EcgQualityAssessment quality;
  final EcgLeadCoverage leadCoverage;
  final List<EcgMeasurement> measurements;
  final List<EcgFinding> findings;
  final List<String> limitations;
  final String? modelVersion;

  bool get hasComplete12Lead => leadCoverage.isComplete12Lead;
}

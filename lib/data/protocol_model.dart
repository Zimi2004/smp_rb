class MedicalOrder {
  final String id;
  final String shortTitle;
  final String fullTitle;
  final String description;
  final List<ProtocolItem> protocols;

  const MedicalOrder({
    required this.id,
    required this.shortTitle,
    required this.fullTitle,
    required this.description,
    required this.protocols,
  });
}

class MedicationItem {
  final String name;
  final String dose;
  final String note;
  final String? concentration;
  final String? dilution;
  final String? route;
  final String? repetition;
  final String? restrictions;

  const MedicationItem({
    required this.name,
    required this.dose,
    this.note = '',
    this.concentration,
    this.dilution,
    this.route,
    this.repetition,
    this.restrictions,
  });
}

class ProtocolItem {
  final String id;
  final String orderTitle;
  final String category;
  final String title;
  final String? mkbCode;
  final List<String> steps;
  final String? warning;
  final String? imageAsset;
  final List<MedicationItem> medications;
  final String? medicationNotice;

  const ProtocolItem({
    required this.id,
    required this.orderTitle,
    required this.category,
    required this.title,
    this.mkbCode,
    required this.steps,
    this.warning,
    this.imageAsset,
    this.medications = const [],
    this.medicationNotice,
  });
}

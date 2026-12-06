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

class ProtocolItem {
  final String id;
  final String orderTitle;
  final String category;
  final String title;
  final String? mkbCode;
  final List<String> steps;
  final String? warning;
  final String? imageAsset;

  const ProtocolItem({
    required this.id,
    required this.orderTitle,
    required this.category,
    required this.title,
    this.mkbCode,
    required this.steps,
    this.warning,
    this.imageAsset,
  });
}

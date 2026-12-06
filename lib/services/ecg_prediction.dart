class EcgPrediction {
  final int classIndex;
  final String title;
  final double confidence;
  final String recommendedOrderId;
  final String recommendedProtocolId;
  final String actionLabel;

  const EcgPrediction({
    required this.classIndex,
    required this.title,
    required this.confidence,
    required this.recommendedOrderId,
    required this.recommendedProtocolId,
    required this.actionLabel,
  });
}

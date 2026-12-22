/// Сопоставление нормативных документов приложения с PDF из архива.
///
/// В карту включаются только документы, для которых в архиве найден PDF.
/// DOCX и отсутствующие в архиве документы намеренно не подменяются копиями.
class OriginalDocument {
  final String title;
  final String assetPath;

  const OriginalDocument({required this.title, required this.assetPath});
}

const Map<String, OriginalDocument> originalDocumentsByOrderId = {
  'order_1': OriginalDocument(
    title: 'Оригинал постановления № 1 от 05.01.2026',
    assetPath: 'assets/documents/order_1.pdf',
  ),
  'order_12': OriginalDocument(
    title: 'Оригинал постановления № 12 от 28.01.2025',
    assetPath: 'assets/documents/order_12.pdf',
  ),
  'order_17': OriginalDocument(
    title: 'Оригинал постановления № 17 от 27.01.2023',
    assetPath: 'assets/documents/order_17.pdf',
  ),
  'order_17_obstetrics': OriginalDocument(
    title: 'Оригинал постановления № 17 от 19.02.2018',
    assetPath: 'assets/documents/order_17_obstetrics.pdf',
  ),
  'order_31': OriginalDocument(
    title: 'Оригинал постановления № 31 от 13.03.2025',
    assetPath: 'assets/documents/order_31.pdf',
  ),
  'order_34': OriginalDocument(
    title: 'Оригинал постановления № 34 от 25.04.2026',
    assetPath: 'assets/documents/order_34.pdf',
  ),
  'order_38': OriginalDocument(
    title: 'Оригинал постановления № 38 от 25.04.2026',
    assetPath: 'assets/documents/order_38.pdf',
  ),
  'order_38_det_pulm': OriginalDocument(
    title: 'Оригинал постановления № 38 от 25.04.2025',
    assetPath: 'assets/documents/order_38_det_pulm.pdf',
  ),
  'order_40': OriginalDocument(
    title: 'Оригинал постановления № 40 от 02.05.2025',
    assetPath: 'assets/documents/order_40.pdf',
  ),
  'order_43': OriginalDocument(
    title: 'Оригинал постановления № 43 от 28.04.2026',
    assetPath: 'assets/documents/order_43.pdf',
  ),
  'order_44': OriginalDocument(
    title: 'Оригинал постановления № 44 от 28.04.2026',
    assetPath: 'assets/documents/order_44.pdf',
  ),
  'order_46': OriginalDocument(
    title: 'Оригинал постановления № 46 от 28.04.2026',
    assetPath: 'assets/documents/order_46.pdf',
  ),
  'order_47': OriginalDocument(
    title: 'Оригинал постановления № 47 от 28.04.2026',
    assetPath: 'assets/documents/order_47.pdf',
  ),
  'order_64': OriginalDocument(
    title: 'Оригинал постановления № 64 от 07.08.2018',
    assetPath: 'assets/documents/order_64.pdf',
  ),
  'order_64_2026': OriginalDocument(
    title: 'Оригинал постановления № 64 от 29.05.2026',
    assetPath: 'assets/documents/order_64_2026.pdf',
  ),
  'order_73': OriginalDocument(
    title: 'Оригинал постановления № 73 от 18.06.2026',
    assetPath: 'assets/documents/order_73.pdf',
  ),
  'order_84': OriginalDocument(
    title: 'Оригинал постановления № 84 от 30.04.2024',
    assetPath: 'assets/documents/order_84.pdf',
  ),
  'order_90_preg_cvd': OriginalDocument(
    title: 'Оригинал постановления № 90 от 13.08.2026',
    assetPath: 'assets/documents/order_90_preg_cvd.pdf',
  ),
  'order_99': OriginalDocument(
    title: 'Оригинал постановления № 99 от 23.08.2021',
    assetPath: 'assets/documents/order_99.pdf',
  ),
  'order_100': OriginalDocument(
    title: 'Оригинал постановления № 100 от 13.06.2023',
    assetPath: 'assets/documents/order_100.pdf',
  ),
  'order_118': OriginalDocument(
    title: 'Оригинал постановления № 118 от 17.08.2023',
    assetPath: 'assets/documents/order_118.pdf',
  ),
  'order_119': OriginalDocument(
    title: 'Оригинал постановления № 119 от 18.08.2023',
    assetPath: 'assets/documents/order_119.pdf',
  ),
  'order_179': OriginalDocument(
    title: 'Оригинал постановления № 179 от 04.11.2025',
    assetPath: 'assets/documents/order_179.pdf',
  ),
  'order_204': OriginalDocument(
    title: 'Оригинал постановления № 204 от 18.12.2023',
    assetPath: 'assets/documents/order_204.pdf',
  ),
  'order_737': OriginalDocument(
    title: 'Оригинал приказа № 737 от 23.05.2024',
    assetPath: 'assets/documents/order_737.pdf',
  ),
  'order_768': OriginalDocument(
    title: 'Оригинал постановления № 768 от 05.07.2012',
    assetPath: 'assets/documents/order_768.pdf',
  ),
  'order_825': OriginalDocument(
    title: 'Оригинал приказа № 825 от 17.07.2026',
    assetPath: 'assets/documents/order_825.pdf',
  ),
  'order_978': OriginalDocument(
    title: 'Оригинал приказа № 978 от 28.06.2023',
    assetPath: 'assets/documents/order_978.pdf',
  ),
  'order_1030': OriginalDocument(
    title: 'Оригинал приказа № 1030 от 30.09.2010',
    assetPath: 'assets/documents/order_1030.pdf',
  ),
  'order_1110': OriginalDocument(
    title: 'Оригинал приказа № 1110 от 24.09.2012',
    assetPath: 'assets/documents/order_1110.pdf',
  ),
};

OriginalDocument? originalDocumentForOrder(String orderId) =>
    originalDocumentsByOrderId[orderId];

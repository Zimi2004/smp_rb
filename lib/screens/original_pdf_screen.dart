import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../data/original_documents.dart';

/// Встроенный просмотр оригинального нормативного документа из assets.
/// PDF загружается из ресурсов приложения и доступен без интернета.
class OriginalPdfScreen extends StatelessWidget {
  final OriginalDocument document;

  const OriginalPdfScreen({
    super.key,
    required this.document,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          document.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: PdfViewer.asset(document.assetPath),
    );
  }
}

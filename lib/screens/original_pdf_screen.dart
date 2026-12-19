import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:pdfrx/pdfrx.dart';

import '../data/original_documents.dart';

/// Встроенный просмотр оригинального нормативного документа.
class OriginalPdfScreen extends StatelessWidget {
  final OriginalDocument document;

  const OriginalPdfScreen({super.key, required this.document});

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
      body: PdfViewer.asset(
        document.assetPath,
        params: PdfViewerParams(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,

          loadingBannerBuilder: (context, bytesDownloaded, totalBytes) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Загрузка оригинала документа...'),
                ],
              ),
            );
          },

          errorBannerBuilder: (context, error, stackTrace, documentRef) {
            debugPrint('PDF LOAD ERROR: $error');
            debugPrint('PDF STACK TRACE: $stackTrace');
            debugPrint('PDF ASSET: ${document.assetPath}');

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 56,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Не удалось открыть оригинал документа',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Информация для диагностики:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        'Файл: ${document.assetPath}\n\n'
                        'Ошибка: $error\n\n'
                        'Трассировка:\n$stackTrace',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Вернуться к приказу'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

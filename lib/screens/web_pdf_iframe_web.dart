import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:ui_web' as ui_web;
import 'package:web/web.dart' as web;

Widget getWebPdfView(String pdfUrl, String uniqueId) {
  if (!kIsWeb) {
    return const SizedBox.shrink();
  }
  
  String normalizedUrl = pdfUrl;
  if (pdfUrl.contains('127.0.0.1:8000')) {
    normalizedUrl = pdfUrl.replaceAll('127.0.0.1:8000', 'localhost:8000');
  }

  final String viewType = 'pdf-iframe-${uniqueId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}';
  
  ui_web.platformViewRegistry.registerViewFactory(
    viewType,
    (int viewId) {
      final iframe = web.document.createElement('iframe') as web.HTMLIFrameElement;
      iframe.src = normalizedUrl;
      iframe.style.border = 'none';
      iframe.style.width = '100%';
      iframe.style.height = '100%';
      return iframe;
    },
  );

  return HtmlElementView(viewType: viewType);
}

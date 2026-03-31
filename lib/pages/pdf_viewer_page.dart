import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../theme/app_tokens.dart';

class PdfViewerPage extends StatelessWidget {
  const PdfViewerPage({super.key, required this.url, required this.title});

  final String url;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.scaffold,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(title, style: AppTokens.poppins(weight: FontWeight.w600)),
      ),
      body: SfPdfViewer.network(url),
    );
  }
}
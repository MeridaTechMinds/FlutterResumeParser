import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import 'web_pdf_iframe.dart';

class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;
  final String candidateName;

  const PdfViewerScreen({
    super.key,
    required this.pdfUrl,
    required this.candidateName,
  });

  static void showModal(BuildContext context, String pdfUrl, String candidateName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PdfViewerScreen(pdfUrl: pdfUrl, candidateName: candidateName),
    );
  }

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  late PdfViewerController _pdfViewerController;
  Uint8List? _pdfBytes;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pdfViewerController = PdfViewerController();
    if (!kIsWeb) {
      _loadPdfData();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadPdfData() async {
    if (widget.pdfUrl.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'PDF URL is empty or invalid.';
        });
      }
      return;
    }

    try {
      final dio = Dio();
      final response = await dio.get<List<int>>(
        widget.pdfUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200 && response.data != null) {
        if (mounted) {
          setState(() {
            _pdfBytes = Uint8List.fromList(response.data!);
            _isLoading = false;
          });
        }
      } else {
        throw Exception('HTTP Status ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error downloading PDF bytes: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openInNewTab() async {
    if (widget.pdfUrl.isNotEmpty) {
      String targetUrl = widget.pdfUrl;
      if (kIsWeb && targetUrl.contains('127.0.0.1:8000')) {
        targetUrl = targetUrl.replaceAll('127.0.0.1:8000', 'localhost:8000');
      }
      final uri = Uri.parse(targetUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: AppTheme.darkBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle pill
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.borderSubtle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header Toolbar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf, color: AppTheme.primaryAccent, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.candidateName,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Text(
                        'Parsed PDF Resume',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.open_in_new, color: AppTheme.primaryAccent),
                  tooltip: 'Open PDF in Browser',
                  onPressed: _openInNewTab,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderSubtle),

          // PDF Viewer Body
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              child: Stack(
                children: [
                  // Web Chrome Native IFrame PDF Viewer
                  if (kIsWeb && widget.pdfUrl.isNotEmpty)
                    getWebPdfView(widget.pdfUrl, widget.candidateName)

                  // Mobile / Desktop Native PDF Viewer
                  else if (_pdfBytes != null)
                    SfPdfViewer.memory(
                      _pdfBytes!,
                      controller: _pdfViewerController,
                      onDocumentLoadFailed: (details) {
                        setState(() {
                          _errorMessage = 'Failed to render PDF: ${details.description}';
                        });
                      },
                    )
                  else if (!_isLoading && widget.pdfUrl.isNotEmpty)
                    SfPdfViewer.network(
                      widget.pdfUrl,
                      controller: _pdfViewerController,
                      onDocumentLoadFailed: (details) {
                        setState(() {
                          _errorMessage = 'Failed to load PDF document.\n(${details.description})';
                        });
                      },
                    ),

                  if (_isLoading && !kIsWeb)
                    const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: AppTheme.primaryIndigo),
                          SizedBox(height: 16),
                          Text(
                            'Loading PDF Document...',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    ),

                  if (_errorMessage != null && !_isLoading)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, size: 48, color: AppTheme.coralAccent),
                            const SizedBox(height: 12),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _openInNewTab,
                              icon: const Icon(Icons.open_in_new),
                              label: const Text('Open PDF Directly'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryIndigo,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

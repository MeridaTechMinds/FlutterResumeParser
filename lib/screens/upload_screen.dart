import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/resume_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_toast.dart';

class UploadScreen extends StatefulWidget {
  final VoidCallback? onUploadSuccess;

  const UploadScreen({super.key, this.onUploadSuccess});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  // Mode 0: Single PDF, Mode 1: Multiple PDFs, Mode 2: Bulk ZIP Archive
  int _selectedMode = 0;

  // Selected files state
  PlatformFile? _singleFile;
  List<PlatformFile> _multipleFiles = [];
  PlatformFile? _zipFile;

  bool _isSelectingFile = false;

  Future<void> _pickFiles() async {
    setState(() => _isSelectingFile = true);
    try {
      if (_selectedMode == 0) {
        // Single PDF Upload
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          withData: true,
        );

        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          if (file.extension?.toLowerCase() == 'pdf') {
            setState(() {
              _singleFile = file;
            });
          } else {
            if (mounted) CustomToast.showError(context, 'Only .pdf files are supported');
          }
        }
      } else if (_selectedMode == 1) {
        // Multiple PDF Upload
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          allowMultiple: true,
          withData: true,
        );

        if (result != null && result.files.isNotEmpty) {
          final pdfFiles = result.files.where((f) => f.extension?.toLowerCase() == 'pdf').toList();
          if (pdfFiles.isNotEmpty) {
            setState(() {
              _multipleFiles = pdfFiles;
            });
          } else {
            if (mounted) CustomToast.showError(context, 'Please select valid .pdf files');
          }
        }
      } else if (_selectedMode == 2) {
        // Bulk ZIP Archive Upload
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['zip'],
          withData: true,
        );

        if (result != null && result.files.isNotEmpty) {
          final file = result.files.first;
          if (file.extension?.toLowerCase() == 'zip') {
            setState(() {
              _zipFile = file;
            });
          } else {
            if (mounted) CustomToast.showError(context, 'Only .zip archive files are supported');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        CustomToast.showError(context, 'Failed to pick files: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isSelectingFile = false);
      }
    }
  }

  Future<void> _uploadAndParse() async {
    final provider = Provider.of<ResumeProvider>(context, listen: false);

    if (_selectedMode == 0) {
      // Single Upload
      if (_singleFile == null || _singleFile!.bytes == null) {
        CustomToast.showError(context, 'Please select a PDF file');
        return;
      }

      final result = await provider.uploadResumeFile(
        fileBytes: _singleFile!.bytes!,
        fileName: _singleFile!.name,
      );

      if (mounted) {
        if (result != null) {
          CustomToast.showSuccess(
            context,
            'Parsed candidate resume for ${result.name}!',
          );
          setState(() => _singleFile = null);
          if (widget.onUploadSuccess != null) widget.onUploadSuccess!();
        } else {
          CustomToast.showError(
            context,
            provider.errorMessage ?? 'Failed to parse single PDF',
          );
        }
      }
    } else if (_selectedMode == 1) {
      // Multiple Upload
      if (_multipleFiles.isEmpty) {
        CustomToast.showError(context, 'Please select multiple PDF files');
        return;
      }

      final fileList = _multipleFiles
          .where((f) => f.bytes != null)
          .map((f) => {'bytes': f.bytes!, 'name': f.name})
          .toList();

      final results = await provider.uploadMultipleResumes(files: fileList);

      if (mounted) {
        if (results.isNotEmpty) {
          CustomToast.showSuccess(
            context,
            'Successfully uploaded & parsed ${results.length} candidate resumes!',
          );
          setState(() => _multipleFiles = []);
          if (widget.onUploadSuccess != null) widget.onUploadSuccess!();
        } else {
          CustomToast.showError(
            context,
            provider.errorMessage ?? 'Failed to parse multiple PDFs',
          );
        }
      }
    } else if (_selectedMode == 2) {
      // Bulk ZIP Upload
      if (_zipFile == null || _zipFile!.bytes == null) {
        CustomToast.showError(context, 'Please select a .zip archive');
        return;
      }

      final results = await provider.uploadZipResume(
        zipBytes: _zipFile!.bytes!,
        zipFileName: _zipFile!.name,
      );

      if (mounted) {
        if (results.isNotEmpty) {
          CustomToast.showSuccess(
            context,
            'Successfully extracted & parsed ${results.length} resumes from ZIP archive!',
          );
          setState(() => _zipFile = null);
          if (widget.onUploadSuccess != null) widget.onUploadSuccess!();
        } else {
          CustomToast.showError(
            context,
            provider.errorMessage ?? 'Failed to extract & parse ZIP archive',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ResumeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload & Parse Resumes'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Upload Mode Selection',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Select your preferred upload mode below. Every resume is automatically parsed without AI.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
              const SizedBox(height: 16),

              // 3-Way Mode Segmented Selector Bar
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.cardSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderSubtle),
                ),
                child: Row(
                  children: [
                    _buildModeTab(0, 'Single PDF', Icons.description_outlined),
                    _buildModeTab(1, 'Multiple PDFs', Icons.copy_outlined),
                    _buildModeTab(2, 'Bulk ZIP', Icons.folder_zip_outlined),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Dropzone Container
              GestureDetector(
                onTap: provider.isUploading ? null : _pickFiles,
                child: Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: AppTheme.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _hasSelectedFiles() ? AppTheme.primaryIndigo : AppTheme.borderSubtle,
                      width: _hasSelectedFiles() ? 2 : 1,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryIndigo.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getModeIcon(),
                          size: 42,
                          color: AppTheme.primaryAccent,
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true))
                       .scale(duration: 1500.ms, begin: const Offset(0.96, 0.96), end: const Offset(1.04, 1.04)),

                      const SizedBox(height: 14),
                      Text(
                        _getDropzoneTitle(),
                        style: TextStyle(
                          color: _hasSelectedFiles() ? AppTheme.primaryAccent : AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _getDropzoneSubtitle(),
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              // Selected Files Preview List for Multiple Mode
              if (_selectedMode == 1 && _multipleFiles.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Selected PDF Files (${_multipleFiles.length})',
                            style: const TextStyle(
                              color: AppTheme.primaryAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() => _multipleFiles = []),
                            child: const Text('Clear All', style: TextStyle(color: AppTheme.coralAccent, fontSize: 12)),
                          ),
                        ],
                      ),
                      const Divider(color: AppTheme.borderSubtle, height: 1),
                      const SizedBox(height: 8),
                      ..._multipleFiles.map((f) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          children: [
                            const Icon(Icons.picture_as_pdf, color: AppTheme.coralAccent, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                f.name,
                                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${(f.size / 1024).toStringAsFixed(1)} KB',
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Progress Bar
              if (provider.isUploading)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.cardSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _getUploadingLabel(),
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            '${(provider.uploadProgress * 100).toInt()}%',
                            style: const TextStyle(
                              color: AppTheme.primaryAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: provider.uploadProgress > 0 ? provider.uploadProgress : null,
                          backgroundColor: AppTheme.elevatedSurface,
                          color: AppTheme.primaryIndigo,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                )

              // Submit / Action Buttons
              else ...[
                if (_hasSelectedFiles()) ...[
                  ElevatedButton.icon(
                    onPressed: provider.isUploading ? null : _uploadAndParse,
                    icon: const Icon(Icons.bolt, size: 20),
                    label: Text(_getActionButtonLabel(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryIndigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _pickFiles,
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: const Text('Change Selected File(s)'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textSecondary,
                      side: const BorderSide(color: AppTheme.borderSubtle),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: _isSelectingFile ? null : _pickFiles,
                    icon: Icon(_getModeIcon(), size: 20),
                    label: Text(_getPickButtonLabel(), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryIndigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeTab(int index, String label, IconData icon) {
    final isSelected = _selectedMode == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMode = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryIndigo : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? Colors.white : AppTheme.textMuted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textMuted,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _hasSelectedFiles() {
    if (_selectedMode == 0) return _singleFile != null;
    if (_selectedMode == 1) return _multipleFiles.isNotEmpty;
    if (_selectedMode == 2) return _zipFile != null;
    return false;
  }

  IconData _getModeIcon() {
    if (_selectedMode == 0) return Icons.description_outlined;
    if (_selectedMode == 1) return Icons.copy_outlined;
    return Icons.folder_zip_outlined;
  }

  String _getDropzoneTitle() {
    if (_selectedMode == 0) {
      return _singleFile != null ? _singleFile!.name : 'Tap to select a Single PDF file';
    } else if (_selectedMode == 1) {
      return _multipleFiles.isNotEmpty ? '${_multipleFiles.length} PDF Files Selected' : 'Tap to select Multiple PDF files';
    } else {
      return _zipFile != null ? _zipFile!.name : 'Tap to select a Bulk ZIP Archive';
    }
  }

  String _getDropzoneSubtitle() {
    if (_selectedMode == 0) {
      return _singleFile != null ? '${(_singleFile!.size / 1024).toStringAsFixed(1)} KB' : 'Supports .PDF file format';
    } else if (_selectedMode == 1) {
      return _multipleFiles.isNotEmpty ? 'Ready for multi-file regex parsing' : 'Select multiple PDF files simultaneously';
    } else {
      return _zipFile != null ? '${(_zipFile!.size / (1024 * 1024)).toStringAsFixed(2)} MB' : 'Upload .ZIP archive containing PDF resumes';
    }
  }

  String _getActionButtonLabel() {
    if (_selectedMode == 0) return 'Parse Single Resume';
    if (_selectedMode == 1) return 'Parse All ${_multipleFiles.length} Resumes Now';
    return 'Extract & Parse ZIP Resumes';
  }

  String _getPickButtonLabel() {
    if (_selectedMode == 0) return 'Select Single PDF';
    if (_selectedMode == 1) return 'Select Multiple PDFs';
    return 'Select Bulk ZIP Archive';
  }

  String _getUploadingLabel() {
    if (_selectedMode == 0) return 'Uploading & Parsing PDF...';
    if (_selectedMode == 1) return 'Uploading & Parsing ${_multipleFiles.length} PDFs...';
    return 'Unpacking ZIP & Parsing Resumes...';
  }
}

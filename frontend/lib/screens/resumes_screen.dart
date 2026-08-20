import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/resume_provider.dart';
import '../models/resume.dart';
import '../theme/app_theme.dart';
import '../widgets/resume_card.dart';
import '../widgets/custom_toast.dart';
import 'pdf_viewer_screen.dart';

class ResumesScreen extends StatefulWidget {
  const ResumesScreen({super.key});

  @override
  State<ResumesScreen> createState() => _ResumesScreenState();
}

class _ResumesScreenState extends State<ResumesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Delete Action Confirmation Alert Dialog
  void _confirmDelete(BuildContext context, Resume resume) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.coralAccent),
            SizedBox(width: 10),
            Text('Delete Resume?'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${resume.name}"? This action cannot be undone and will delete the stored PDF file.',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(dialogContext);
              final provider = Provider.of<ResumeProvider>(context, listen: false);
              nav.pop();
              final success = await provider.deleteResumeById(resume.id);
              if (context.mounted) {
                if (success) {
                  CustomToast.showSuccess(context, 'Resume deleted successfully');
                } else {
                  CustomToast.showError(context, provider.errorMessage ?? 'Failed to delete resume');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.coralAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Manual Metadata Edit Dialog
  void _showEditDialog(BuildContext context, Resume resume) {
    final nameCtrl = TextEditingController(text: resume.name);
    final roleCtrl = TextEditingController(text: resume.appliedRole);
    final phoneCtrl = TextEditingController(text: resume.phone);
    final emailCtrl = TextEditingController(text: resume.email);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Resume Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roleCtrl,
                decoration: const InputDecoration(labelText: 'Applied Role'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email Address'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(dialogContext);
              final provider = Provider.of<ResumeProvider>(context, listen: false);
              nav.pop();
              final success = await provider.updateResumeDetails(
                id: resume.id,
                name: nameCtrl.text,
                appliedRole: roleCtrl.text,
                phone: phoneCtrl.text,
                email: emailCtrl.text,
              );
              if (context.mounted) {
                if (success) {
                  CustomToast.showSuccess(context, 'Resume details updated!');
                } else {
                  CustomToast.showError(context, provider.errorMessage ?? 'Failed to update details');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryIndigo,
              foregroundColor: Colors.white,
            ),
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  // Replace PDF File Action
  Future<void> _replacePdfFile(BuildContext context, Resume resume) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          if (!context.mounted) return;
          final provider = Provider.of<ResumeProvider>(context, listen: false);
          final success = await provider.replaceResumePdfFile(
            id: resume.id,
            newFileBytes: file.bytes!,
            newFileName: file.name,
          );
          if (context.mounted) {
            if (success) {
              CustomToast.showSuccess(context, 'PDF replaced & re-parsed successfully!');
            } else {
              CustomToast.showError(context, provider.errorMessage ?? 'Failed to replace PDF');
            }
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        CustomToast.showError(context, 'File picker error: ${e.toString()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ResumeProvider>(
      builder: (context, provider, child) {
        final resumes = provider.resumes;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Manage Resumes'),
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Search Input Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => provider.setSearchQuery(val),
                    decoration: InputDecoration(
                      hintText: 'Filter resumes...',
                      prefixIcon: const Icon(Icons.search, color: AppTheme.textMuted),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppTheme.textMuted),
                              onPressed: () {
                                _searchController.clear();
                                provider.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),

                // Resumes List with Slide-out Animation on Delete
                Expanded(
                  child: provider.isLoading && resumes.isEmpty
                      ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryIndigo))
                      : resumes.isEmpty
                          ? const Center(
                              child: Text(
                                'No resumes available to manage.',
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              itemCount: resumes.length,
                              itemBuilder: (context, index) {
                                final resume = resumes[index];
                                return Dismissible(
                                  key: Key(resume.id),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    margin: const EdgeInsets.only(bottom: 14),
                                    decoration: BoxDecoration(
                                      color: AppTheme.coralAccent,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.delete_forever, color: Colors.white, size: 28),
                                        SizedBox(height: 4),
                                        Text('Delete', style: TextStyle(color: Colors.white, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  confirmDismiss: (direction) async {
                                    _confirmDelete(context, resume);
                                    return false; // Confirmed inside dialog
                                  },
                                  child: ResumeCard(
                                    resume: resume,
                                    animationIndex: index,
                                    onViewPdf: () {
                                      PdfViewerScreen.showModal(
                                        context,
                                        resume.fileUrl,
                                        resume.name,
                                      );
                                    },
                                    onEdit: () => _showEditDialog(context, resume),
                                    onDelete: () => _confirmDelete(context, resume),
                                    onReplacePdf: () => _replacePdfFile(context, resume),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

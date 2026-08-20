import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/resume_provider.dart';
import '../models/resume.dart';
import '../theme/app_theme.dart';
import '../widgets/resume_card.dart';
import '../widgets/custom_toast.dart';
import '../services/file_saver_service.dart';

class HomeScreen extends StatefulWidget {
  final Function(int tabIndex)? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 1;
  static const int _pageSize = 10;

  // Multi-Selection State
  bool _isSelectionMode = false;
  final Set<String> _selectedResumeIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ResumeProvider>(context, listen: false).fetchResumes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      _selectedResumeIds.clear();
    });
  }

  void _toggleSelectAll(List<Resume> visibleResumes) {
    setState(() {
      final visibleIds = visibleResumes.map((r) => r.id).toSet();
      if (_selectedResumeIds.containsAll(visibleIds)) {
        _selectedResumeIds.removeAll(visibleIds);
      } else {
        _selectedResumeIds.addAll(visibleIds);
      }
    });
  }

  void _confirmDeleteSingle(BuildContext context, ResumeProvider provider, Resume resume) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardSurface,
        title: const Text('Delete Resume', style: TextStyle(color: AppTheme.textPrimary)),
        content: Text('Are you sure you want to delete ${resume.name}\'s resume?', style: const TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coralAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.deleteResume(resume.id);
              CustomToast.showSuccess(context, 'Deleted resume successfully');
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmBulkDelete(BuildContext context, ResumeProvider provider) {
    if (_selectedResumeIds.isEmpty) return;

    final count = _selectedResumeIds.length;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardSurface,
        title: const Text('Bulk Delete Resumes', style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Are you sure you want to permanently delete $count selected resume${count > 1 ? 's' : ''}?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.delete_forever, size: 18),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coralAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              final idsToDelete = _selectedResumeIds.toList();
              final success = await provider.bulkDeleteResumes(idsToDelete);

              if (mounted) {
                if (success) {
                  CustomToast.showSuccess(context, 'Successfully deleted $count resumes!');
                  setState(() {
                    _selectedResumeIds.clear();
                    _isSelectionMode = false;
                  });
                } else {
                  CustomToast.showError(context, provider.errorMessage ?? 'Bulk delete failed');
                }
              }
            },
            label: Text('Delete ($count)', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _handleExport(BuildContext context, ResumeProvider provider, String format) async {
    final idsToExport = _selectedResumeIds.toList();
    if (idsToExport.isEmpty) return;

    CustomToast.showInfo(context, 'Exporting ${idsToExport.length} candidates...');

    List<int>? bytes;
    String defaultFileName = 'candidates_export.csv';

    if (format == 'excel') {
      bytes = await provider.exportResumesExcel(idsToExport);
      defaultFileName = 'candidates_export.xlsx';
    } else {
      bytes = await provider.exportResumesCsv(idsToExport);
      defaultFileName = 'candidates_export.csv';
    }

    if (bytes != null && bytes.isNotEmpty) {
      final savedPath = await FileSaverService.saveToDownloads(
        bytes: bytes,
        fileName: defaultFileName,
      );

      if (mounted) {
        if (savedPath != null) {
          final fileBasename = savedPath.replaceAll('\\', '/').split('/').last;
          CustomToast.showSuccess(
            context,
            'Exported to Downloads: $fileBasename',
          );
        } else {
          CustomToast.showSuccess(context, 'Export completed successfully!');
        }
      }
    } else {
      if (mounted) {
        CustomToast.showError(context, provider.errorMessage ?? 'Export failed');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ResumeProvider>(
      builder: (context, provider, child) {
        final resumes = provider.resumes;
        final totalCount = provider.allResumes.length;

        // Calculate 10 items/page pagination slice
        final totalItems = resumes.length;
        int totalPages = (totalItems / _pageSize).ceil();
        if (totalPages < 1) totalPages = 1;

        if (_currentPage > totalPages) {
          _currentPage = totalPages;
        }

        final startIndex = (totalItems == 0) ? 0 : (_currentPage - 1) * _pageSize;
        int endIndex = startIndex + _pageSize;
        if (endIndex > totalItems) endIndex = totalItems;

        final pageResumes = (totalItems == 0) ? <Resume>[] : resumes.sublist(startIndex, endIndex);

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () => provider.fetchResumes(),
              color: AppTheme.primaryIndigo,
              backgroundColor: AppTheme.cardSurface,
              child: CustomScrollView(
                slivers: [
                  // App Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Resume Parser Dashboard',
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Deterministic Rule-Based PDF Engine',
                                    style: TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  // Compact Header Metric Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.cardSurface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: AppTheme.borderSubtle),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.description_outlined, size: 16, color: AppTheme.primaryAccent),
                                        const SizedBox(width: 6),
                                        const Text(
                                          'Total: ',
                                          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                        ),
                                        Text(
                                          '$totalCount',
                                          style: const TextStyle(
                                            color: AppTheme.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.refresh, color: AppTheme.primaryAccent),
                                    onPressed: () => provider.fetchResumes(),
                                    tooltip: 'Refresh List',
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Search Bar
                          TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() => _currentPage = 1);
                              provider.setSearchQuery(val);
                            },
                            decoration: InputDecoration(
                              hintText: 'Search by candidate name, role, email, phone...',
                              prefixIcon: const Icon(Icons.search, color: AppTheme.textMuted),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, color: AppTheme.textMuted),
                                      onPressed: () {
                                        _searchController.clear();
                                        provider.setSearchQuery('');
                                        setState(() => _currentPage = 1);
                                      },
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // List Header Controls & Multiple Delete Mode Toggle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _isSelectionMode
                                    ? 'Selected (${_selectedResumeIds.length}/$totalItems)'
                                    : 'Candidate Resumes ($totalItems)',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Row(
                                children: [
                                  if (totalItems > 0) ...[
                                    if (_isSelectionMode) ...[
                                      TextButton(
                                        onPressed: () => _toggleSelectAll(resumes),
                                        child: Text(
                                          _selectedResumeIds.length == totalItems ? 'Deselect All' : 'Select All',
                                          style: const TextStyle(color: AppTheme.tealAccent, fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    OutlinedButton.icon(
                                      onPressed: _toggleSelectionMode,
                                      icon: Icon(
                                        _isSelectionMode ? Icons.close : Icons.checklist_outlined,
                                        size: 14,
                                      ),
                                      label: Text(
                                        _isSelectionMode ? 'Cancel' : 'Select Multiple',
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _isSelectionMode ? AppTheme.coralAccent : AppTheme.primaryAccent,
                                        side: BorderSide(
                                          color: _isSelectionMode ? AppTheme.coralAccent : AppTheme.primaryAccent,
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),

                  // Loading state
                  if (provider.isLoading && resumes.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(color: AppTheme.primaryIndigo),
                      ),
                    )

                  // Empty state
                  else if (resumes.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppTheme.cardSurface,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppTheme.borderSubtle),
                                ),
                                child: const Icon(
                                  Icons.folder_open_outlined,
                                  size: 54,
                                  color: AppTheme.textMuted,
                                ),
                              ).animate().scale(duration: 500.ms),
                              const SizedBox(height: 16),
                              Text(
                                provider.searchQuery.isNotEmpty
                                    ? 'No resumes matching "${provider.searchQuery}"'
                                    : 'No resumes uploaded yet',
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )

                  // Resumes List (10 Cards per Page with Multi-Select)
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final resume = pageResumes[index];
                            final isSelected = _selectedResumeIds.contains(resume.id);

                            return ResumeCard(
                              resume: resume,
                              animationIndex: index,
                              isSelectionMode: _isSelectionMode,
                              isSelected: isSelected,
                              onSelectToggle: () {
                                setState(() {
                                  if (isSelected) {
                                    _selectedResumeIds.remove(resume.id);
                                  } else {
                                    _selectedResumeIds.add(resume.id);
                                  }
                                });
                              },
                              onDelete: () => _confirmDeleteSingle(context, provider, resume),
                            );
                          },
                          childCount: pageResumes.length,
                        ),
                      ),
                    ),

                    // Simple Pagination Footer Bar ("1 of 3")
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.cardSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                              icon: const Icon(Icons.arrow_back_ios, size: 14),
                              label: const Text('Prev', style: TextStyle(fontSize: 12)),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.primaryAccent,
                                disabledForegroundColor: AppTheme.textMuted,
                              ),
                            ),
                            Text(
                              '$_currentPage of $totalPages',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                              icon: const Icon(Icons.arrow_forward_ios, size: 14),
                              label: const Text('Next', style: TextStyle(fontSize: 12)),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.primaryAccent,
                                disabledForegroundColor: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          bottomNavigationBar: _selectedResumeIds.isNotEmpty
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: AppTheme.cardSurface,
                    border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black45,
                        blurRadius: 10,
                        offset: Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${_selectedResumeIds.length} selected',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: [
                            // Export Menu Button (Excel & CSV)
                            PopupMenuButton<String>(
                              onSelected: (fmt) => _handleExport(context, provider, fmt),
                              color: AppTheme.cardSurface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(color: AppTheme.borderSubtle),
                              ),
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(
                                  value: 'excel',
                                  child: Row(
                                    children: [
                                      Icon(Icons.table_chart_outlined, color: AppTheme.tealAccent, size: 18),
                                      SizedBox(width: 8),
                                      Text('Export as Excel (.xlsx)', style: TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'csv',
                                  child: Row(
                                    children: [
                                      Icon(Icons.description_outlined, color: AppTheme.primaryAccent, size: 18),
                                      SizedBox(width: 8),
                                      Text('Export as CSV (.csv)', style: TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ],
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryIndigo.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppTheme.primaryIndigo.withValues(alpha: 0.4)),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.download_outlined, color: AppTheme.primaryAccent, size: 18),
                                    SizedBox(width: 4),
                                    Text(
                                      'Export',
                                      style: TextStyle(
                                        color: AppTheme.primaryAccent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Icon(Icons.arrow_drop_down, color: AppTheme.primaryAccent, size: 18),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Delete Selected Button
                            ElevatedButton.icon(
                              onPressed: () => _confirmBulkDelete(context, provider),
                              icon: const Icon(Icons.delete_forever, size: 18),
                              label: Text('Delete (${_selectedResumeIds.length})'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.coralAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/resume.dart';
import '../theme/app_theme.dart';

class ResumeCard extends StatelessWidget {
  final Resume resume;
  final VoidCallback? onViewPdf;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onReplacePdf;
  final int animationIndex;

  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback? onSelectToggle;

  const ResumeCard({
    super.key,
    required this.resume,
    this.onViewPdf,
    this.onEdit,
    this.onDelete,
    this.onReplacePdf,
    this.animationIndex = 0,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onSelectToggle,
  });

  String _cleanName(String name) {
    if (name.isEmpty) return 'Candidate Name';
    // Collapse multiple consecutive spaces
    return name.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _formatIndianPhone(String phone) {
    if (phone.isEmpty) return 'N/A';
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 10) {
      final last10 = digits.substring(digits.length - 10);
      return '+91 ${last10.substring(0, 5)} ${last10.substring(5)}';
    }
    return phone;
  }

  @override
  Widget build(BuildContext context) {
    final cleanName = _cleanName(resume.name);

    return GestureDetector(
      onTap: isSelectionMode ? onSelectToggle : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryIndigo.withValues(alpha: 0.12) : AppTheme.cardSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryIndigo : AppTheme.borderSubtle,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Avatar + Name + Badges + Delete
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isSelectionMode) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Checkbox(
                        value: isSelected,
                        onChanged: (_) => onSelectToggle?.call(),
                        activeColor: AppTheme.primaryIndigo,
                        checkColor: Colors.white,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],

                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.primaryIndigo.withValues(alpha: 0.25),
                    child: Text(
                      cleanName.isNotEmpty ? cleanName[0].toUpperCase() : 'C',
                      style: const TextStyle(
                        color: AppTheme.primaryAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cleanName,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        
                        // Side-by-Side Badges Row (Font Size 10)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryIndigo.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: AppTheme.primaryIndigo.withValues(alpha: 0.35)),
                                ),
                                child: Text(
                                  resume.appliedRole.isNotEmpty ? resume.appliedRole : 'Software Engineer',
                                  style: const TextStyle(
                                    color: AppTheme.primaryAccent,
                                    fontSize: 10.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (resume.qualifications.isNotEmpty && resume.qualifications != 'Not Specified') ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppTheme.tealAccent.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(color: AppTheme.tealAccent.withValues(alpha: 0.35)),
                                  ),
                                  child: Text(
                                    resume.qualifications,
                                    style: const TextStyle(
                                      color: AppTheme.tealAccent,
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  if (!isSelectionMode && onDelete != null) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppTheme.coralAccent, size: 19),
                      tooltip: 'Delete Resume',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: onDelete,
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 10),
              const Divider(color: AppTheme.borderSubtle, height: 1),
              const SizedBox(height: 10),

              // Bottom Grid: Email, Phone, Date, Exp
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildInfoChip(
                      icon: Icons.email_outlined,
                      text: resume.email.isNotEmpty ? resume.email : 'N/A',
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    icon: Icons.phone_outlined,
                    text: _formatIndianPhone(resume.phone),
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    icon: Icons.calendar_today_outlined,
                    text: resume.submissionDate.isNotEmpty ? resume.submissionDate : 'Recent',
                  ),
                  if (resume.experience.isNotEmpty && resume.experience != 'Not Specified') ...[
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.history_outlined,
                      text: resume.experience,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms, delay: (30 * animationIndex).ms)
     .slideY(begin: 0.05, end: 0, duration: 300.ms);
  }

  Widget _buildInfoChip({required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textMuted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../../models/backup_item.dart';
import '../../models/project.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/formatters.dart';
import '../common/app_button.dart';
import '../common/app_icon_button.dart';
import '../common/app_text_field.dart';
import '../common/spinner.dart';
import '../project_card/project_paths_view.dart';
import '../project_card/project_status_badge.dart';

class ProjectDetailPane extends StatefulWidget {
  final Project project;
  final int index;
  final String? busyAction;
  final List<BackupItem> historyRows;
  final bool isHistoryLoading;
  final Future<bool> Function(int index, String note) onBackup;
  final VoidCallback onEdit;
  final VoidCallback onRemove;
  final VoidCallback onPreview;
  final VoidCallback onOpenSource;
  final VoidCallback onOpenDestination;
  final Future<bool> Function(List<String> filenames) onDeleteBackups;
  final Function(String msg, String type) showToast;

  const ProjectDetailPane({
    super.key,
    required this.project,
    required this.index,
    this.busyAction,
    required this.historyRows,
    required this.isHistoryLoading,
    required this.onBackup,
    required this.onEdit,
    required this.onRemove,
    required this.onPreview,
    required this.onOpenSource,
    required this.onOpenDestination,
    required this.onDeleteBackups,
    required this.showToast,
  });

  @override
  State<ProjectDetailPane> createState() => _ProjectDetailPaneState();
}

class _ProjectDetailPaneState extends State<ProjectDetailPane> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBackingUp = widget.busyAction == 'backup';
    final isCleaning = widget.busyAction == 'cleanup';
    final isBusy = isBackingUp || isCleaning;
    final lastBackup = widget.project.lastBackup.isNotEmpty
        ? widget.project.lastBackup
        : 'Never';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Name, Version, Status, Actions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.project.name,
                            style: AppTypography.heading5.copyWith(
                              color: AppColors.neutral9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxxs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.neutral4,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'v${widget.project.version}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.neutral9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ProjectStatusBadge(status: widget.project.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Last backup: $lastBackup  •  Source: ${Formatters.formatBytes(widget.project.srcSize)} (${widget.project.srcCount} files)  •  Destination: ${Formatters.formatBytes(widget.project.dstSize)} (${widget.project.dstCount} files)',
                      style: AppTypography.body.copyWith(
                        color: AppColors.neutral8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIconButton(
                    icon: const PhosphorIcon(
                      PhosphorIconsDuotone.eye,
                      size: 18,
                    ),
                    hoverIcon: const PhosphorIcon(
                      PhosphorIconsFill.eye,
                      size: 18,
                    ),
                    tooltip: 'Preview',
                    disabled: isBusy,
                    onClick: widget.onPreview,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppIconButton(
                    icon: const PhosphorIcon(
                      PhosphorIconsDuotone.gearSix,
                      size: 18,
                    ),
                    hoverIcon: const PhosphorIcon(
                      PhosphorIconsFill.gearSix,
                      size: 18,
                    ),
                    tooltip: 'Project Settings',
                    disabled: isBusy,
                    onClick: widget.onEdit,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppIconButton(
                    icon: const PhosphorIcon(
                      PhosphorIconsDuotone.trash,
                      size: 18,
                      color: AppColors.dangerBase,
                    ),
                    hoverIcon: const PhosphorIcon(
                      PhosphorIconsFill.trash,
                      size: 18,
                      color: AppColors.dangerBase,
                    ),
                    tooltip: 'Remove Project',
                    disabled: isBusy,
                    onClick: widget.onRemove,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Source & Destination
          ProjectPathsView(
            project: widget.project,
            onOpenSource: widget.onOpenSource,
            onOpenDestination: widget.onOpenDestination,
            showToast: widget.showToast,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Backup Action Bar
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _noteController,
                    placeholder: 'Optional backup note...',
                    disabled: isBusy,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppButton(
                  variant: ButtonVariant.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  icon: isBackingUp
                      ? const Spinner(size: 16)
                      : const PhosphorIcon(
                          PhosphorIconsDuotone.cloudArrowUp,
                          size: 18,
                        ),
                  hoverIcon: isBackingUp
                      ? null
                      : const PhosphorIcon(
                          PhosphorIconsFill.cloudArrowUp,
                          size: 18,
                        ),
                  text: isBackingUp ? 'Backing up...' : 'Backup Now',
                  onClick: isBusy
                      ? null
                      : () async {
                          final ok = await widget.onBackup(
                            widget.index,
                            _noteController.text.trim(),
                          );
                          if (ok && mounted) {
                            _noteController.clear();
                          }
                        },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Inline History Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BACKUP HISTORY',
                style: AppTypography.label.copyWith(
                  color: AppColors.neutral8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                '${widget.historyRows.length} ${widget.historyRows.length == 1 ? 'version' : 'versions'}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.neutral8,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.isHistoryLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(child: Spinner(size: 24)),
            )
          else if (widget.historyRows.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.neutral0,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neutral3),
              ),
              child: Center(
                child: Text(
                  'No backups recorded yet.',
                  style: AppTypography.body.copyWith(color: AppColors.neutral7),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: AppColors.neutral0,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neutral3),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.historyRows.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.neutral3),
                itemBuilder: (context, idx) {
                  final item = widget.historyRows[idx];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    item.filename,
                                    style: AppTypography.body.copyWith(
                                      color: AppColors.neutral9.withValues(
                                        alpha: 0.85,
                                      ),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Text(
                                    item.timestamp,
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.neutral7,
                                    ),
                                  ),
                                ],
                              ),
                              if (item.note.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  item.note,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.neutral8,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          Formatters.formatBytes(item.size),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.neutral8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AppIconButton(
                          icon: const PhosphorIcon(
                            PhosphorIconsDuotone.trash,
                            size: 16,
                            color: AppColors.dangerBase,
                          ),
                          hoverIcon: const PhosphorIcon(
                            PhosphorIconsFill.trash,
                            size: 16,
                            color: AppColors.dangerBase,
                          ),
                          tooltip: 'Delete Backup',
                          onClick: () =>
                              widget.onDeleteBackups([item.filename]),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

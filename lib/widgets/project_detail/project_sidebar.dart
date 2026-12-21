import 'package:material_ui/material_ui.dart';
import '../../models/project.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../project_card/project_status_badge.dart';

class ProjectSidebar extends StatelessWidget {
  final List<Project> projects;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const ProjectSidebar({
    super.key,
    required this.projects,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      decoration: const BoxDecoration(
        color: AppColors.neutral0,
        border: Border(right: BorderSide(color: AppColors.neutral3, width: 1)),
      ),
      child: ListView.separated(
        itemCount: projects.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, color: AppColors.neutral3),
        itemBuilder: (context, index) {
          final project = projects[index];
          final isSelected = index == selectedIndex;
          final lastBackup = project.lastBackup.isNotEmpty
              ? project.lastBackup
              : 'Never';

          return _ProjectSidebarItem(
            project: project,
            lastBackup: lastBackup,
            isSelected: isSelected,
            onTap: () => onSelect(index),
          );
        },
      ),
    );
  }
}

class _ProjectSidebarItem extends StatefulWidget {
  final Project project;
  final String lastBackup;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProjectSidebarItem({
    required this.project,
    required this.lastBackup,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ProjectSidebarItem> createState() => _ProjectSidebarItemState();
}

class _ProjectSidebarItemState extends State<_ProjectSidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isSelected
        ? AppColors.neutral3
        : _isHovered
        ? AppColors.neutral2
        : Colors.transparent;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border(
              left: BorderSide(
                color: widget.isSelected
                    ? AppColors.primaryBase
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.project.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        color: widget.isSelected
                            ? AppColors.neutral10
                            : AppColors.neutral8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'v${widget.project.version}',
                    style: AppTypography.label.copyWith(
                      color: AppColors.neutral8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ProjectStatusBadge(status: widget.project.status),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      widget.lastBackup,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: AppTypography.tagline.copyWith(
                        color: AppColors.neutral8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                widget.project.source,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.label.copyWith(color: AppColors.neutral8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

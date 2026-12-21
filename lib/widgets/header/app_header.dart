import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/app_constants.dart';
import '../../utils/window_utils.dart';
import '../common/app_button.dart';

class _TrafficLightButton extends StatefulWidget {
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _TrafficLightButton({
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_TrafficLightButton> createState() => _TrafficLightButtonState();
}

class _TrafficLightButtonState extends State<_TrafficLightButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: _isHovered
              ? Icon(widget.icon, size: 8, color: AppColors.neutral0)
              : null,
        ),
      ),
    );
  }
}

class _TrafficLightGroup extends StatelessWidget {
  final bool isMaximized;
  final VoidCallback onMinimize;
  final VoidCallback onMaximizeRestore;
  final VoidCallback onClose;

  const _TrafficLightGroup({
    required this.isMaximized,
    required this.onMinimize,
    required this.onMaximizeRestore,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TrafficLightButton(
          color: AppColors.windowMinimize,
          icon: PhosphorIconsBold.minus,
          onTap: onMinimize,
        ),
        const SizedBox(width: 8),
        _TrafficLightButton(
          color: AppColors.windowMaximize,
          icon: isMaximized
              ? PhosphorIconsBold.arrowsInSimple
              : PhosphorIconsBold.arrowsOutSimple,
          onTap: onMaximizeRestore,
        ),
        const SizedBox(width: 8),
        _TrafficLightButton(
          color: AppColors.windowClose,
          icon: PhosphorIconsBold.x,
          onTap: onClose,
        ),
      ],
    );
  }
}

class AppHeader extends StatefulWidget {
  final VoidCallback onAddProject;
  final VoidCallback onOpenGlobalSettings;
  final VoidCallback? onCheckForUpdate;

  const AppHeader({
    super.key,
    required this.onAddProject,
    required this.onOpenGlobalSettings,
    this.onCheckForUpdate,
  });

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  bool _isMaximized = false;
  Window? _window;
  ListenerId? _listenerId;

  @override
  void initState() {
    super.initState();
    _initWindow();
  }

  void _initWindow() {
    final window = getAppWindow();
    _window = window;
    if (window != null) {
      _isMaximized = window.isMaximized;
      _listenerId = window.addListener((event) {
        if (event is WindowMaximizedEvent) {
          if (mounted) setState(() => _isMaximized = true);
        } else if (event is WindowRestoredEvent ||
            event is WindowResizedEvent) {
          if (mounted) {
            final max = window.isMaximized;
            if (_isMaximized != max) {
              setState(() => _isMaximized = max);
            }
          }
        }
      });
    }
  }

  @override
  void dispose() {
    if (_listenerId != null) {
      _window?.removeListener(_listenerId!);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: AppColors.neutral1,
        border: Border(bottom: BorderSide(color: AppColors.neutral3, width: 1)),
      ),
      child: Row(
        children: [
          DragToMoveArea(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: AppSpacing.md),
                Text(
                  'Friday Backup Manager',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.neutral9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DragToMoveArea(
              child: Container(
                height: double.infinity,
                color: Colors.transparent,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                variant: ButtonVariant.secondary,
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                icon: const PhosphorIcon(
                  PhosphorIconsDuotone.gitCommit,
                  size: 18,
                ),
                hoverIcon: const PhosphorIcon(
                  PhosphorIconsFill.gitCommit,
                  size: 18,
                ),
                text: 'Updates',
                onClick:
                    widget.onCheckForUpdate ??
                    () => launchUrl(
                      Uri.parse(AppConstants.updateUrl),
                      mode: LaunchMode.externalApplication,
                    ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppButton(
                variant: ButtonVariant.secondary,
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                icon: const PhosphorIcon(
                  PhosphorIconsDuotone.gearSix,
                  size: 18,
                ),
                hoverIcon: const PhosphorIcon(
                  PhosphorIconsFill.gearSix,
                  size: 18,
                ),
                text: 'Settings',
                onClick: widget.onOpenGlobalSettings,
              ),
              const SizedBox(width: AppSpacing.xs),
              AppButton(
                variant: ButtonVariant.primary,
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                icon: const PhosphorIcon(
                  PhosphorIconsDuotone.folderSimplePlus,
                  size: 18,
                ),
                hoverIcon: const PhosphorIcon(
                  PhosphorIconsFill.folderSimplePlus,
                  size: 18,
                ),
                text: 'Add Project',
                onClick: widget.onAddProject,
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.xxl),
          _TrafficLightGroup(
            isMaximized: _isMaximized,
            onMinimize: () {
              getAppWindow()?.minimize();
            },
            onMaximizeRestore: () {
              final window = getAppWindow();
              if (window != null) {
                if (window.isMaximized) {
                  window.unmaximize();
                } else {
                  window.maximize();
                }
              }
            },
            onClose: () {
              getAppWindow()?.close();
            },
          ),
          const SizedBox(width: AppSpacing.md),
        ],
      ),
    );
  }
}

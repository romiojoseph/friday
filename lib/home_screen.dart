import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'models/backup_item.dart';
import 'models/project.dart';
import 'providers/backup_provider.dart';
import 'services/backup_service.dart';
import 'services/explorer_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_spacing.dart';
import 'theme/app_typography.dart';
import 'utils/app_constants.dart';
import 'widgets/common/app_button.dart';
import 'widgets/common/spinner.dart';
import 'widgets/common/toast_overlay.dart';
import 'widgets/dialogs/confirm_dialog.dart';
import 'widgets/dialogs/global_settings_dialog.dart';
import 'widgets/dialogs/preview_dialog.dart';
import 'widgets/dialogs/project_settings_dialog.dart';
import 'widgets/header/app_header.dart';
import 'widgets/project_detail/project_detail_pane.dart';
import 'widgets/project_detail/project_sidebar.dart';

class HomeScreen extends StatefulWidget {
  final BackupProvider provider;

  const HomeScreen({super.key, required this.provider});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<ToastData> _toasts = [];
  int _selectedIndex = 0;
  final Map<String, List<BackupItem>> _historyCache = {};
  List<BackupItem> _historyRows = [];
  bool _isHistoryLoading = false;
  String? _loadedHistorySource;

  @override
  void initState() {
    super.initState();
    widget.provider.onToast = _showToast;
    _loadHistoryForSelected();
  }

  Future<void> _loadHistoryForSelected({bool force = false}) async {
    final projects = widget.provider.projects;
    if (projects.isEmpty) {
      if (mounted) {
        setState(() {
          _historyRows = [];
          _loadedHistorySource = null;
        });
      }
      return;
    }
    if (_selectedIndex >= projects.length) {
      _selectedIndex = projects.length - 1;
    }
    final proj = projects[_selectedIndex];
    if (!force && _loadedHistorySource == proj.source) return;

    if (!force && _historyCache.containsKey(proj.source)) {
      setState(() {
        _historyRows = _historyCache[proj.source]!;
        _isHistoryLoading = false;
        _loadedHistorySource = proj.source;
      });
      return;
    }

    setState(() => _isHistoryLoading = true);
    final rows = await widget.provider.fetchBackups(_selectedIndex);
    if (!mounted) return;
    setState(() {
      _historyCache[proj.source] = rows;
      _historyRows = rows;
      _isHistoryLoading = false;
      _loadedHistorySource = proj.source;
    });
  }

  void _showToast(String text, String type) {
    if (!mounted) return;
    setState(() {
      _toasts.add(
        ToastData(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          text: text,
          type: type,
        ),
      );
    });
  }

  void _dismissToast(String id) {
    if (!mounted) return;
    setState(() {
      _toasts.removeWhere((t) => t.id == id);
    });
  }

  Future<void> _onAddProject() async {
    await ProjectSettingsDialog.show(
      context,
      settings: widget.provider.settings,
      onSave: (proj) async {
        final ok = await widget.provider.addProject(proj);
        if (ok) {
          _showToast('Project added successfully!', 'success');
        } else {
          _showToast('Failed to add project.', 'error');
        }
      },
    );
  }

  Future<void> _onEditProject(int index) async {
    final project = widget.provider.projects[index];
    await ProjectSettingsDialog.show(
      context,
      project: project,
      settings: widget.provider.settings,
      onSave: (updated) async {
        final ok = await widget.provider.editProject(index, updated);
        if (ok) {
          _showToast('Project updated successfully!', 'success');
        } else {
          _showToast('Failed to update project.', 'error');
        }
      },
    );
  }

  Future<void> _onRemoveProject(int index) async {
    final project = widget.provider.projects[index];
    final ok = await ConfirmDialog.show(
      context,
      title: 'Remove project?',
      message: 'This removes the project configuration from Friday.',
      details: project.name,
      confirmText: 'Remove',
      cancelText: 'Cancel',
      variant: ButtonVariant.danger,
    );
    if (!ok) return;

    final res = await widget.provider.removeProject(index);
    if (res) {
      _showToast('Project removed successfully.', 'success');
      if (_selectedIndex >= widget.provider.projects.length &&
          _selectedIndex > 0) {
        _selectedIndex = widget.provider.projects.length - 1;
      }
      await _loadHistoryForSelected(force: true);
    } else {
      _showToast('Failed to remove project.', 'error');
    }
  }

  Future<bool> _onBackup(int index, String note) async {
    final res = await widget.provider.triggerBackup(index, note);
    if (res.success) {
      _showToast(res.message, 'success');
      await _loadHistoryForSelected(force: true);
      return true;
    } else if (res.skipped) {
      _showToast(res.message, 'info');
      return false;
    } else {
      _showToast(res.message, 'error');
      return false;
    }
  }

  Future<bool> _onDeleteBackups(int index, List<String> filenames) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Delete ${filenames.length} backup version(s)?',
      message:
          'This will permanently delete the selected backup zip files from Friday\'s storage.',
      details: filenames.join('\n'),
      confirmText: 'Delete Selected',
      cancelText: 'Cancel',
      variant: ButtonVariant.danger,
    );
    if (!ok) return false;

    final count = await widget.provider.deleteBackups(index, filenames);
    _showToast('$count backup version(s) deleted successfully.', 'success');
    await _loadHistoryForSelected(force: true);
    return count > 0;
  }

  Future<void> _onPreview(int index) async {
    final project = widget.provider.projects[index];
    final scan = await widget.provider.fetchPreview(index);

    if (!mounted) return;
    await PreviewDialog.show(context, project: project, files: scan.files);
  }

  Future<void> _onOpenGlobalSettings() async {
    await GlobalSettingsDialog.show(
      context,
      settings: widget.provider.settings,
      onSave: (settings) async {
        await widget.provider.saveSettings(settings);
        _showToast('Settings saved.', 'success');
      },
    );
  }

  Future<void> _onCheckForUpdate() async {
    await launchUrl(
      Uri.parse(AppConstants.updateUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final projects = widget.provider.projects;

    return Scaffold(
      backgroundColor: AppColors.neutral1,
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHeader(
                onAddProject: _onAddProject,
                onOpenGlobalSettings: _onOpenGlobalSettings,
                onCheckForUpdate: _onCheckForUpdate,
              ),
              Expanded(
                child: widget.provider.isLoading
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Spinner(size: 32),
                            SizedBox(height: AppSpacing.md),
                            Text(
                              'Loading projects...',
                              style: TextStyle(color: AppColors.neutral8),
                            ),
                          ],
                        ),
                      )
                    : projects.isEmpty
                        ? Center(
                            child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PhosphorIcon(
                                PhosphorIconsDuotone.folderDashed,
                                color: AppColors.neutral7,
                                size: 64,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                "Click '+ Add Project' to set up your first folder backup!",
                                style: AppTypography.heading6.copyWith(
                                  color: AppColors.neutral8,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProjectSidebar(
                            projects: projects,
                            selectedIndex: _selectedIndex < projects.length
                                ? _selectedIndex
                                : 0,
                            onSelect: (idx) {
                              setState(() => _selectedIndex = idx);
                              _loadHistoryForSelected();
                            },
                          ),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final activeIdx =
                                    _selectedIndex < projects.length
                                    ? _selectedIndex
                                    : 0;
                                final activeProject = projects[activeIdx];
                                return ProjectDetailPane(
                                  key: ValueKey(
                                    '${activeProject.source}_$activeIdx',
                                  ),
                                  project: activeProject,
                                  index: activeIdx,
                                  busyAction: widget.provider.busy[activeIdx],
                                  historyRows: _historyRows,
                                  isHistoryLoading: _isHistoryLoading,
                                  onBackup: _onBackup,
                                  onEdit: () => _onEditProject(activeIdx),
                                  onRemove: () => _onRemoveProject(activeIdx),
                                  onPreview: () => _onPreview(activeIdx),
                                  onOpenSource: () async {
                                    final ok =
                                        await ExplorerService.openInExplorer(
                                          activeProject.source,
                                        );
                                    if (!ok) {
                                      _showToast(
                                        'Source folder not found.',
                                        'error',
                                      );
                                    }
                                  },
                                  onOpenDestination: () async {
                                    final dst = widget.provider
                                        .resolveDestination(activeProject);
                                    final ok =
                                        await ExplorerService.openInExplorer(
                                          dst,
                                        );
                                    if (!ok) {
                                      _showToast(
                                        'Destination folder not found.',
                                        'error',
                                      );
                                    }
                                  },
                                  onDeleteBackups: (filenames) =>
                                      _onDeleteBackups(activeIdx, filenames),
                                  showToast: _showToast,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          ToastOverlay(toasts: _toasts, onDismiss: _dismissToast),
        ],
      ),
    );
  }
}

extension BackupProviderHelper on BackupProvider {
  String resolveDestination(Project proj) {
    const bs = BackupService();
    return bs.resolveDestination(proj, settings);
  }
}

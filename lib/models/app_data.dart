import 'project.dart';
import 'settings.dart';

class AppData {
  final int version;
  final Settings settings;
  final List<Project> projects;

  const AppData({
    this.version = 2,
    this.settings = const Settings(),
    this.projects = const [],
  });

  AppData copyWith({
    int? version,
    Settings? settings,
    List<Project>? projects,
  }) {
    return AppData(
      version: version ?? this.version,
      settings: settings ?? this.settings,
      projects: projects ?? this.projects,
    );
  }
}

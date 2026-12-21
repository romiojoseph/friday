class Settings {
  final String globalBackupDir;
  final bool useProjectSubfolderDefault;

  const Settings({
    this.globalBackupDir = '',
    this.useProjectSubfolderDefault = false,
  });

  Settings copyWith({
    String? globalBackupDir,
    bool? useProjectSubfolderDefault,
  }) {
    return Settings(
      globalBackupDir: globalBackupDir ?? this.globalBackupDir,
      useProjectSubfolderDefault:
          useProjectSubfolderDefault ?? this.useProjectSubfolderDefault,
    );
  }
}

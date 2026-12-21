import '../utils/app_constants.dart';

const String defaultExclusionRules = AppConstants.defaultExclusionRules;

class Project {
  final String name;
  final String source;
  final String destination;
  final int version;
  final int limit;
  final bool useGlobalDestination;
  final bool useProjectSubfolder;
  final String exclusionRules;
  final String contentHash;
  final String lastBackup;
  final String lastZipName;
  final Map<String, String> backupHashes;

  // Runtime computed scan properties
  final int srcSize;
  final int srcCount;
  final int dstSize;
  final int dstCount;
  final String destinationEffective;
  final String status; // "clean", "modified", "new"
  final String currentHash;
  final bool activeWrites;
  final String activeWritesReason;

  const Project({
    required this.name,
    required this.source,
    this.destination = '',
    this.version = 0,
    this.limit = 5,
    this.useGlobalDestination = false,
    this.useProjectSubfolder = false,
    this.exclusionRules = defaultExclusionRules,
    this.contentHash = '',
    this.lastBackup = '',
    this.lastZipName = '',
    this.backupHashes = const {},
    this.srcSize = 0,
    this.srcCount = 0,
    this.dstSize = 0,
    this.dstCount = 0,
    this.destinationEffective = '',
    this.status = 'new',
    this.currentHash = '',
    this.activeWrites = false,
    this.activeWritesReason = '',
  });

  Project copyWith({
    String? name,
    String? source,
    String? destination,
    int? version,
    int? limit,
    bool? useGlobalDestination,
    bool? useProjectSubfolder,
    String? exclusionRules,
    String? contentHash,
    String? lastBackup,
    String? lastZipName,
    Map<String, String>? backupHashes,
    int? srcSize,
    int? srcCount,
    int? dstSize,
    int? dstCount,
    String? destinationEffective,
    String? status,
    String? currentHash,
    bool? activeWrites,
    String? activeWritesReason,
  }) {
    return Project(
      name: name ?? this.name,
      source: source ?? this.source,
      destination: destination ?? this.destination,
      version: version ?? this.version,
      limit: limit ?? this.limit,
      useGlobalDestination: useGlobalDestination ?? this.useGlobalDestination,
      useProjectSubfolder: useProjectSubfolder ?? this.useProjectSubfolder,
      exclusionRules: exclusionRules ?? this.exclusionRules,
      contentHash: contentHash ?? this.contentHash,
      lastBackup: lastBackup ?? this.lastBackup,
      lastZipName: lastZipName ?? this.lastZipName,
      backupHashes: backupHashes ?? this.backupHashes,
      srcSize: srcSize ?? this.srcSize,
      srcCount: srcCount ?? this.srcCount,
      dstSize: dstSize ?? this.dstSize,
      dstCount: dstCount ?? this.dstCount,
      destinationEffective: destinationEffective ?? this.destinationEffective,
      status: status ?? this.status,
      currentHash: currentHash ?? this.currentHash,
      activeWrites: activeWrites ?? this.activeWrites,
      activeWritesReason: activeWritesReason ?? this.activeWritesReason,
    );
  }
}

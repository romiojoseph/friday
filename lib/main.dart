import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:window_manager/window_manager.dart';
import 'home_screen.dart';
import 'providers/backup_provider.dart';
import 'services/window_service.dart';
import 'theme/app_colors.dart';
import 'utils/window_utils.dart';

TextTheme _buildGoogleSansTextTheme() {
  final g = GoogleFonts.googleSansTextTheme();
  return TextTheme(
    displayLarge: g.displayLarge,
    displayMedium: g.displayMedium,
    displaySmall: g.displaySmall,
    headlineLarge: g.headlineLarge,
    headlineMedium: g.headlineMedium,
    headlineSmall: g.headlineSmall,
    titleLarge: g.titleLarge,
    titleMedium: g.titleMedium,
    titleSmall: g.titleSmall,
    bodyLarge: g.bodyLarge,
    bodyMedium: g.bodyMedium,
    bodySmall: g.bodySmall,
    labelLarge: g.labelLarge,
    labelMedium: g.labelMedium,
    labelSmall: g.labelSmall,
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FridayApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    WindowService.initialize();
  });
}

class FridayApp extends StatefulWidget {
  const FridayApp({super.key});

  @override
  State<FridayApp> createState() => _FridayAppState();
}

class _FridayAppState extends State<FridayApp> {
  late final BackupProvider _backupProvider;
  Window? _window;
  ListenerId? _windowListenerId;
  bool _isProviderDisposed = false;

  @override
  void initState() {
    super.initState();
    _backupProvider = BackupProvider();
    _window = getAppWindow();
    _windowListenerId = _window?.addListener((event) {
      if (event is WindowCloseRequestedEvent) {
        _disposeProvider();
      }
    });
  }

  void _disposeProvider() {
    if (_isProviderDisposed) return;
    _isProviderDisposed = true;
    _backupProvider.dispose();
  }

  @override
  void dispose() {
    if (_windowListenerId != null) {
      _window?.removeListener(_windowListenerId!);
    }
    _disposeProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Friday - Desktop Backup Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.neutral1,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryBase,
          surface: AppColors.neutral2,
        ),
        textTheme: _buildGoogleSansTextTheme(),
      ),
      home: ListenableBuilder(
        listenable: _backupProvider,
        builder: (context, _) {
          return HomeScreen(provider: _backupProvider);
        },
      ),
    );
  }
}

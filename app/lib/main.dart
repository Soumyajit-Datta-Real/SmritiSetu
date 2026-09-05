import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'l10n/app_localizations.dart';
import 'core/platform/platform_init.dart';
import 'core/providers/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/notifications/notification_service.dart';
import 'features/games/game_registry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initPlatformDatabase();
  registerAllGames();
  try {
    await NotificationService.init();
  } catch (_) {}
  runApp(const ProviderScope(child: SmritiSetuApp()));
}

class SmritiSetuApp extends ConsumerStatefulWidget {
  const SmritiSetuApp({super.key});

  @override
  ConsumerState<SmritiSetuApp> createState() => _SmritiSetuAppState();
}

class _SmritiSetuAppState extends ConsumerState<SmritiSetuApp> {
  @override
  void initState() {
    super.initState();
    Connectivity().onConnectivityChanged.listen((results) {
      final online = !results.contains(ConnectivityResult.none);
      if (online && ref.read(sessionProvider) != null) {
        ref.read(syncEngineProvider).synchronize().then((_) {
          ref.invalidate(syncMetadataProvider);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Smriti Setu',
      theme: AppTheme.light(
        textScale: settings.textScale,
        highContrast: settings.highReadability,
      ),
      locale: Locale(settings.locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/l10n/l10n.dart';
import 'package:bit_hive/presentation/encryption/encryption_bloc.dart';
import 'package:bit_hive/presentation/encryption/encryption_screen.dart';
import 'package:bit_hive/presentation/explore_files/explore_files_bloc.dart';
import 'package:bit_hive/presentation/explore_files/explore_files_screen.dart';
import 'package:bit_hive/presentation/help/help_bloc.dart';
import 'package:bit_hive/presentation/help/help_screen.dart';
import 'package:bit_hive/presentation/home/home_bloc.dart';
import 'package:bit_hive/presentation/home/home_screen.dart';
import 'package:bit_hive/presentation/instant_share/instant_share_bloc.dart';
import 'package:bit_hive/presentation/instant_share/instant_share_screen.dart';
import 'package:bit_hive/presentation/logs/logs_bloc.dart';
import 'package:bit_hive/presentation/logs/logs_screen.dart';
import 'package:bit_hive/presentation/pairing/pairing_bloc.dart';
import 'package:bit_hive/presentation/pairing/pairing_screen.dart';
import 'package:bit_hive/presentation/permissions/permissions_bloc.dart';
import 'package:bit_hive/presentation/permissions/permissions_screen.dart';
import 'package:bit_hive/presentation/settings/settings_bloc.dart';
import 'package:bit_hive/presentation/settings/settings_screen.dart';
import 'package:bit_hive/presentation/splash/splash_bloc.dart';
import 'package:bit_hive/presentation/splash/splash_screen.dart';
import 'package:bit_hive/presentation/syncback/syncback_bloc.dart';
import 'package:bit_hive/presentation/syncback/syncback_screen.dart';
import 'package:bit_hive/presentation/welcome/welcome_bloc.dart';
import 'package:bit_hive/presentation/welcome/welcome_screen.dart';
import 'package:bit_hive/services/bridge_service.dart';
import 'package:bit_hive/services/log_service.dart';
import 'package:bit_hive/services/notifications_service.dart';
import 'package:bit_hive/services/permissions_service.dart';
import 'package:bit_hive/services/settings_service.dart';
import 'package:bit_hive/services/worker_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'models/instant_share_call.dart';

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  getIt.registerSingleton<SettingsService>(await SettingsService.init());
  getIt.registerSingleton<BridgeService>(await BridgeService.init());
  getIt.registerSingleton<PermissionsService>(await PermissionsService.init());
  getIt.registerSingleton<LogService>(await LogService.init());
  getIt.registerSingleton<NotificationsService>(await NotificationsService.init());
  getIt.registerSingleton<WorkerService>(await WorkerService.init());
}

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await saveUiLanguage();
  await setupLocator();
  await Workmanager().initialize(
    callbackDispatcher,
  );

  final err = await getIt<BridgeService>().beeEnsureStarted();
  if (err != null) {
    Fluttertoast.showToast(msg: l10n.failedToStartService(err));
  }

  await getIt<LogService>().log("App launched");

  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(prefs: prefs));
}


class MyApp extends StatefulWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      observers: [routeObserver],
      redirect: (context, state) {
        if (state.uri.toString().startsWith('content:')) {
          return '/';
        }
        return null;
      },
      errorBuilder: (context, state) {
        return Scaffold(body: Center(child: Text(AppLocalizations.of(context)!.pageNotFound('${state.error}'))));
      },
      routes: [
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => SplashBloc(),
              child: SplashScreen(),
            );
          },
        ),
        GoRoute(
          path: '/welcome',
          name: 'welcome',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => WelcomeBloc(),
              child: WelcomeScreen(),
            );
          },
        ),
        GoRoute(
          path: '/pairing',
          name: 'pairing',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => PairingBloc(),
              child: PairingScreen(),
            );
          },
        ),
        GoRoute(
          path: '/permissions',
          name: 'permissions',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => PermissionsBloc(),
              child: PermissionsScreen(),
            );
          },
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => HomeBloc(),
              child: HomeScreen(),
            );
          },
        ),
        GoRoute(
          path: '/help',
          name: 'help',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => HelpBloc(),
              child: HelpScreen(),
            );
          },
        ),
        GoRoute(
          path: '/logs',
          name: 'logs',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => LogsBloc(),
              child: LogsScreen(),
            );
          },
        ),
        GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => SettingsBloc(),
              child: SettingsScreen(),
            );
          },
        ),
        GoRoute(
          path: '/encryption',
          name: 'encryption',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => EncryptionBloc(),
              child: EncryptionScreen(),
            );
          },
        ),
        GoRoute(
          path: '/instant',
          name: 'instant',
          builder: (context, state) {
            final params = state.extra as InstantShareCall;
            return BlocProvider(
              create: (context) => InstantShareBloc(params: params),
              child: InstantShareScreen(),
            );
          },
        ),
        GoRoute(
          path: '/explore',
          name: 'explore',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => ExploreFilesBloc(),
              child: ExploreFilesScreen(),
            );
          },
        ),
        GoRoute(
          path: '/syncback',
          name: 'syncback',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => SyncbackBloc(),
              child: SyncbackScreen(),
            );
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'BitHive',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyan),
        useMaterial3: true,
        textTheme: TextTheme(
          bodySmall: TextStyle(fontSize: 12.0),
          bodyMedium: TextStyle(fontSize: 18.0),
          bodyLarge: TextStyle(fontSize: 20.0),
        ),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Russian UI if the system locale is Russian, English otherwise.
      localeResolutionCallback: (locale, supportedLocales) {
        return Locale(resolveUiLanguage(locale ?? supportedLocales.first));
      },
      routerConfig: router,
    );
  }

  @override
  void dispose() {
    getIt<BridgeService>().beeStop();
    super.dispose();
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((String task, Map<String, dynamic>? inputData) async {
    try {
      await setupLocator();
      final bridgeService = getIt<BridgeService>();
      final workerService = getIt<WorkerService>();
      final notificationsService = getIt<NotificationsService>();
      switch (task) {
        case WorkerService.taskInitialSyncId:
          await bridgeService.beeEnsureStarted();
          await workerService.processInitialSync();
          break;
        case WorkerService.taskContinuationSyncId:
          await bridgeService.beeEnsureStarted();
          await workerService.processContinuationSync();
          break;
        case NotificationsService.taskNotificationsId:
          await notificationsService.processNotifications();
          break;
      }
    } catch (e, st) {
      await getIt<LogService>().log("[Worker] Task '$task' failed: $e\n$st");
      rethrow;
    }
    return true;
  });
}

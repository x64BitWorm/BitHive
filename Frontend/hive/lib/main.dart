import 'dart:io';

import 'package:bit_hive/l10n/app_localizations.dart';
import 'package:bit_hive/l10n/l10n.dart';
import 'package:bit_hive/presentation/add_device/add_device_bloc.dart';
import 'package:bit_hive/presentation/create_hive/create_hive_bloc.dart';
import 'package:bit_hive/presentation/create_hive/create_hive_screen.dart';
import 'package:bit_hive/presentation/help/help_bloc.dart';
import 'package:bit_hive/presentation/help/help_screen.dart';
import 'package:bit_hive/presentation/home/home_bloc.dart';
import 'package:bit_hive/presentation/home/home_screen.dart';
import 'package:bit_hive/presentation/add_device/add_device_screen.dart';
import 'package:bit_hive/presentation/settings/settings_bloc.dart';
import 'package:bit_hive/presentation/settings/settings_screen.dart';
import 'package:bit_hive/presentation/splash/splash_bloc.dart';
import 'package:bit_hive/presentation/splash/splash_screen.dart';
import 'package:bit_hive/presentation/welcome/welcome_bloc.dart';
import 'package:bit_hive/presentation/welcome/welcome_screen.dart';
import 'package:bit_hive/services/bridge_service.dart';
import 'package:bit_hive/services/networking_service.dart';
import 'package:bit_hive/services/settings_service.dart';
import 'package:bit_hive/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:toastification/toastification.dart';
import 'package:window_manager/window_manager.dart';

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  getIt.registerSingleton<SettingsService>(await SettingsService.init());
  getIt.registerSingleton<NetworkingService>(await NetworkingService.init());
  getIt.registerSingleton<StorageService>(await StorageService.init());
  getIt.registerSingleton<BridgeService>(await BridgeService.init());
}

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();

  bool isAutostart = args.contains('--autostart');

  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(800, 600),
    center: true,
    title: "BitHive",
    skipTaskbar: false,
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (isAutostart) {
      await windowManager.hide();
    } else {
      await windowManager.show();
      await windowManager.focus();
    }
  });
  await windowManager.setPreventClose(true);

  await launchStartup();

  final prefs = await SharedPreferences.getInstance();
  runApp(ToastificationWrapper(child: MyApp(prefs: prefs)));
}


class MyApp extends StatefulWidget {
  final SharedPreferences prefs;

  const MyApp({super.key, required this.prefs});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WindowListener, TrayListener {
  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    trayManager.addListener(this);
    _initTray();
  }

  @override
  Widget build(BuildContext context) {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      observers: [routeObserver],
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
              create: (context) => WelcomeBloc(widget.prefs),
              child: WelcomeScreen(),
            );
          },
        ),
        GoRoute(
          path: '/create-hive',
          name: 'create-hive',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => CreateHiveBloc(),
              child: CreateHiveScreen(),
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
          path: '/add-device',
          name: 'add-device',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => AddDeviceBloc(),
              child: AddDeviceScreen(),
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
          path: '/settings',
          name: 'settings',
          builder: (context, state) {
            return BlocProvider(
              create: (context) => SettingsBloc(),
              child: SettingsScreen(),
            );
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'BitHive',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.cyan),
        textTheme: TextTheme(
          bodySmall: TextStyle(fontSize: 12.0),
          bodyMedium: TextStyle(fontSize: 18.0),
          bodyLarge: TextStyle(fontSize: 28.0),
        ),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) => resolveAppLocale(locale),
      routerConfig: router,
    );
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    getIt<BridgeService>().hiveStop();
    super.dispose();
  }

  Future<void> _initTray() async {
    await trayManager.setIcon('assets/logo.ico', isTemplate: false);
    await trayManager.setToolTip('BitHive');
    Menu menu = Menu(
      items: [
        MenuItem(key: 'show_window', label: l10n.trayOpen),
        MenuItem.separator(),
        MenuItem(key: 'exit_app', label: l10n.trayExit),
      ],
    );
    await trayManager.setContextMenu(menu);
  }

  @override
  void onWindowClose() async {
    await windowManager.setSkipTaskbar(true);
    await windowManager.hide();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) async {
    if (menuItem.key == 'show_window') {
      await windowManager.show();
      await windowManager.setSkipTaskbar(false);
    } else if (menuItem.key == 'exit_app') {
      await windowManager.destroy();
    }
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayIconMouseDown() {
    windowManager.isVisible().then((isVisible) {
      if (isVisible) {
        windowManager.hide();
        windowManager.setSkipTaskbar(true);
      } else {
        windowManager.show();
        windowManager.setSkipTaskbar(false);
      }
    });
  }
}

Future launchStartup() async {
  launchAtStartup.setup(
    appName: 'bithive',
    appPath: '${Platform.resolvedExecutable} --autostart',
  );
  await launchAtStartup.enable();
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/languages.dart';
import 'core/theme.dart';
import 'data/db.dart';
import 'services/native_bridge.dart';
import 'state/app_meta.dart';
import 'state/app_state.dart';
import 'ui/home_shell.dart';
import 'ui/screens/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final prefs = await SharedPreferences.getInstance();
  final native = NativeBridge();
  final meta = AppMetaStore(native);
  final state = AppState(AppDb(), prefs, native, meta);
  await state.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: state),
        ChangeNotifierProvider.value(value: meta),
      ],
      child: const MindShiftApp(),
    ),
  );
}

class MindShiftApp extends StatefulWidget {
  const MindShiftApp({super.key});

  @override
  State<MindShiftApp> createState() => _MindShiftAppState();
}

class _MindShiftAppState extends State<MindShiftApp>
    with WidgetsBindingObserver {
  bool? _lastDark;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final onboarded = context.select<AppState, bool>((s) => s.onboarded);
    final mode = context.select<AppState, AppThemeMode>((s) => s.themeMode);
    final locale = context.select<AppState, Locale?>((s) => s.locale);
    ThemeController.apply(mode);
    final dark = C.dark;
    if (_lastDark != null && _lastDark != dark) {
      // const widgets don't depend on the theme, so nudge the whole tree.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ThemeController.repaintAll();
      });
    }
    _lastDark = dark;
    final icon = dark ? Brightness.light : Brightness.dark;
    return MaterialApp(
      title: 'MindShift',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: [
        for (final l in kLanguages)
          if (l.locale != null) l.locale!,
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildTheme(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: icon,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: icon,
          systemNavigationBarContrastEnforced: false,
        ),
        child: child ?? const SizedBox.shrink(),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: onboarded
            ? const HomeShell(key: ValueKey('home'))
            : const OnboardingScreen(key: ValueKey('onboarding')),
      ),
    );
  }
}

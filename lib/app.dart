import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_screen.dart';
import 'services/preferences_service.dart';
import 'services/task_store.dart';

class YomiApp extends StatefulWidget {
  const YomiApp({super.key});
  @override
  State<YomiApp> createState() => _YomiAppState();
}

class _YomiAppState extends State<YomiApp> {
  final _preferences = PreferencesService();
  bool _arabic = true;
  ThemeMode _themeMode = ThemeMode.system;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await TaskStore.instance.load();
    _arabic = await _preferences.getArabic();
    _themeMode = await _preferences.getThemeMode();
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _setLanguage(bool value) async {
    await _preferences.setArabic(value);
    if (mounted) setState(() => _arabic = value);
  }

  Future<void> _setTheme(ThemeMode value) async {
    await _preferences.setThemeMode(value);
    if (mounted) setState(() => _themeMode = value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF397A70));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YOMI',
      locale: Locale(_arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(colorScheme: scheme, useMaterial3: true),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF75B7A8), brightness: Brightness.dark), useMaterial3: true),
      themeMode: _themeMode,
      home: !_ready
          ? const _LoadingScreen()
          : HomeScreen(arabic: _arabic, themeMode: _themeMode, onLanguageChanged: _setLanguage, onThemeChanged: _setTheme),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

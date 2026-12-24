import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/manage_options_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'models/wheel_option.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DawarApp());
}

class DawarApp extends StatefulWidget {
  const DawarApp({super.key});

  static DawarAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<DawarAppState>();
  }

  @override
  State<DawarApp> createState() => DawarAppState();
}

class DawarAppState extends State<DawarApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  List<WheelOption> _options = [];
  List<String> _history = [];
  bool _soundEnabled = false;
  bool _vibrationEnabled = true;
  double _spinSpeed = 1.0;
  final StorageService _storage = StorageService();

  ThemeMode get themeMode => _themeMode;
  List<WheelOption> get options => _options;
  List<String> get history => _history;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  double get spinSpeed => _spinSpeed;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _soundEnabled = prefs.getBool('soundEnabled') ?? false;
      _vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
      _spinSpeed = prefs.getDouble('spinSpeed') ?? 1.0;
    });
    _options = await _storage.loadOptions();
    _history = await _storage.loadHistory();
    if (_options.isEmpty) {
      _options = WheelOption.defaultOptions();
    }
    setState(() {});
  }

  Future<void> updateOptions(List<WheelOption> newOptions) async {
    setState(() => _options = newOptions);
    await _storage.saveOptions(newOptions);
  }

  Future<void> addHistory(String result) async {
    final now = DateTime.now();
    final entry =
        '$result — ${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _history.insert(0, entry);
    if (_history.length > 100) _history = _history.sublist(0, 100);
    setState(() {});
    await _storage.saveHistory(_history);
  }

  Future<void> clearHistory() async {
    _history.clear();
    setState(() {});
    await _storage.saveHistory(_history);
  }

  Future<void> updateSound(bool v) async {
    setState(() => _soundEnabled = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', v);
  }

  Future<void> updateVibration(bool v) async {
    setState(() => _vibrationEnabled = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibrationEnabled', v);
  }

  Future<void> updateSpinSpeed(double v) async {
    setState(() => _spinSpeed = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('spinSpeed', v);
  }

  Future<void> resetToDefaults() async {
    setState(() {
      _options = WheelOption.defaultOptions();
      _history.clear();
      _soundEnabled = false;
      _vibrationEnabled = true;
      _spinSpeed = 1.0;
    });
    await _storage.saveOptions(_options);
    await _storage.saveHistory(_history);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', false);
    await prefs.setBool('vibrationEnabled', true);
    await prefs.setDouble('spinSpeed', 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دوّر',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        primaryColor: const Color(0xFF8B5CF6),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8B5CF6),
          secondary: Color(0xFF22D3EE),
          surface: Color(0xFF151C30),
          onPrimary: Color(0xFFF8FAFC),
          onSecondary: Color(0xFF0B1020),
          onSurface: Color(0xFFF8FAFC),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1020),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 22,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        cardTheme: CardTheme(
          color: const Color(0xFF151C30),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B5CF6),
            foregroundColor: const Color(0xFFF8FAFC),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF151C30),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF22D3EE), width: 2),
          ),
          labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        ),
        fontFamily: 'Cairo',
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'SA')],
      locale: const Locale('ar', 'SA'),
      home: const HomeScreen(),
      routes: {
        '/manage': (context) => const ManageOptionsScreen(),
        '/history': (context) => const HistoryScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
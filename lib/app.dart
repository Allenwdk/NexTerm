import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/sessions/models/terminal_session.dart';
import 'features/terminal/pages/terminal_page.dart';
import 'screens/home_screen.dart';

/// NexTerm App 根组件 - 管理全局状态并提供导航
class NextermApp extends StatefulWidget {
  const NextermApp({super.key});

  @override
  State<NextermApp> createState() => _NextermAppState();
}

class _NextermAppState extends State<NextermApp> {
  String _currentTheme = 'dracula_dark';
  double _fontSize = 16;
  TerminalSession? _sessionHistory;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// 加载用户偏好设置（SharedPreferences）
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _currentTheme = prefs.getString('nex_term_theme') ?? 'dracula_dark';
        _fontSize = prefs.getDouble('nex_term_font_size') ?? 16;
        final sessionId = prefs.getString('nex_term_session_id');
        if (sessionId != null) {
          // NOTE: We don't have full session loading here yet, 
          // just use the ID as a flag to open terminal directly.
          _sessionHistory = TerminalSession(
            sessionId: sessionId,
            label: 'Last Session',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }
      });
    } catch (_) {}
  }

  /// 保存用户偏好设置到 SharedPreferences
  Future<void> _saveSettings({
    String? theme,
    double? fontSize,
    String? sessionId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        if (theme != null) _currentTheme = theme;
        if (fontSize != null) _fontSize = fontSize;
      });
      if (theme != null) prefs.setString('nex_term_theme', theme);
      if (fontSize != null) prefs.setDouble('nex_term_font_size', fontSize);
      if (sessionId != null) {
        prefs.setString('nex_term_session_id', sessionId);
        // Rebuild to open the session immediately
        _loadSettings();
      }
    } catch (_) {}
  }

  double get currentFontSize => _fontSize;
  String get currentTheme => _currentTheme;

  void updateFontSize(double size) {
    if (mounted) {
      setState(() => _fontSize = size);
    }
    _saveSettings(fontSize: size);
  }

  /// 当前 colorScheme（从主题设置派生）
  ColorScheme get currentColorScheme => _selectColorScheme(_currentTheme);

  ColorScheme _selectColorScheme(String themeKey) {
    switch (themeKey) {
      case 'termux':
        return termuxGreenPalette();
      default: // dark / dracula_dark
        return draculaDarkPalette();
    }
  }

  /// Dark Dracula palette
  ColorScheme draculaDarkPalette() => const ColorScheme.dark(
        primary: Color(0xFFB388FF),
        onPrimary: Colors.black,
        surfaceContainer: Color(0xFF19192A),
        primaryContainer: Color(0xFF4A148C),
        secondary: Color(0xFF8AC7FF),
        secondaryContainer: Color(0xFF0D293E),
        tertiary: Color(0xFFFFB74D),
        surfaceDim: Color(0xFF121212),
        surface: Color(0xFF1E1E2E),
        surfaceBright: Color(0xFF313148),
        surfaceContainerLowest: Color(0xFF0F0F1A),
        surfaceContainerLow: Color(0xFF1A1A2C),
        surfaceContainerHigh: Color(0xFF252538),
        surfaceContainerHighest: Color(0xFF30304A),
        onSurface: Colors.white70,
        onSurfaceVariant: Color(0xFFB0BEC5),
        error: Color(0xFFFF5555),
        onError: Colors.white,
      );

  /// Termux green palette
  ColorScheme termuxGreenPalette() => const ColorScheme.dark(
        primary: Color(0xFF4CAF50),
        onPrimary: Colors.black,
        surfaceContainer: Color(0xFF1C1C1C),
        primaryContainer: Color(0xFF1B5E20),
        secondary: Color(0xFF80CB46),
        secondaryContainer: Color(0xFF33691E),
        tertiary: Color(0xFFFFC107),
        surfaceDim: Color(0xFF121212),
        surface: Color(0xFF1C1C1C),
        surfaceBright: Color(0xFF303030),
        surfaceContainerLowest: Color(0xFF0A0A0A),
        surfaceContainerLow: Color(0xFF141414),
        surfaceContainerHigh: Color(0xFF282828),
        surfaceContainerHighest: Color(0xFF353535),
        onSurface: Colors.white70,
        onSurfaceVariant: Color(0xFFB0BEC5),
        error: Color(0xFFF44336),
        onError: Colors.white,
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NexTerm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: currentColorScheme,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
      ),
      home: _sessionHistory != null ? TerminalPage(sessionId: _sessionHistory!.sessionId) : const HomeScreen(),
    );
  }

  /// Called by children to navigate to a new session
  Future<void> openSession(String sessionId) async {
    await _saveSettings(sessionId: sessionId);
    setState(() => _sessionHistory = TerminalSession(
      sessionId: sessionId,
      label: 'Terminal',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
  }
}

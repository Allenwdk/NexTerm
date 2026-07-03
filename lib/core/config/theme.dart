import 'package:flutter/material.dart';

/// Nexterm 统一 Material You (MD3) 主题配置
class NextermTheme {
  NextermTheme._();

  // --- 字体方案 ---
  static const fontFallback = [
    'Droid Sans Mono',
    'Roboto Mono',
    'Segoe UI Emoji',
  ];

  // --- 配色预设 ---
  /// 默认暗色配色 (类似 Dracula)
  static const draculaDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFB388FF),    // Purple
    surfaceContainer: Color(0xFF19192A), // Background
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF4A148C),
    onPrimaryContainer: Colors.white,
    secondary: Color(0xFF8AC7FF),  // Cyan for selection
    onSecondary: Colors.black,
    secondaryContainer: Color(0xFF0D293E),
    onSecondaryContainer: Colors.white,
    tertiary: Color(0xFFFFB74D),   // Orange for warnings
    outline: Color(0xFF607D8B),
    surfaceDim: Color(0xFF121212),
    surface: Color(0xFF1E1E2E),
    surfaceBright: Color(0xFF313148),
    surfaceContainerLowest: Color(0xFF0F0F1A),
    surfaceContainerLow: Color(0xFF1A1A2C),
    surfaceContainerHigh: Color(0xFF252538),
    surfaceContainerHighest: Color(0xFF30304A),
    onSurface: Colors.white70,
    onSurfaceVariant: Color(0xFFB0BEC5),
    onError: Colors.white,
    error: Color(0xFFFF5555),       // Red for errors
  );

  /// 亮色配色
  static const draculaLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF7B1FA2),
    surfaceContainer: Color(0xFFF8F9FA),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE1BEE7),
    onPrimaryContainer: Colors.black,
    secondary: Color(0xFF00838F),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFB2EBF2),
    onSecondaryContainer: Colors.black,
    tertiary: Color(0xFFE65100),
    outline: Color(0xFF78909C),
    surfaceDim: Color(0xFFECEFF1),
    surface: Colors.white,
    surfaceBright: Color(0xFFF5F5F5),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFEEEEEE),
    surfaceContainerHighest: Color(0xFFE0E0E0),
    onSurface: Color(0xFF212121),
    onSurfaceVariant: Color(0xFF455A64),
    onError: Colors.black,
    error: Color(0xFFD32F2F),
  );

  /// Termux 风格配色 (绿色系)
  static const termux = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF4CAF50),
    surfaceContainer: Color(0xFF1C1C1C),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF1B5E20),
    onPrimaryContainer: Colors.white,
    secondary: Color(0xFF80CB46),
    onSecondary: Colors.black,
    secondaryContainer: Color(0xFF33691E),
    onSecondaryContainer: Colors.white,
    tertiary: Color(0xFFFFC107),
    outline: Color(0xFF607D8B),
    surfaceDim: Color(0xFF121212),
    surface: Color(0xFF1C1C1C),
    surfaceBright: Color(0xFF303030),
    surfaceContainerLowest: Color(0xFF0A0A0A),
    surfaceContainerLow: Color(0xFF141414),
    surfaceContainerHigh: Color(0xFF282828),
    surfaceContainerHighest: Color(0xFF353535),
    onSurface: Colors.white70,
    onSurfaceVariant: Color(0xFFB0BEC5),
    onError: Colors.white,
    error: Color(0xFFF44336),
  );

  // --- 终端字体配置 ---
  static TerminalFontConfig get defaultTerminalFont => const TerminalFontConfig(
    fontFamily: 'JetBrainsMono',
    fontSize: 15.0,
    lineHeight: 1.3,
    letterSpacing: 0.0,
  );

  // --- 应用栏主题 ---
  static AppBarTheme get appBarTheme => AppBarTheme(
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 1,
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  );
}

/// 终端字体配置（可持久化）
class TerminalFontConfig {
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final double letterSpacing;

  const TerminalFontConfig({
    this.fontFamily = 'JetBrainsMono',
    this.fontSize = 15.0,
    this.lineHeight = 1.3,
    this.letterSpacing = 0.0,
  });

  TerminalFontConfig copyWith({
    String? fontFamily,
    double? fontSize,
    double? lineHeight,
    double? letterSpacing,
  }) {
    return TerminalFontConfig(
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
    );
  }
}

/// 配色主题标识
enum ColorSchemeType {
  draculaDark('暗色 (Dracula)'),
  termux('Termux 绿色'),
  ocean('深海');

  final String label;
  const ColorSchemeType(this.label);
}

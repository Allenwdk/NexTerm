import 'common.dart';

/// 终端配置模型（可持久化）
class TerminalConfig {
  final int id;
  final String shellPath;
  final List<String> shellArgs;
  final double fontSize;
  final double lineHeight;
  final bool boldIsBright;

  // 配色方案
  final String colorScheme; // key matching presetColorSchemes
  
  TerminalConfig({
    this.id = 0,
    this.shellPath = '/data/data/com.allenwdk.nex_term/files/usr/bin/zsh',
    this.shellArgs = const ['-l'],
    this.fontSize = 16.0,
    this.lineHeight = 1.3,
    this.boldIsBright = true,
    this.colorScheme = 'dracula_dark',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'shell_path': shellPath,
    'shell_args': shellArgs,
    'font_size': fontSize,
    'line_height': lineHeight,
    'bold_is_bright': boldIsBright,
    'color_scheme': colorScheme,
  };

  factory TerminalConfig.fromJson(Map<String, dynamic> json) => TerminalConfig(
    id: json['id'] as int? ?? 0,
    shellPath: json['shell_path'] as String? ?? AppConstants.defaultShellPath,
    shellArgs: (json['shell_args'] as List<dynamic>?)
        ?.cast<String>() ?? AppConstants.defaultZshArgs,
    fontSize: (json['font_size'] as num?)?.toDouble() ?? AppConstants.initialFontSize,
    lineHeight: (json['line_height'] as num?)?.toDouble() ?? AppConstants.defaultLineHeight,
    boldIsBright: json['bold_is_bright'] as bool? ?? true,
    colorScheme: json['color_scheme'] as String? ?? 'dracula_dark',
  );

  TerminalConfig copyWith({
    int? id,
    String? shellPath,
    List<String>? shellArgs,
    double? fontSize,
    double? lineHeight,
    bool? boldIsBright,
    String? colorScheme,
  }) {
    return TerminalConfig(
      id: id ?? this.id,
      shellPath: shellPath ?? this.shellPath,
      shellArgs: shellArgs ?? List.from(this.shellArgs),
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      boldIsBright: boldIsBright ?? this.boldIsBright,
      colorScheme: colorScheme ?? this.colorScheme,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TerminalConfig && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

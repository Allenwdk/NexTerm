import '../../../core/config/common.dart';

/// 会话数据模型
class TerminalSession {
  final String sessionId;
  final String label;
  final bool isPinned;
  final int colorIndex;
  final String shellPath;
  final List<String> shellArgs;
  final double fontSize;
  final String colorSchemeKey;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TerminalSession({
    required this.sessionId,
    this.label = 'Untitled',
    this.isPinned = false,
    this.colorIndex = 0,
    this.shellPath = 'default',
    this.shellArgs = const [],
    this.fontSize = AppConstants.initialFontSize,
    this.colorSchemeKey = 'dracula_dark',
    required this.createdAt,
    required this.updatedAt,
  });

  TerminalSession copyWith({
    String? label,
    bool? isPinned,
    int? colorIndex,
    String? shellPath,
    List<String>? shellArgs,
    double? fontSize,
    String? colorSchemeKey,
  }) {
    final now = DateTime.now();
    return TerminalSession(
      sessionId: sessionId,
      label: label ?? this.label,
      isPinned: isPinned ?? this.isPinned,
      colorIndex: colorIndex ?? this.colorIndex,
      shellPath: shellPath ?? this.shellPath,
      shellArgs: shellArgs ?? List.from(this.shellArgs),
      fontSize: fontSize ?? this.fontSize,
      colorSchemeKey: colorSchemeKey ?? this.colorSchemeKey,
      createdAt: createdAt,
      updatedAt: now.isAfter(updatedAt) ? now : updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'session_id': sessionId,
    'label': label,
    'is_pinned': isPinned,
    'color_index': colorIndex,
    'shell_path': shellPath,
    'shell_args': shellArgs,
    'font_size': fontSize,
    'color_scheme_key': colorSchemeKey,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory TerminalSession.fromJson(Map<String, dynamic> json) => TerminalSession(
    sessionId: json['session_id'] as String,
    label: json['label'] as String? ?? 'Untitled',
    isPinned: json['is_pinned'] as bool? ?? false,
    colorIndex: (json['color_index'] as num?)?.toInt() ?? 0,
    shellPath: json['shell_path'] as String? ?? 'default',
    shellArgs: (json['shell_args'] as List<dynamic>?)?.cast<String>() ?? [],
    fontSize: (json['font_size'] as num?)?.toDouble() ?? AppConstants.initialFontSize,
    colorSchemeKey: json['color_scheme_key'] as String? ?? 'dracula_dark',
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );
}

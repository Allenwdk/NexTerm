/// 全局终端配置（默认值）
class AppConstants {
  AppConstants._();

  static const appName = 'Nexterm';
  static const packageName = 'com.allenwdk.nexterm';
  
  // Shell 默认使用 zsh
  static const defaultShellPath = '/data/data/com.allenwdk.nexterm/files/usr/bin/zsh';
  static const defaultZshArgs = ['-l'];
  
  // 默认终端配置
  static const initialFontSize = 16.0;
  static const minFontSize = 8.0;
  static const maxFontSize = 32.0;
  static const fontSizeStep = 1.0;
  static const defaultLineHeight = 1.3;
  
  // 手势灵敏度
  static const scrollThreshold = 0.5; // fling velocity threshold
  
  // 虚拟键盘配置
  static const toolBarHeight = 48.0;
  
  // 会话列表最大显示数
  static const maxRecentSessions = 20;
  
  // 字体族优先级（按平台）
  static List<String> get preferredFontFamilies => [
    'JetBrainsMono NFM',
    'JetBrains Mono',
    'FiraCode',
    'Fira Code',
    'Roboto Mono',
    'Source Code Pro',
    'Ubuntu Mono',
    'Droid Sans Mono',
    'Noto Sans Mono',
  ];

  // 预置配色方案 (颜色值数组)
  static const draculaColorArray = [
    0xBD013AFF, 0x4E4E4EFF, 0x3FFF00FF, 0xFFFF00FF,
    0x00FFFF99, 0x0075DFFF, 0x9A63F1FF, 0xFFFFFF80,
  ];

  static const termuxColorArray = [
    0x7F7F7FFF, 0xAA0000FF, 0x00AA00FF, 0xFFFF00FF,
    0x0000AFFF, 0xAA00AAFF, 0x00AAAAFF, 0xEEEEEEFF,
  ];

  static const nordArray = [
    0x3B4252FF, 0xBF616AFF, 0xA3BE8AFF, 0xEBCB8BFF,
    0x81A1C1FF, 0xB48EADFF, 0x8FBCBFFF, 0xECCEFFFF,
  ];
}

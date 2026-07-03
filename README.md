# NexTerm

![Flutter](https://img.shields.io/badge/Flutter-3.27-blue)
![Platform](https://img.shields.io/badge/Platform-Android-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## 一款功能强大的 Android 终端模拟器，基于 Material Design 3 设计

## 📱 简介

NexTerm 是一款面向 Android 平台的开源终端模拟器应用，包名为 `com.allenwdk.nex_term`。它基于 `xterm` 实现完整的 VT100 终端仿真，底层调用 POSIX Shell 进程（`sh`/`bash`），为用户提供一个功能丰富、界面现代的命令行交互环境。

## ✨ 功能特性

### 核心能力

- **VT100 终端仿真** — 基于 `xterm` 包实现完整的 ANSI/VT100 转义序列渲染
- **Shell 后端** — 启动 `/system/bin/sh` 或 `/system/bin/bash`，双向管道通信
- **会话管理** — 创建、重命名、置顶、删除终端会话，支持持久化存储

### 界面与交互

- **Material Design 3** — 采用 Material 3 设计规范，现代化 UI 体验
- **双主题配色** — Dracula 暗黑紫调 / Termux 经典绿色，一键切换
- **虚拟键盘栏** — 提供 ESC、TAB、CLS（清屏）、INT（中断）、退格等常用快捷键
- **字体大小调节** — 支持动态调整终端字体大小
- **智能适配布局** — `adjustResize` 模式，软键盘弹出时自动调整视图

### 数据持久化

- 基于 `SharedPreferences` + JSON 编码的会话管理
- 全局偏好设置（主题、字体大小）跨重启保持
- 所有存储键以 `nex_term_` 为前缀，避免命名冲突

## 🚀 快速开始

### 环境要求

- Flutter SDK >= 3.12.2
- Android API 21+（Android 5.0）
- Dart SDK ^3.12.2

### 安装步骤

```bash
# 1. 克隆项目
git clone <repository-url>
cd Nexterm

# 2. 获取依赖
flutter pub get

# 3. 连接 Android 设备或启动模拟器，然后运行
flutter run

# 4. 或构建 Release APK
flutter build apk --release
```

构建完成后，APK 位于 `build/app/outputs/flutter-apk/app-release.apk`。

### 命令参考

```bash
flutter run                    # 在已连接设备上运行
flutter run -d android         # 指定 Android 平台
flutter analyze                # 代码静态分析
flutter test                   # 运行测试套件
flutter build apk --release    # 构建发布版 APK
dart analyze                   # Dart lint 检查
```

## 🏗️ 技术架构

### 目录结构

```text
lib/
├── main.dart                  # 应用入口 — runApp(NextermApp)
├── app.dart                   # NextermApp 根组件 — 全局状态管理
│
├── core/                      # 核心配置模块
│   ├── config/common.dart     # AppConstants — Shell 路径、字体边界、配色数组
│   ├── config/theme.dart      # NexTheme — Material 3 ColorScheme 预设
│   └── config/terminal_config.dart  # TerminalConfig 模型 — JSON 序列化
│
├── features/                  # 功能模块
│   ├── sessions/              # 会话管理
│   │   ├── models/
│   │   │   └── terminal_session.dart    # TerminalSession 数据模型
│   │   └── session_store.dart           # SessionStore 单例 — CRUD 操作
│   └── terminal/              # 终端界面
│       └── pages/
│           └── terminal_page.dart         # TerminalPage — 终端渲染与交互
│
└── screens/                   # UI 屏幕
    └── home_screen.dart       # HomeScreen — 会话列表 + 设置底部抽屉
```

### 关键模式

| 模式 | 说明 |
| --- | --- |
| **状态管理** | 无 BLoC/Riverpod，全部状态集中于 `NextermApp`（StatefulWidget）通过 `setState` 驱动 |
| **持久化存储** | `SharedPreferences` + JSON 编码，会话列表与全局设置跨重启保持 |
| **终端后端** | `Process.start()` 启动 Shell 进程，stdout/stderr → `_terminal.write()`，用户输入 → process stdin |
| **主题系统** | `NextermApp` 持有 `_currentTheme`，映射到对应 `ColorScheme.dark`，支持 Dracula / Termux 双配色 |
| **会话生命周期** | 创建 → 加入列表 → 持久化 → 推送 `TerminalPage` → 重启后从 SharedPreferences 恢复 |

### 数据流示意

```text
用户输入 → TerminalPage → _terminal.write() → Process.stdin
                                         ↑
Process.stdout/stderr → _terminal.parse() ←+
                                         ↓
                              TerminalView 渲染帧
```

## 📦 依赖说明

### 运行时依赖

| 包名 | 版本 | 用途 |
|------|------|------|
| `xterm` | ^4.0.0 | VT100 终端渲染（Terminal、TerminalView、TerminalController、TerminalKey） |
| `shared_preferences` | ^2.5.3 | 持久化键值存储 |
| `go_router` | ^16.2.0 | *已声明，尚未使用* |
| `file_picker` | ^10.1.4 | *已声明，尚未接入* |
| `path_provider` | ^2.1.5 | 文件系统路径辅助 |
| `collection` | ^1.19.1 | 集合工具函数 |

### 开发依赖

- `flutter_test` — Flutter 官方测试框架
- `flutter_lints` — Dart lint 规则包

## 🛣️ 待实现功能

以下功能模块已有 UI 框架，待完善逻辑：

- [ ] **设置抽屉** — 主题下拉框与字体大小 +/- 按钮的回调尚未连接
- [ ] **终端主题切换** — 主题选择器 UI 存在，但未实际应用颜色变更
- [ ] **字体大小滑块** — 对话框已搭建，值变更未反馈到终端渲染层
- [ ] **路由系统** — `go_router` 已声明依赖，尚未配置路由表
- [ ] **会话完整恢复** — JSON 存储仅保存 ID，完整会话状态还原待实现
- [ ] **测试覆盖** — 当前仅有单一 Widget 渲染测试

## 📄 许可证

MIT License

## 👤 作者

WDK — [calabrax614@gmail.com](mailto:calabrax614@gmail.com)

---

> ⭐ **如果 NexTerm 对你有帮助，请给一个 Star！**

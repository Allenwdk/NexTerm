import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/common.dart';
import 'models/terminal_session.dart';

/// 会话持久化存储（SharedPreferences + JSON）
class SessionStore {
  SessionStore._();

  static const _sessionsKey = 'nex_term_sessions_v2';
  static const _currentSessionIdKey = 'nex_term_current_session_id';
  static const _globalFontKey = 'nex_term_global_font_size';
  static const _globalThemeKey = 'nex_term_global_theme';
  static const _globalLineHeightKey = 'nex_term_global_line_height';

  /// 获取所有会话（按 pin -> updatedAt 排序）
  static Future<List<TerminalSession>> getSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_sessionsKey);
    if (data == null) return [];

    try {
      final sessionsList = (json.decode(data) as List).cast<Map<String, dynamic>>();
      final sessions = sessionsList
          .map((e) => TerminalSession.fromJson(e))
          .toList();

      // pin 的排在最前，然后是 updatedAt 倒序
      sessions.sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });

      // 只保留最近的 maxRecentSessions 个
      if (sessions.length > AppConstants.maxRecentSessions) {
        return sessions.take(AppConstants.maxRecentSessions).toList();
      }
      return sessions;
    } catch (_) {
      return [];
    }
  }

  /// 保存会话列表（覆盖写入）
  static Future<void> saveSessions(List<TerminalSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(sessions.map((e) => e.toJson()).toList());
    await prefs.setString(_sessionsKey, data);
  }

  /// 新增会话（或更新已有）
  static Future<TerminalSession> upsert(
      TerminalSession session, List<TerminalSession> sessions) async {
    if (sessions.any((s) => s.sessionId == session.sessionId)) {
      // 移除旧的再插入新的（让 updatedAt 生效、排序变化）
      sessions.removeWhere((s) => s.sessionId == session.sessionId);
    }
    sessions.add(session);
    await saveSessions(sessions);
    return session;
  }

  /// 删除会话
  static Future<void> delete(String sessionId, List<TerminalSession> sessions) async {
    sessions.removeWhere((s) => s.sessionId == sessionId);
    await saveSessions(sessions);
  }

  /// 移除最近使用的（当超出上限时）
  static Future<List<TerminalSession>> trimToLimit(List<TerminalSession> sessions) async {
    while (sessions.length > AppConstants.maxRecentSessions) {
      // 移除最近更新的非 pinned 会话
      final unpinned = sessions.where((s) => !s.isPinned).toList();
      if (unpinned.isEmpty) break;
      // remove last updatedAt（最旧的）
      final removee = unpinned.reduce((a, b) => a.updatedAt.isBefore(b.updatedAt) ? a : b);
      sessions.remove(removee);
    }
    await saveSessions(sessions);
    return sessions;
  }

  /// 获取当前活跃会话 ID
  static Future<String?> getCurrentSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentSessionIdKey);
  }

  /// 设置当前活跃会话
  static Future<void> setCurrentSessionId(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentSessionIdKey, sessionId);
  }

  /// 获取全局字体大小
  static Future<double> getFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_globalFontKey) ?? AppConstants.initialFontSize;
  }

  /// 保存全局字体大小
  static Future<void> setFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_globalFontKey, size);
  }

  /// 获取全局配色方案 key
  static Future<String> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_globalThemeKey) ?? 'dracula_dark';
  }

  /// 保存全局配色方案 key
  static Future<void> setTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_globalThemeKey, theme);
  }

  /// 获取全局行高
  static Future<double> getLineHeight() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_globalLineHeightKey) ?? AppConstants.defaultLineHeight;
  }

  /// 保存全局行高
  static Future<void> setLineHeight(double height) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_globalLineHeightKey, height);
  }
}

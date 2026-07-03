import 'package:flutter/material.dart';
import 'package:nex_term/features/sessions/session_store.dart';
import 'package:nex_term/features/sessions/models/terminal_session.dart';
import 'package:nex_term/features/terminal/pages/terminal_page.dart';
import 'dart:math';

/// 首页 - 会话列表（支持创建/选择）
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TerminalSession> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    try {
      final sessions = await SessionStore.getSessions();
      if (mounted) setState(() => _sessions = sessions);
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
 Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NexTerm'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => _showSettingsSheet(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
              ? _buildEmptyState()
              : _buildSessionList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNewSession(context),
        icon: const Icon(Icons.play_arrow),
        label: const Text('New Session'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.terminal, size: 80, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            'Welcome to NexTerm',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'No sessions yet. Tap the button below to start a new terminal.',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionList() {
    return ListView.separated(
      itemCount: _sessions.length + 1,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == _sessions.length) {
          return ListTile(
            leading: Icon(Icons.add_circle_outline, color: Theme.of(context).colorScheme.primary),
            title: const Text('New Session'),
            onTap: () => _createNewSession(context),
          );
        }

        final session = _sessions[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: _sessionColor(session.colorIndex),
            child: const Icon(Icons.terminal, color: Colors.white, size: 20),
          ),
          title: Text(
            session.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text('Updated ${relativeTime(session.updatedAt)}'),
          trailing: session.isPinned ? const Icon(Icons.push_pin, size: 18) : null,
          onLongPress: () => _showSessionOptions(context, session),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => TerminalPage(sessionId: session.sessionId)),
          ),
        );
      },
    );
  }

  /// Create a new terminal session and open it.
  Future<void> _createNewSession(BuildContext ctx) async {
    final now = DateTime.now();
    final sessionId = 'sess_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(99999)}';
    final newSession = TerminalSession(
      sessionId: sessionId,
      label: 'Terminal ${_sessions.length + 1}',
      createdAt: now,
      updatedAt: now,
    );

    _sessions.add(newSession);
    await SessionStore.saveSessions(_sessions);

    if (!mounted) return;
    Navigator.of(ctx).push(
      MaterialPageRoute(builder: (_) => TerminalPage(sessionId: sessionId)),
    );
  }

  Color _sessionColor(int index) {
    const palette = [Colors.purple, Colors.blue, Colors.teal, Colors.orange, Colors.red, Colors.indigo];
    return palette[index % palette.length];
  }

  String relativeTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _showSessionOptions(BuildContext context, TerminalSession session) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Rename'),
            onTap: () => _renameSession(context, session),
          ),
          ListTile(
            leading: Icon(session.isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            title: Text(session.isPinned ? 'Unpin' : 'Pin to Top'),
            onTap: () {
              setState(() => session = session.copyWith(isPinned: !session.isPinned));
              _loadSessions();
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () async {
              _sessions.removeWhere((s) => s.sessionId == session.sessionId);
              await SessionStore.saveSessions(_sessions);
              if (mounted) setState(() {});
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _renameSession(BuildContext context, TerminalSession session) {
    final controller = TextEditingController(text: session.label);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Session'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (controller.text.trim().isNotEmpty) {
              final updated = session.copyWith(label: controller.text.trim());
              _sessions.removeWhere((s) => s.sessionId == session.sessionId);
              _sessions.add(updated);
              SessionStore.saveSessions(_sessions);
              if (mounted) setState(() {});
            }
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _buildBottomSheetContent(context),
    );
  }

  Widget _buildBottomSheetContent(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About NexTerm'),
            subtitle: const Text('v1.0.0 • Terminal Emulator for Android'),
            onTap: () => _showAboutDialog(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Theme'),
            trailing: DropdownButton<String>(
              value: 'dracula_dark',
              items: const [
                DropdownMenuItem(value: 'dracula_dark', child: Text('Dark (Dracula)')),
                DropdownMenuItem(value: 'termux', child: Text('Termux Green')),
              ],
              onChanged: (_) {
                // TODO: 保存全局主题偏好
              },
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.font_download),
            title: const Text('Font Size'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.remove), onPressed: () {}),
                const Text('16px'),
                IconButton(icon: const Icon(Icons.add), onPressed: () {}),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.terminal, size: 48),
        title: const Text('NexTerm'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version 1.0.0'),
            SizedBox(height: 8),
            Text('Open-source terminal emulator for Android.\nPowered by flutter_xterm.'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
}

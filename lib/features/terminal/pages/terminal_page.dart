import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:xterm/xterm.dart';

/// Main terminal view page - xterm VT100 rendering + virtual keyboard overlay
class TerminalPage extends StatefulWidget {
  final String? sessionId;

  const TerminalPage({super.key, this.sessionId});

  @override
  State<TerminalPage> createState() => _TerminalPageState();
}

class _TerminalPageState extends State<TerminalPage> with WidgetsBindingObserver {
  late final TerminalController _controller;
  late final Terminal _terminal;
  Process? _process;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Create the xterm terminal instance
    _terminal = Terminal(
      onOutput: _handleInput,
      maxLines: 10000,
      onTitleChange: (title) => setState(() => _title = title),
    );

    _controller = TerminalController();

    // Start the shell process asynchronously
    _startShell();
  }

  /// Prepare a writable directory to serve as HOME for the shell,
  /// creating minimal `.profile` and `.bashrc` files to prevent
  /// interactive-shell initialization errors.
  Future<String> _prepareShellHome() async {
    // Prefer the app's cache directory — always writable on Android.
    final dir = await getApplicationCacheDirectory();

    // Write an empty .profile so /bin/sh doesn't emit "Permission denied".
    final profileFile = File('${dir.path}/.profile');
    if (!await profileFile.exists()) {
      await profileFile.writeAsString('# Empty .profile for NexTerm\n');
    }

    // Write a minimal .bashrc to suppress bash warnings and set sane defaults.
    final bashrcFile = File('${dir.path}/.bashrc');
    if (!await bashrcFile.exists()) {
      await bashrcFile.writeAsString('''
# Minimal .bashrc for NexTerm terminal
set +o histexpand   # disable ! history expansion (broken without tty)
alias ll='ls -l'
alias la='ls -A'
''');
    }

    return dir.path;
  }

  /// Launch a POSIX shell as the terminal backend.
  Future<void> _startShell() async {
    const List<String> shellPaths = [
      '/system/bin/bash',
      '/system/bin/sh',
    ];

    for (final shellPath in shellPaths) {
      try {
        // Set up a writable HOME directory with minimal profile files.
        final localHome = await _prepareShellHome();

        final proc = await Process.start(
          shellPath,
          ['-i'],
          environment: {
            'TERM': 'xterm-256color',
            'HOME': localHome,
            // Disable job control hint — not available on Android anyway.
            'BASH_ENV': '',
          },
          runInShell: false,
        );

        // Pipe shell output to terminal display.
        proc.stdout.listen(
          (List<int> data) {
            if (mounted && _process != null) {
              final text = String.fromCharCodes(data);
              // Normalize line endings: without a PTY, shells send bare \n
              // (LF) which xterm only moves the cursor down without returning
              // to column 0. We ensure every newline is preceded by CR so the
              // terminal always resets the cursor to the start of the next
              // line. Existing \r\n sequences are left unchanged.
              _terminal.write(
                text.replaceAllMapped(
                  RegExp(r'(?:\r\n|\r|\n)'),
                  (match) => '\r\n',
                ),
              );
            }
          },
          onError: (error) {
            debugPrint('Shell stdout error: $error');
          },
        );

        // Pipe shell errors to terminal display, suppressing known
        // Android-only warnings that stem from the absence of a pty.
        // Dart's Process.start() uses regular pipes instead of pseudo-terminals,
        // so interactive shells emit "can't find tty fd" and job-control warnings.
        proc.stderr.listen(
          (List<int> data) {
            if (mounted && _process != null) {
              final text = String.fromCharCodes(data);
              // Filter out messages we know are harmless on Android:
              //   - "can't find tty fd: No such device or address"
              //   - "warning: won't have full job control"
              //   - "Permission denied" from missing .profile/.bashrc etc.
              if (!_suppressAndroidStderr(text)) {
                // Normalize line endings the same way as stdout.
                _terminal.write(
                  text.replaceAllMapped(
                    RegExp(r'(?:\r\n|\r|\n)'),
                    (match) => '\r\n',
                  ),
                );
              }
            }
          },
          onError: (error) {
            debugPrint('Shell stderr error: $error');
          },
        );

        // Listen for process exit.
        proc.exitCode.then((code) {
          if (mounted && _process != null) {
            _terminal.write('\n\n[Process exited with code $code]');
            setState(() => _title = 'Session ended');
          }
        });

        _process = proc;
        debugPrint('Shell started: $shellPath -i (PID ${proc.pid})');
        return;
      } catch (e) {
        debugPrint('Failed to start shell "$shellPath": $e');
        continue;
      }
    }

    // No shell available — show an error message.
    if (mounted && _process == null) {
      _terminal.write('Error: no POSIX shell available on this device.');
      debugPrint('No suitable shell found for terminal backend');
    }
  }

  /// Returns true if [stderr] contains messages we know are harmless
  /// on Android (no pty available).
  bool _suppressAndroidStderr(String stderr) {
    return stderr.contains("can't find tty") ||
        stderr.contains("won't have full job control") ||
        stderr.contains('Permission denied') ||
        stderr.contains(": not found");
  }

  String _title = 'Terminal';

  void _handleInput(String data) {
    // Write to terminal for local display (local echo) so the user can see
    // what they type. Then forward to shell stdin for processing.
    if (data.isNotEmpty) {
      _terminal.write(data);
    }
    if (_process != null && data.isNotEmpty) {
      _process!.stdin.add(utf8.encode(data));
    }
  }

  @override
  void didChangePlatformBrightness() => setState(() {});

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();

    // Kill the shell process on page disposal
    _process?.kill();
    _process = null;

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_title.isEmpty ? 'Terminal' : _title),
          actions: [
            IconButton(
              icon: const Icon(Icons.keyboard_hide),
              tooltip: 'Hide Keyboard',
              onPressed: () => setState(() => _keyboardVisible = !_keyboardVisible),
            ),
            PopupMenuButton<String>(
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'new_session', child: Text('New Session')),
                PopupMenuDivider(),
                PopupMenuItem(value: 'select_copy', child: Text('Select & Copy')),
                PopupMenuDivider(),
                PopupMenuItem(value: 'font_size', child: Text('Font Size')),
                PopupMenuItem(value: 'theme', child: Text('Theme')),
              ],
              onSelected: _onMenuAction,
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Focus(
                  autofocus: true,
                  child: TerminalView(
                    _terminal,
                    controller: _controller,
                    backgroundOpacity: 0.92,
                    onSecondaryTapDown: (details, offset) {
                      final sel = _controller.selection;
                      if (sel != null) {
                        final text = _terminal.buffer.getText(sel);
                        _controller.clearSelection();
                        debugPrint('Selected: $text');
                      }
                    },
                  ),
                ),
              ),
              if (_keyboardVisible) _buildKeyboardBar(),
            ],
          ),
        ),
      ),
    );
  }

  bool _keyboardVisible = true;

  Widget _buildKeyboardBar() {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          // ESC key
          Expanded(child: _keyButton('ESC', () => _terminal.keyInput(TerminalKey.escape))),
          // TAB key
          Expanded(child: _keyButton('TAB', () => _terminal.keyInput(TerminalKey.tab))),

          const Spacer(flex: 2),

          // Clear Screen (Ctrl+L)
          Expanded(child: _keyButton('CLS', () => _terminal.keyInput(TerminalKey.keyL, ctrl: true))),
          // Interrupt (Ctrl+C)
          Expanded(
            child: _keyButton('INT', () => _terminal.keyInput(TerminalKey.keyC, ctrl: true), isError: true),
          ),

          const Spacer(flex: 2),

          IconButton(
            icon: const Icon(Icons.backspace),
            onPressed: () => _terminal.keyInput(TerminalKey.backspace),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 36),
          ),
        ],
      ),
    );
  }

  Widget _keyButton(String label, VoidCallback? onPressed, {bool isError = false}) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: (isError ? colors.error : colors.primary)
            .withValues(alpha: 0.15),
        foregroundColor: isError ? colors.onError : colors.onSurface,
        minimumSize: const Size(40, 36),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  void _onMenuAction(String action) async {
    switch (action) {
      case 'new_session':
        Navigator.pop(context);
        break;
      case 'select_copy':
        // Copy selected text to system clipboard
        final sel = _controller.selection;
        if (sel != null && context.mounted) {
          final text = _terminal.buffer.getText(sel);
          await Clipboard.setData(ClipboardData(text: text));
          _controller.clearSelection();
        } else if (context.mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Copy Text'),
              content: TextField(controller: textEditingController ??= TextEditingController(), maxLines: 5),
              actions: [
                TextButton(
                  onPressed: () {
                    textEditingController?.dispose();
                    Navigator.pop(context);
                  },
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        }
        break;
      case 'font_size':
        _showFontSizeDialog();
        break;
      case 'theme':
        _showThemePicker();
        break;
    }
  }

  TextEditingController? textEditingController;

  void _showFontSizeDialog() {
    final currentCols = _terminal.viewWidth;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDialogState) => AlertDialog(
          title: const Text('Font Size'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Terminal size: x cols/rows'),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.font_download),
                title: const Text('Adjust font scaling'),
                subtitle: Slider(
                  value: (currentCols / 80).clamp(0.5, 2.0),
                  min: 0.5,
                  max: 2.0,
                  divisions: 30,
                  label: ((currentCols / 80 * 100).toInt()).toString(),
                  onChanged: (v) => setDialogState(() {}),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  void _showThemePicker() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Color Scheme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.brightness_2),
              title: const Text('Dark (default)'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.nightlight),
              title: const Text('Ocean'),
              subtitle: const Text('Blue palette'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}


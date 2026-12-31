import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const FajarCodeEditorApp());
}

class FajarCodeEditorApp extends StatelessWidget {
  const FajarCodeEditorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fajar Code Editor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF007ACC),
          surface: Color(0xFF252526),
        ),
        textSelectionTheme: const TextSelectionThemeData(
          selectionColor: Color(0xFF264F78),
          cursorColor: Colors.white,
          selectionHandleColor: Color(0xFF007ACC),
        ),
        scrollbarTheme: ScrollbarThemeData(
          thumbVisibility: WidgetStateProperty.all(true),
          thickness: WidgetStateProperty.all(14),
          radius: const Radius.circular(8),
          thumbColor: WidgetStateProperty.all(Colors.white24),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, _, _) => const EditorHomePage(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 96,
                height: 96,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.code,
                  size: 72,
                  color: Color(0xFF007ACC),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              _EditorHomePageState.appName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Versi ${_EditorHomePageState.appVersion}',
              style: TextStyle(
                fontSize: 13,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 28),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Color(0xFF007ACC),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SyntaxTextController extends TextEditingController {
  final String fileExtension;

  SyntaxTextController({super.text, required this.fileExtension});

  static const _colorKeyword = Color(0xFF569CD6); // Biru VS Code
  static const _colorControl = Color(0xFFC586C0); // Ungu (if, return, for, func, etc.)
  static const _colorString = Color(0xFFCE9178); // Oranye kecoklatan
  static const _colorComment = Color(0xFF6A9955); // Hijau komentar
  static const _colorNumber = Color(0xFFB5CEA8); // Hijau muda angka
  static const _colorFunc = Color(0xFFDCDCAA); // Kuning pucat fungsi
  static const _colorType = Color(0xFF4EC9B0); // Teal tipe/class/node
  static const _colorTag = Color(0xFF569CD6); // Tag HTML
  static const _colorAttr = Color(0xFF9CDCFE); // Atribut HTML / property CSS / variabel
  static const _colorAnnotation = Color(0xFFDCDCAA); // @export, @onready, [Attribute]

  static RegExp? _buildPattern(String ext) {
    switch (ext) {
      case '.gd':
        return RegExp(
          r'(?<comment>#.*$)'
          r'|(?<string>"""[\s\S]*?"""|"(?:\\.|[^"\\])*"|' "'" r"(?:\\.|[^'\\])*')"
          r'|(?<annotation>@[a-zA-Z_]\w*)'
          r'|(?<control>\b(?:if|elif|else|for|while|match|break|continue|pass|return|await|yield)\b)'
          r'|(?<keyword>\b(?:func|var|const|class|class_name|extends|signal|enum|static|export|onready|tool|preload|load|self|super|true|false|null|and|or|not|in|is|as|void)\b)'
          r'|(?<type>\b(?:int|float|bool|String|Vector2|Vector3|Vector4|Color|Node|Node2D|Node3D|Control|CanvasItem|Array|Dictionary|Variant|Resource|PackedScene)\b)'
          r'|(?<number>\b\d+(?:\.\d+)?\b)'
          r'|(?<func>\b[a-zA-Z_]\w*(?=\s*\())',
          multiLine: true,
        );
      case '.php':
        return RegExp(
          r'(?<comment>//.*$|#.*$|/\*[\s\S]*?\*/|<!--[\s\S]*?-->)'
          r'|(?<string>"(?:\\.|[^"\\])*"|' "'" r"(?:\\.|[^'\\])*')"
          r'|(?<attr>\$[a-zA-Z_]\w*)'
          r'|(?<control>\b(?:if|elseif|else|endif|switch|case|default|for|foreach|endforeach|while|do|break|continue|return|try|catch|finally|throw|match)\b)'
          r'|(?<keyword>\b(?:function|class|interface|trait|extends|implements|public|private|protected|static|final|abstract|const|new|echo|print|require|require_once|include|include_once|use|namespace|true|false|null|array|fn)\b)'
          r'|(?<tag></?[a-zA-Z][a-zA-Z0-9\-]*|/?>|<\?php|\?>)'
          r'|(?<number>\b\d+(?:\.\d+)?\b)'
          r'|(?<func>\b[a-zA-Z_]\w*(?=\s*\())',
          multiLine: true,
        );
      case '.js':
      case '.mjs':
      case '.ts':
        return RegExp(
          r'(?<comment>//.*$|/\*[\s\S]*?\*/)'
          r'|(?<string>`(?:\\.|[^`\\])*`|"(?:\\.|[^"\\])*"|' "'" r"(?:\\.|[^'\\])*')"
          r'|(?<control>\b(?:if|else|switch|case|default|for|while|do|break|continue|return|try|catch|finally|throw|await|yield)\b)'
          r'|(?<keyword>\b(?:function|var|let|const|class|extends|new|this|super|import|export|from|async|typeof|instanceof|true|false|null|undefined|in|of)\b)'
          r'|(?<number>\b\d+(?:\.\d+)?\b)'
          r'|(?<func>\b[a-zA-Z_$]\w*(?=\s*\())',
          multiLine: true,
        );
      case '.cs':
        return RegExp(
          r'(?<comment>//.*$|/\*[\s\S]*?\*/)'
          r'|(?<string>@?"(?:\\.|[^"\\])*"|' "'" r"(?:\\.|[^'\\])*')"
          r'|(?<control>\b(?:if|else|switch|case|default|for|foreach|while|do|break|continue|return|try|catch|finally|throw|await|yield)\b)'
          r'|(?<keyword>\b(?:public|private|protected|internal|static|readonly|const|class|struct|interface|enum|namespace|using|new|this|base|virtual|override|abstract|async|void|var|true|false|null|in|is|as|out|ref)\b)'
          r'|(?<type>\b(?:int|float|double|decimal|bool|string|char|object|List|Dictionary|Task|Vector2|Vector3|GameObject|MonoBehaviour|Transform)\b)'
          r'|(?<number>\b\d+(?:\.\d+)?[fFdDmM]?\b)'
          r'|(?<func>\b[a-zA-Z_]\w*(?=\s*\())',
          multiLine: true,
        );
      case '.html':
      case '.htm':
        return RegExp(
          r'(?<comment><!--[\s\S]*?-->)'
          r'|(?<string>"(?:\\.|[^"\\])*"|' "'" r"(?:\\.|[^'\\])*')"
          r'|(?<tag></?[a-zA-Z][a-zA-Z0-9\-]*|/?>|<!DOCTYPE)'
          r'|(?<attr>\b[a-zA-Z\-]+(?=\s*=))',
          multiLine: true,
        );
      case '.css':
        return RegExp(
          r'(?<comment>/\*[\s\S]*?\*/)'
          r'|(?<string>"(?:\\.|[^"\\])*"|' "'" r"(?:\\.|[^'\\])*')"
          r'|(?<attr>\b[a-zA-Z\-]+(?=\s*:))'
          r'|(?<type>[.#][a-zA-Z_][\w\-]*)'
          r'|(?<number>#[0-9a-fA-F]{3,8}\b|\b\d+(?:\.\d+)?(?:px|em|rem|%|vh|vw|s|ms)?\b)',
          multiLine: true,
        );
      case '.json':
        return RegExp(
          r'(?<attr>"(?:\\.|[^"\\])*"(?=\s*:))'
          r'|(?<string>"(?:\\.|[^"\\])*")'
          r'|(?<keyword>\b(?:true|false|null)\b)'
          r'|(?<number>-?\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b)',
          multiLine: true,
        );
      default:
        return null;
    }
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final baseStyle = style ?? const TextStyle();
    final pattern = _buildPattern(fileExtension.toLowerCase());
    if (pattern == null || text.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }

      bool has(String name) =>
          match.groupNames.contains(name) && match.namedGroup(name) != null;

      Color? color;
      if (has('comment')) {
        color = _colorComment;
      } else if (has('string')) {
        color = _colorString;
      } else if (has('control')) {
        color = _colorControl;
      } else if (has('keyword')) {
        color = _colorKeyword;
      } else if (has('type')) {
        color = _colorType;
      } else if (has('tag')) {
        color = _colorTag;
      } else if (has('attr')) {
        color = _colorAttr;
      } else if (has('annotation')) {
        color = _colorAnnotation;
      } else if (has('number')) {
        color = _colorNumber;
      } else if (has('func')) {
        color = _colorFunc;
      }

      spans.add(TextSpan(
        text: match.group(0),
        style: color != null ? baseStyle.copyWith(color: color) : null,
      ));
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return TextSpan(style: baseStyle, children: spans);
  }
}

class EditorTab {
  final String path;
  final SyntaxTextController controller;
  final List<String> undoStack = [];
  final List<String> redoStack = [];
  String lastSavedText;
  bool isDirty;

  EditorTab({
    required this.path,
    required String content,
    this.isDirty = false,
  })  : controller = SyntaxTextController(
          text: content,
          fileExtension: p.extension(path),
        ),
        lastSavedText = content;

  String get name => p.basename(path);
}

enum SortMode { nameAsc, nameDesc, ext }

class EditorHomePage extends StatefulWidget {
  const EditorHomePage({super.key});

  @override
  State<EditorHomePage> createState() => _EditorHomePageState();
}

class _EditorHomePageState extends State<EditorHomePage> {
  String? currentFolder;
  List<String> recentFolders = [];
  List<FileSystemEntity> folderEntries = [];
  final Set<String> expandedFolders = {};
  bool showExplorer = true;
  bool hideUid = false;
  SortMode sortMode = SortMode.nameAsc;
  final TextEditingController explorerSearchCtrl = TextEditingController();

  final List<EditorTab> tabs = [];
  int? activeTabIndex;

  double editorFontSize = 14;
  bool wordWrap = false;
  bool keyboardLocked = false;
  bool showFind = false;
  bool showReplace = false;
  static const String appName = 'Fajar Code Editor';
  static const String appVersion = '1.0.0';

  bool shiftActive = false;
  int? dragStartLine;
  String? clipboardFilePath;
  bool clipboardIsCut = false;

  final TextEditingController findCtrl = TextEditingController();
  final TextEditingController replaceCtrl = TextEditingController();
  final FocusNode editorFocus = FocusNode();
  final ScrollController verticalScroll = ScrollController();
  final ScrollController horizontalScroll = ScrollController();
  int currentMatchIdx = 0;
  String statusMsg = 'Siap';

  EditorTab? get activeTab =>
      (activeTabIndex != null && activeTabIndex! < tabs.length)
          ? tabs[activeTabIndex!]
          : null;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      recentFolders = prefs.getStringList('recent_folders') ?? [];
      editorFontSize = prefs.getDouble('font_size') ?? 14;
      wordWrap = prefs.getBool('word_wrap') ?? false;
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('recent_folders', recentFolders);
    await prefs.setDouble('font_size', editorFontSize);
    await prefs.setBool('word_wrap', wordWrap);
  }

  Future<void> _ensureStoragePermission() async {
    if (Platform.isAndroid) {
      if (!await Permission.manageExternalStorage.isGranted) {
        await Permission.manageExternalStorage.request();
      }
    }
  }

  Future<void> _pickFolder() async {
    await _ensureStoragePermission();
    final selected = await FilePicker.getDirectoryPath();
    if (selected != null) {
      _openFolder(selected);
    }
  }

  void _openFolder(String folderPath) {
    final dir = Directory(folderPath);
    if (!dir.existsSync()) {
      setState(() => statusMsg = 'Folder tidak ditemukan');
      return;
    }
    setState(() {
      currentFolder = folderPath;
      recentFolders.remove(folderPath);
      recentFolders.insert(0, folderPath);
      if (recentFolders.length > 10) recentFolders = recentFolders.sublist(0, 10);
      showExplorer = true;
      statusMsg = 'Folder dibuka: ${p.basename(folderPath)}';
    });
    _savePrefs();
    _refreshTree();
  }

  void _refreshTree() {
    if (currentFolder == null) return;
    final dir = Directory(currentFolder!);
    try {
      final list = dir.listSync(followLinks: false).where((e) {
        final name = p.basename(e.path);
        return !name.startsWith('.') && name != 'target' && name != 'node_modules';
      }).toList();
      list.sort((a, b) {
        final aDir = a is Directory;
        final bDir = b is Directory;
        if (aDir != bDir) return aDir ? -1 : 1;
        final na = p.basename(a.path).toLowerCase();
        final nb = p.basename(b.path).toLowerCase();
        switch (sortMode) {
          case SortMode.nameAsc:
            return na.compareTo(nb);
          case SortMode.nameDesc:
            return nb.compareTo(na);
          case SortMode.ext:
            final cmp = p.extension(na).compareTo(p.extension(nb));
            return cmp != 0 ? cmp : na.compareTo(nb);
        }
      });
      setState(() => folderEntries = list);
    } catch (e) {
      setState(() => statusMsg = 'Gagal membaca folder: $e');
    }
  }

  Future<void> _openFile(String filePath) async {
    final existing = tabs.indexWhere((t) => t.path == filePath);
    if (existing != -1) {
      setState(() => activeTabIndex = existing);
      return;
    }
    try {
      final content = await File(filePath).readAsString();
      setState(() {
        tabs.add(EditorTab(path: filePath, content: content));
        activeTabIndex = tabs.length - 1;
        statusMsg = 'Membuka: ${p.basename(filePath)}';
      });
    } catch (e) {
      setState(() => statusMsg = 'Gagal membuka file: $e');
    }
  }

  Future<void> _saveTab(int idx) async {
    if (idx < 0 || idx >= tabs.length) return;
    final tab = tabs[idx];
    try {
      await File(tab.path).writeAsString(tab.controller.text);
      setState(() {
        tab.isDirty = false;
        tab.lastSavedText = tab.controller.text;
        statusMsg = 'Tersimpan: ${tab.name}';
      });
    } catch (e) {
      setState(() => statusMsg = 'Gagal menyimpan: $e');
    }
  }

  Future<void> _saveAll() async {
    int count = 0;
    for (int i = 0; i < tabs.length; i++) {
      if (tabs[i].isDirty) {
        await _saveTab(i);
        count++;
      }
    }
    setState(() => statusMsg = '$count file disimpan');
  }

  void _pushUndo(EditorTab tab, String prev) {
    if (tab.undoStack.isNotEmpty && tab.undoStack.last == prev) return;
    tab.undoStack.add(prev);
    if (tab.undoStack.length > 100) tab.undoStack.removeAt(0);
    tab.redoStack.clear();
  }

  void _undo() {
    final tab = activeTab;
    if (tab == null || tab.undoStack.isEmpty) return;
    final prev = tab.undoStack.removeLast();
    tab.redoStack.add(tab.controller.text);
    setState(() {
      tab.controller.text = prev;
      tab.isDirty = prev != tab.lastSavedText;
      statusMsg = 'Undo';
    });
  }

  void _redo() {
    final tab = activeTab;
    if (tab == null || tab.redoStack.isEmpty) return;
    final next = tab.redoStack.removeLast();
    tab.undoStack.add(tab.controller.text);
    setState(() {
      tab.controller.text = next;
      tab.isDirty = next != tab.lastSavedText;
      statusMsg = 'Redo';
    });
  }

  void _moveCursor(String direction) {
    final tab = activeTab;
    if (tab == null) return;
    final text = tab.controller.text;
    if (text.isEmpty) return;

    final sel = tab.controller.selection;
    int base = sel.isValid ? sel.baseOffset : text.length;
    int extent = sel.isValid ? sel.extentOffset : text.length;
    int newPos = extent;

    bool isWordChar(String ch) => RegExp(r'[a-zA-Z0-9_]').hasMatch(ch);

    switch (direction) {
      case 'left':
        if (newPos > 0) {
          newPos--;
        }
        break;
      case 'right':
        if (newPos < text.length) {
          newPos++;
        }
        break;
      case 'up':
        final lineStart = text.lastIndexOf('\n', extent > 0 ? extent - 1 : 0);
        if (lineStart != -1 && extent > 0) {
          final col = extent - lineStart - 1;
          final prevLineStart =
              lineStart > 0 ? text.lastIndexOf('\n', lineStart - 1) : -1;
          final prevLineLen = lineStart - (prevLineStart + 1);
          newPos = prevLineStart + 1 + col.clamp(0, prevLineLen);
        } else {
          newPos = 0;
        }
        break;
      case 'down':
        final lineStart =
            extent > 0 ? text.lastIndexOf('\n', extent - 1) + 1 : 0;
        final col = extent - lineStart;
        final lineEnd = text.indexOf('\n', extent);
        if (lineEnd != -1) {
          final nextLineStart = lineEnd + 1;
          final nextLineEnd = text.indexOf('\n', nextLineStart);
          final nextLineLen = (nextLineEnd == -1 ? text.length : nextLineEnd) -
              nextLineStart;
          newPos = nextLineStart + col.clamp(0, nextLineLen);
        } else {
          newPos = text.length;
        }
        break;
    }

    setState(() {
      if (shiftActive) {
        tab.controller.selection =
            TextSelection(baseOffset: base, extentOffset: newPos);
      } else {
        tab.controller.selection = TextSelection.collapsed(offset: newPos);
      }
    });
    editorFocus.requestFocus();
  }

  void _selectLineRange(int startLine, int endLine) {
    final tab = activeTab;
    if (tab == null) return;
    final text = tab.controller.text;
    final lines = text.split('\n');
    if (lines.isEmpty) return;

    final first = (startLine < endLine ? startLine : endLine).clamp(0, lines.length - 1);
    final last = (startLine > endLine ? startLine : endLine).clamp(0, lines.length - 1);

    int startOffset = 0;
    for (int i = 0; i < first; i++) {
      startOffset += lines[i].length + 1;
    }

    int endOffset = startOffset;
    for (int i = first; i <= last; i++) {
      endOffset += lines[i].length;
      if (i < last) endOffset += 1;
    }

    setState(() {
      tab.controller.selection = TextSelection(
        baseOffset: startOffset,
        extentOffset: endOffset,
      );
    });
  }

  double _measureLineHeight() {
    final tp = TextPainter(
      text: TextSpan(
        text: 'M',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: editorFontSize,
          height: 1.45,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.of(context).textScaler,
    )..layout();
    return tp.height;
  }

  int _lineIndexFromDy(double dy, int lineCount) {
    final lineHeight = _measureLineHeight();
    final adjustedDy = dy - 12.0; // sesuai padding top: 12 di lineGutter
    final idx = (adjustedDy / lineHeight).floor();
    return idx.clamp(0, lineCount - 1);
  }

  void _insertText(String text) {
    final tab = activeTab;
    if (tab == null) return;
    _pushUndo(tab, tab.controller.text);
    final sel = tab.controller.selection;
    final cur = tab.controller.text;
    final start = sel.isValid ? sel.start : cur.length;
    final end = sel.isValid ? sel.end : cur.length;
    final updated = cur.replaceRange(start, end, text);
    setState(() {
      tab.controller.value = TextEditingValue(
        text: updated,
        selection: TextSelection.collapsed(offset: start + text.length),
      );
      tab.isDirty = true;
    });
  }

  List<TextRange> _findMatches(String content, String query) {
    if (query.isEmpty) return [];
    final results = <TextRange>[];
    int start = 0;
    while (true) {
      final idx = content.indexOf(query, start);
      if (idx == -1) break;
      results.add(TextRange(start: idx, end: idx + query.length));
      start = idx + query.length;
    }
    return results;
  }

  void _jumpToMatch(int delta) {
    final tab = activeTab;
    if (tab == null) return;
    final matches = _findMatches(tab.controller.text, findCtrl.text);
    if (matches.isEmpty) return;
    setState(() {
      currentMatchIdx = (currentMatchIdx + delta) % matches.length;
      if (currentMatchIdx < 0) currentMatchIdx += matches.length;
      final m = matches[currentMatchIdx];
      tab.controller.selection =
          TextSelection(baseOffset: m.start, extentOffset: m.end);
    });

    // Pastikan sorotan terlihat dengan memberi fokus ke editor (keyboard tetap aman jika mode baca aktif)
    editorFocus.requestFocus();

    // Estimasi auto-scroll vertikal ke baris tempat hasil ditemukan
    final textBefore = tab.controller.text.substring(0, matches[currentMatchIdx].start);
    final lineIndex = '\n'.allMatches(textBefore).length;
    final lineHeight = editorFontSize * 1.45;
    final targetOffset = (lineIndex * lineHeight) - 80;
    if (verticalScroll.hasClients) {
      verticalScroll.animateTo(
        targetOffset.clamp(0.0, verticalScroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  void _closeTab(int idx) {
    final tab = tabs[idx];
    if (!tab.isDirty) {
      _forceCloseTab(idx);
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Perubahan Belum Disimpan'),
        content: Text('Simpan "${tab.name}" sebelum menutup?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveTab(idx).then((_) => _forceCloseTab(idx));
            },
            child: const Text('Save'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _forceCloseTab(idx);
            },
            child: const Text("Don't Save"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _forceCloseTab(int idx) {
    setState(() {
      tabs[idx].controller.dispose();
      tabs.removeAt(idx);
      if (tabs.isEmpty) {
        activeTabIndex = null;
      } else if (activeTabIndex != null && activeTabIndex! >= tabs.length) {
        activeTabIndex = tabs.length - 1;
      }
    });
  }

  String _uniquePath(String targetDir, String baseName) {
    var candidate = p.join(targetDir, baseName);
    if (!FileSystemEntity.isFileSync(candidate) &&
        !FileSystemEntity.isDirectorySync(candidate)) {
      return candidate;
    }
    final ext = p.extension(baseName);
    final stem = p.basenameWithoutExtension(baseName);
    int i = 1;
    while (true) {
      candidate = p.join(targetDir, '${stem}_copy${i == 1 ? '' : '_$i'}$ext');
      if (!FileSystemEntity.isFileSync(candidate) &&
          !FileSystemEntity.isDirectorySync(candidate)) {
        return candidate;
      }
      i++;
    }
  }

  Future<void> _copyDirectoryRecursive(Directory src, Directory dst) async {
    if (!dst.existsSync()) dst.createSync(recursive: true);
    for (final entity in src.listSync(followLinks: false)) {
      final newPath = p.join(dst.path, p.basename(entity.path));
      if (entity is Directory) {
        await _copyDirectoryRecursive(entity, Directory(newPath));
      } else if (entity is File) {
        await entity.copy(newPath);
      }
    }
  }

  Future<void> _createNewEntry(String targetDir, {required bool isFolder}) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isFolder ? 'Folder Baru' : 'File Baru'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isFolder ? 'nama_folder' : 'nama_file.gd',
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Buat'),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;

    final newPath = p.join(targetDir, name);
    try {
      if (isFolder) {
        await Directory(newPath).create(recursive: true);
        setState(() {
          expandedFolders.add(targetDir);
          expandedFolders.add(newPath);
          statusMsg = 'Folder dibuat: $name';
        });
      } else {
        final file = File(newPath);
        if (!file.existsSync()) await file.create(recursive: true);
        setState(() {
          expandedFolders.add(targetDir);
          statusMsg = 'File dibuat: $name';
        });
        _openFile(newPath);
      }
      _refreshTree();
    } catch (e) {
      setState(() => statusMsg = 'Gagal membuat: $e');
    }
  }

  Future<void> _renameEntry(FileSystemEntity entity) async {
    final oldName = p.basename(entity.path);
    final ctrl = TextEditingController(text: oldName);
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (newName == null || newName.isEmpty || newName == oldName) return;

    final newPath = p.join(p.dirname(entity.path), newName);
    try {
      await entity.rename(newPath);
      final tabIdx = tabs.indexWhere((t) => t.path == entity.path);
      if (tabIdx != -1) {
        final content = tabs[tabIdx].controller.text;
        final wasDirty = tabs[tabIdx].isDirty;
        tabs[tabIdx].controller.dispose();
        tabs[tabIdx] = EditorTab(
          path: newPath,
          content: content,
          isDirty: wasDirty,
        );
      }
      setState(() => statusMsg = 'Diubah: $oldName → $newName');
      _refreshTree();
    } catch (e) {
      setState(() => statusMsg = 'Gagal rename: $e');
    }
  }

  Future<void> _deleteEntry(FileSystemEntity entity) async {
    final name = p.basename(entity.path);
    final isDir = entity is Directory;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus ${isDir ? 'Folder' : 'File'}?'),
        content: Text('Yakin ingin menghapus "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final tabIdx = tabs.indexWhere((t) => t.path == entity.path);
      if (tabIdx != -1) _forceCloseTab(tabIdx);
      await entity.delete(recursive: true);
      setState(() => statusMsg = 'Dihapus: $name');
      _refreshTree();
    } catch (e) {
      setState(() => statusMsg = 'Gagal menghapus: $e');
    }
  }

  Future<void> _shareFile(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      setState(() => statusMsg = 'File tidak ditemukan');
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          text: p.basename(filePath),
        ),
      );
    } catch (e) {
      setState(() => statusMsg = 'Gagal share file: $e');
    }
  }

  Future<void> _duplicateEntry(FileSystemEntity entity) async {
    final targetDir = p.dirname(entity.path);
    final baseName = p.basename(entity.path);
    final destPath = _uniquePath(targetDir, baseName);
    try {
      if (entity is File) {
        await entity.copy(destPath);
      } else if (entity is Directory) {
        await _copyDirectoryRecursive(entity, Directory(destPath));
      }
      setState(() => statusMsg = 'Diduplikat: ${p.basename(destPath)}');
      _refreshTree();
    } catch (e) {
      setState(() => statusMsg = 'Gagal duplikat: $e');
    }
  }

  Future<void> _pasteInto(String targetDir) async {
    if (clipboardFilePath == null) return;
    final srcPath = clipboardFilePath!;
    final isFile = FileSystemEntity.isFileSync(srcPath);
    final isDir = FileSystemEntity.isDirectorySync(srcPath);
    if (!isFile && !isDir) {
      setState(() => statusMsg = 'Sumber tidak ditemukan');
      return;
    }

    final baseName = p.basename(srcPath);
    final destPath = _uniquePath(targetDir, baseName);

    try {
      if (clipboardIsCut) {
        if (isFile) {
          try {
            await File(srcPath).rename(destPath);
          } catch (_) {
            await File(srcPath).copy(destPath);
            await File(srcPath).delete();
          }
        } else {
          await Directory(srcPath).rename(destPath);
        }
        clipboardFilePath = null;
        clipboardIsCut = false;
        setState(() => statusMsg = 'Dipindahkan: ${p.basename(destPath)}');
      } else {
        if (isFile) {
          await File(srcPath).copy(destPath);
        } else {
          await _copyDirectoryRecursive(Directory(srcPath), Directory(destPath));
        }
        setState(() => statusMsg = 'Disalin ke: ${p.basename(targetDir)}');
      }
      expandedFolders.add(targetDir);
      _refreshTree();
    } catch (e) {
      setState(() => statusMsg = 'Gagal paste: $e');
    }
  }

  void _showEntryMenu(FileSystemEntity entity) {
    final isDir = entity is Directory;
    final targetDir = isDir ? entity.path : p.dirname(entity.path);
    final name = p.basename(entity.path);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF252526),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              title: Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              subtitle: Text(
                isDir ? 'Folder' : 'File',
                style: const TextStyle(fontSize: 11, color: Colors.white54),
              ),
            ),
            const Divider(height: 1),
            if (isDir) ...[
              ListTile(
                leading: const Icon(Icons.note_add_outlined, size: 20),
                title: const Text('File Baru di sini'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createNewEntry(targetDir, isFolder: false);
                },
              ),
              ListTile(
                leading: const Icon(Icons.create_new_folder_outlined, size: 20),
                title: const Text('Folder Baru di sini'),
                onTap: () {
                  Navigator.pop(ctx);
                  _createNewEntry(targetDir, isFolder: true);
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.drive_file_rename_outline, size: 20),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(ctx);
                _renameEntry(entity);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy, size: 20),
              title: const Text('Copy'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  clipboardFilePath = entity.path;
                  clipboardIsCut = false;
                  statusMsg = 'Copy: $name';
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_cut, size: 20),
              title: const Text('Cut'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  clipboardFilePath = entity.path;
                  clipboardIsCut = true;
                  statusMsg = 'Cut: $name';
                });
              },
            ),
            if (clipboardFilePath != null)
              ListTile(
                leading: const Icon(Icons.content_paste, size: 20),
                title: Text('Paste (${p.basename(clipboardFilePath!)})'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pasteInto(targetDir);
                },
              ),
            if (!isDir)
              ListTile(
                leading: const Icon(Icons.share_outlined, size: 20),
                title: const Text('Share'),
                onTap: () {
                  Navigator.pop(ctx);
                  _shareFile(entity.path);
                },
              ),
            ListTile(
              leading: const Icon(Icons.file_copy_outlined, size: 20),
              title: const Text('Duplicate'),
              onTap: () {
                Navigator.pop(ctx);
                _duplicateEntry(entity);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
              title: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pop(ctx);
                _deleteEntry(entity);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text('Ukuran Font:'),
                  Expanded(
                    child: Slider(
                      min: 10,
                      max: 28,
                      divisions: 18,
                      value: editorFontSize,
                      label: editorFontSize.round().toString(),
                      onChanged: (v) {
                        setDlgState(() => editorFontSize = v);
                        setState(() => editorFontSize = v);
                        _savePrefs();
                      },
                    ),
                  ),
                ],
              ),
              CheckboxListTile(
                title: const Text('Word Wrap'),
                value: wordWrap,
                onChanged: (v) {
                  setDlgState(() => wordWrap = v ?? false);
                  setState(() => wordWrap = v ?? false);
                  _savePrefs();
                },
              ),
              CheckboxListTile(
                title: const Text('Kunci Keyboard (Mode Baca)'),
                value: keyboardLocked,
                onChanged: (v) {
                  setDlgState(() => keyboardLocked = v ?? false);
                  setState(() => keyboardLocked = v ?? false);
                },
              ),
              const Divider(height: 24, color: Colors.white24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'About',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF3C3C3C)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Versi $appVersion',
                      style: TextStyle(fontSize: 12, color: Colors.white60),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Mobile code editor ringan bergaya VS Code dengan dukungan PHP, HTML, JS, GDScript, CSS, C#, dan JSON.',
                      style: TextStyle(fontSize: 11, color: Colors.white54),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  (IconData, Color) _getFileStyle(String fileName) {
    final ext = p.extension(fileName).toLowerCase();
    switch (ext) {
      case '.php':
        return (Icons.php, const Color(0xFF8892BE)); // Ungu kebiruan PHP
      case '.html':
      case '.htm':
        return (Icons.html, const Color(0xFFE34F26)); // Oranye HTML5
      case '.css':
        return (Icons.css, const Color(0xFF264DE4)); // Biru CSS3
      case '.js':
      case '.mjs':
        return (Icons.javascript, const Color(0xFFF7DF1E)); // Kuning JS
      case '.ts':
        return (Icons.code, const Color(0xFF3178C6)); // Biru TypeScript
      case '.gd':
        return (Icons.sports_esports, const Color(0xFF478CBF)); // Biru Godot
      case '.tscn':
      case '.tres':
        return (Icons.view_in_ar, const Color(0xFF478CBF)); // Scene/Resource Godot
      case '.cs':
        return (Icons.integration_instructions, const Color(0xFF68217A)); // Ungu C#
      case '.json':
        return (Icons.data_object, const Color(0xFFCBCB41)); // Kuning zaitun JSON
      case '.dart':
        return (Icons.flutter_dash, const Color(0xFF0175C2)); // Biru Dart/Flutter
      case '.py':
        return (Icons.terminal, const Color(0xFF3776AB)); // Biru Python
      case '.md':
        return (Icons.description, const Color(0xFF519ABA)); // Biru muda Markdown
      case '.png':
      case '.jpg':
      case '.jpeg':
      case '.webp':
      case '.svg':
        return (Icons.image_outlined, const Color(0xFFA074C4)); // Ungu gambar
      case '.txt':
        return (Icons.article_outlined, const Color(0xFFCCCCCC)); // Abu-abu teks
      case '.xml':
        return (Icons.code, const Color(0xFFE37933)); // Oranye XML
      case '.sql':
        return (Icons.storage, const Color(0xFFDA8B00)); // Emas SQL
      default:
        return (Icons.insert_drive_file_outlined, const Color(0xFF9E9E9E));
    }
  }

  Widget _toolbarDivider() {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: Colors.white24,
    );
  }

  Widget _topBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: const BoxDecoration(
        color: Color(0xFF2D2D30),
        border: Border(bottom: BorderSide(color: Color(0xFF3C3C3C), width: 1)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Grup 1: Navigasi & Folder
            IconButton(
              icon: const Icon(Icons.view_sidebar_outlined),
              tooltip: 'Explorer',
              color: showExplorer ? const Color(0xFF007ACC) : Colors.white70,
              onPressed: () => setState(() => showExplorer = !showExplorer),
            ),
            IconButton(
              icon: const Icon(Icons.folder_open),
              tooltip: 'Buka Folder',
              onPressed: _pickFolder,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.history),
              tooltip: 'Recent Folders',
              onSelected: _openFolder,
              itemBuilder: (_) => recentFolders.isEmpty
                  ? [
                      const PopupMenuItem(
                        enabled: false,
                        child: Text('Belum ada riwayat'),
                      )
                    ]
                  : recentFolders
                      .map((f) => PopupMenuItem(
                            value: f,
                            child: Text(p.basename(f)),
                          ))
                      .toList(),
            ),
            _toolbarDivider(),
            // Grup 2: File & Tab
            IconButton(
              icon: const Icon(Icons.save_outlined),
              tooltip: 'Save',
              onPressed: activeTabIndex != null
                  ? () => _saveTab(activeTabIndex!)
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.save_as_outlined),
              tooltip: 'Save All',
              onPressed: _saveAll,
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: 'Share File Aktif',
              onPressed: activeTab != null
                  ? () => _shareFile(activeTab!.path)
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Close Tab',
              onPressed: activeTabIndex != null
                  ? () => _closeTab(activeTabIndex!)
                  : null,
            ),
            _toolbarDivider(),
            // Grup 3: Pencarian & Pengaturan
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Find / Replace',
              color: showFind ? const Color(0xFF007ACC) : Colors.white70,
              onPressed: () => setState(() => showFind = !showFind),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Settings',
              onPressed: _showSettingsDialog,
            ),
            _toolbarDivider(),
            const SizedBox(width: 4),
            Text(
              statusMsg,
              style: const TextStyle(fontSize: 12, color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar() {
    Widget modBtn(String label, bool active, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                active ? const Color(0xFF007ACC) : const Color(0xFF333337),
            foregroundColor: Colors.white,
            minimumSize: const Size(44, 36),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 11)),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: const BoxDecoration(
        color: Color(0xFF252526),
        border: Border(top: BorderSide(color: Color(0xFF3C3C3C), width: 1)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Grup 1: Mode Baca & Shift
            IconButton(
              icon: Icon(keyboardLocked ? Icons.lock : Icons.lock_open),
              color: keyboardLocked ? const Color(0xFF007ACC) : Colors.white70,
              tooltip: 'Kunci Keyboard (Mode Baca)',
              onPressed: () {
                setState(() => keyboardLocked = !keyboardLocked);
                if (keyboardLocked) FocusScope.of(context).unfocus();
              },
            ),
            modBtn('Shift', shiftActive,
                () => setState(() => shiftActive = !shiftActive)),
            _toolbarDivider(),
            // Grup 2: Riwayat Edit
            IconButton(icon: const Icon(Icons.undo), onPressed: _undo),
            IconButton(icon: const Icon(Icons.redo), onPressed: _redo),
            _toolbarDivider(),
            // Grup 3: Clipboard & Seleksi
            IconButton(
              icon: const Icon(Icons.content_copy),
              onPressed: () {
                final tab = activeTab;
                if (tab == null) return;
                final sel = tab.controller.selection;
                if (sel.isValid && !sel.isCollapsed) {
                  Clipboard.setData(
                    ClipboardData(text: sel.textInside(tab.controller.text)),
                  );
                  setState(() => statusMsg = 'Disalin');
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.content_paste),
              onPressed: () async {
                final data = await Clipboard.getData(Clipboard.kTextPlain);
                if (data?.text != null) _insertText(data!.text!);
              },
            ),
            IconButton(
              icon: const Icon(Icons.select_all),
              onPressed: () {
                final tab = activeTab;
                if (tab == null) return;
                tab.controller.selection = TextSelection(
                  baseOffset: 0,
                  extentOffset: tab.controller.text.length,
                );
              },
            ),
            _toolbarDivider(),
            // Grup 4: Indentasi
            IconButton(
              icon: const Icon(Icons.keyboard_tab),
              tooltip: 'Tab',
              onPressed: () => _insertText('    '),
            ),
            _toolbarDivider(),
            // Grup 5: Arah Kursor
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_left),
              tooltip: 'Kiri',
              onPressed: () => _moveCursor('left'),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_down),
              tooltip: 'Bawah',
              onPressed: () => _moveCursor('down'),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_up),
              tooltip: 'Atas',
              onPressed: () => _moveCursor('up'),
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_right),
              tooltip: 'Kanan',
              onPressed: () => _moveCursor('right'),
            ),
          ],
        ),
      ),
    );
  }

  List<FileSystemEntity> _listDirSorted(String dirPath) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) return [];
    try {
      final list = dir.listSync(followLinks: false).where((e) {
        final name = p.basename(e.path);
        return !name.startsWith('.') && name != 'target' && name != 'node_modules';
      }).toList();
      list.sort((a, b) {
        final aDir = a is Directory;
        final bDir = b is Directory;
        if (aDir != bDir) return aDir ? -1 : 1;
        final na = p.basename(a.path).toLowerCase();
        final nb = p.basename(b.path).toLowerCase();
        switch (sortMode) {
          case SortMode.nameAsc:
            return na.compareTo(nb);
          case SortMode.nameDesc:
            return nb.compareTo(na);
          case SortMode.ext:
            final cmp = p.extension(na).compareTo(p.extension(nb));
            return cmp != 0 ? cmp : na.compareTo(nb);
        }
      });
      return list;
    } catch (_) {
      return [];
    }
  }

  List<Widget> _buildTreeNodes(List<FileSystemEntity> entries, int depth, String query) {
    final widgets = <Widget>[];
    for (final e in entries) {
      final name = p.basename(e.path);
      final lower = name.toLowerCase();
      final isDir = e is Directory;

      if (!isDir) {
        if (hideUid && lower.endsWith('.uid')) continue;
        if (query.isNotEmpty && !lower.contains(query)) continue;
        final isActive = activeTab?.path == e.path;
        final (fileIcon, fileColor) = _getFileStyle(name);
        widgets.add(
          InkWell(
            onTap: () => _openFile(e.path),
            onLongPress: () => _showEntryMenu(e),
            child: Container(
              color: isActive ? const Color(0xFF094771) : Colors.transparent,
              padding: EdgeInsets.only(left: 10.0 + depth * 14.0 + 18.0, right: 6, top: 6, bottom: 6),
              child: Row(
                children: [
                  Icon(fileIcon, size: 16, color: fileColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: isActive ? Colors.white : fileColor.withOpacity(0.92),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        final children = _listDirSorted(e.path);
        final childWidgets = (expandedFolders.contains(e.path) || query.isNotEmpty)
            ? _buildTreeNodes(children, depth + 1, query)
            : <Widget>[];
        if (query.isNotEmpty && !lower.contains(query) && childWidgets.isEmpty) continue;
        final isOpen = expandedFolders.contains(e.path) || (query.isNotEmpty && childWidgets.isNotEmpty);

        widgets.add(
          InkWell(
            onTap: () {
              setState(() {
                if (expandedFolders.contains(e.path)) {
                  expandedFolders.remove(e.path);
                } else {
                  expandedFolders.add(e.path);
                }
              });
            },
            onLongPress: () => _showEntryMenu(e),
            child: Padding(
              padding: EdgeInsets.only(left: 4.0 + depth * 14.0, right: 6, top: 6, bottom: 6),
              child: Row(
                children: [
                  Icon(
                    isOpen ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
                    size: 16,
                    color: Colors.white60,
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    isOpen ? Icons.folder_open : Icons.folder,
                    size: 16,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        if (isOpen) {
          widgets.addAll(childWidgets);
        }
      }
    }
    return widgets;
  }

  Widget _explorerPanel() {
    final q = explorerSearchCtrl.text.trim().toLowerCase();
    final treeWidgets = _buildTreeNodes(folderEntries, 0, q);

    return Container(
      width: 240,
      color: const Color(0xFF252526),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  currentFolder != null
                      ? p.basename(currentFolder!).toUpperCase()
                      : 'EXPLORER',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ),
              if (currentFolder != null) ...[
                IconButton(
                  icon: const Icon(Icons.note_add_outlined, size: 17),
                  tooltip: 'File Baru',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: () =>
                      _createNewEntry(currentFolder!, isFolder: false),
                ),
                IconButton(
                  icon: const Icon(Icons.create_new_folder_outlined, size: 17),
                  tooltip: 'Folder Baru',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: () =>
                      _createNewEntry(currentFolder!, isFolder: true),
                ),
                if (clipboardFilePath != null)
                  IconButton(
                    icon: const Icon(Icons.content_paste, size: 17),
                    tooltip: 'Paste ke Root',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    onPressed: () => _pasteInto(currentFolder!),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 30,
            child: TextField(
              controller: explorerSearchCtrl,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                hintText: 'Cari file...',
                hintStyle: TextStyle(fontSize: 12),
                isDense: true,
                filled: true,
                fillColor: Color(0xFF3C3C3C),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    sortMode = SortMode.values[
                        (sortMode.index + 1) % SortMode.values.length];
                  });
                  _refreshTree();
                },
                child: Text('Sort: ${sortMode.name}'),
              ),
              Checkbox(
                value: hideUid,
                onChanged: (v) => setState(() => hideUid = v ?? false),
              ),
              const Text('.uid', style: TextStyle(fontSize: 11)),
            ],
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              children: treeWidgets,
            ),
          ),
        ],
      ),
    );
  }

  Widget _findReplaceBar() {
    final tab = activeTab;
    final matches = tab != null
        ? _findMatches(tab.controller.text, findCtrl.text)
        : <TextRange>[];
    final countText = matches.isEmpty
        ? '0/0'
        : '${(currentMatchIdx % matches.length) + 1}/${matches.length}';

    Widget miniIconBtn({
      required IconData icon,
      required String tooltip,
      required VoidCallback onPressed,
      double size = 16,
    }) {
      return SizedBox(
        width: 28,
        height: 28,
        child: IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: Icon(icon, size: size, color: Colors.white70),
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      );
    }

    Widget miniTextBtn(String label, VoidCallback onPressed) {
      return SizedBox(
        height: 28,
        child: TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onPressed,
          child: Text(label, style: const TextStyle(fontSize: 11)),
        ),
      );
    }

    const double rightActionWidth = 116;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: const BoxDecoration(
        color: Color(0xFF252526),
        border: Border(bottom: BorderSide(color: Color(0xFF3C3C3C), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              miniIconBtn(
                icon: showReplace ? Icons.expand_more : Icons.chevron_right,
                tooltip: 'Toggle Replace',
                size: 18,
                onPressed: () => setState(() => showReplace = !showReplace),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: TextField(
                  controller: findCtrl,
                  minLines: 1,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 12),
                  onChanged: (_) => setState(() => currentMatchIdx = 0),
                  decoration: const InputDecoration(
                    hintText: 'Find...',
                    isDense: true,
                    filled: true,
                    fillColor: Color(0xFF3C3C3C),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    border: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                ),
              ),
              miniIconBtn(
                icon: Icons.content_paste,
                tooltip: 'Paste ke Find',
                onPressed: () async {
                  final data = await Clipboard.getData(Clipboard.kTextPlain);
                  if (data?.text != null && data!.text!.isNotEmpty) {
                    setState(() {
                      findCtrl.text = data.text!;
                      currentMatchIdx = 0;
                    });
                  }
                },
              ),
              SizedBox(
                width: rightActionWidth,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      countText,
                      style:
                          const TextStyle(fontSize: 11, color: Colors.white60),
                    ),
                    const SizedBox(width: 2),
                    miniIconBtn(
                      icon: Icons.arrow_upward,
                      tooltip: 'Prev',
                      onPressed: () => _jumpToMatch(-1),
                    ),
                    miniIconBtn(
                      icon: Icons.arrow_downward,
                      tooltip: 'Next',
                      onPressed: () => _jumpToMatch(1),
                    ),
                    miniIconBtn(
                      icon: Icons.close,
                      tooltip: 'Tutup & Kosongkan Find',
                      onPressed: () {
                        setState(() {
                          findCtrl.clear();
                          currentMatchIdx = 0;
                          showFind = false;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showReplace) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const SizedBox(width: 32),
                Expanded(
                  child: TextField(
                    controller: replaceCtrl,
                    minLines: 1,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      hintText: 'Replace...',
                      isDense: true,
                      filled: true,
                      fillColor: Color(0xFF3C3C3C),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      border: OutlineInputBorder(borderSide: BorderSide.none),
                    ),
                  ),
                ),
                miniIconBtn(
                  icon: Icons.content_paste,
                  tooltip: 'Paste ke Replace',
                  onPressed: () async {
                    final data = await Clipboard.getData(Clipboard.kTextPlain);
                    if (data?.text != null && data!.text!.isNotEmpty) {
                      setState(() {
                        replaceCtrl.text = data.text!;
                      });
                    }
                  },
                ),
                SizedBox(
                  width: rightActionWidth,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      miniTextBtn('Replace', () {
                        if (tab == null || matches.isEmpty) return;
                        _pushUndo(tab, tab.controller.text);
                        final m = matches[currentMatchIdx % matches.length];
                        setState(() {
                          tab.controller.text = tab.controller.text
                              .replaceRange(m.start, m.end, replaceCtrl.text);
                          tab.isDirty = true;
                          statusMsg = '1 teks diganti';
                        });
                      }),
                      miniTextBtn('All', () {
                        if (tab == null || findCtrl.text.isEmpty) return;
                        _pushUndo(tab, tab.controller.text);
                        final count = matches.length;
                        setState(() {
                          tab.controller.text = tab.controller.text
                              .replaceAll(findCtrl.text, replaceCtrl.text);
                          if (count > 0) tab.isDirty = true;
                          statusMsg = '$count teks diganti';
                        });
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _editorArea() {
    final tab = activeTab;
    if (tab == null) {
      return const Center(
        child: Text(
          'Klik ikon Folder atau History di atas untuk mulai mengedit.',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    final isMobile = MediaQuery.of(context).size.width < 700;

    final lineCount = '\n'.allMatches(tab.controller.text).length + 1;
    final lineNumbers = List.generate(lineCount, (i) => '${i + 1}').join('\n');

    final exactLineHeight = _measureLineHeight();
    final gutterWidth =
        (lineCount.toString().length * 9.0 + 18.0).clamp(38.0, 72.0);
    final lines = tab.controller.text.split('\n');

    return LayoutBuilder(
      builder: (context, constraints) {
        // Lebar area teks aktual (lebar layar dikurangi gutter & padding kiri-kanan 12+12)
        final textAreaWidth =
            (constraints.maxWidth - gutterWidth - 24.0).clamp(50.0, 10000.0);

        final lineHeightStyle = TextStyle(
          fontFamily: 'monospace',
          fontSize: editorFontSize,
          height: 1.45,
        );

        // Hitung tinggi tiap baris logis (1 baris biasa atau lebih jika ter-wrap)
        final lineHeights = List<double>.generate(lines.length, (i) {
          if (!wordWrap || lines[i].isEmpty) return exactLineHeight;
          final tp = TextPainter(
            text: TextSpan(text: lines[i], style: lineHeightStyle),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.of(context).textScaler,
          )..layout(maxWidth: textAreaWidth);
          final visualLines = tp.computeLineMetrics().length;
          return (visualLines < 1 ? 1 : visualLines) * exactLineHeight;
        });

        // Cari indeks baris logis dari posisi sentuh Y (presisi baik saat Wrap ON maupun OFF)
        int logicalLineFromDy(double dy) {
          double y = dy - 12.0; // sesuai padding top: 12 di lineGutter
          if (y <= 0) return 0;
          double acc = 0;
          for (int i = 0; i < lineHeights.length; i++) {
            acc += lineHeights[i];
            if (y < acc) return i;
          }
          return lineHeights.length - 1;
        }

        final lineGutter = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            final line = logicalLineFromDy(details.localPosition.dy);
            _selectLineRange(line, line);
            editorFocus.requestFocus();
          },
          onVerticalDragStart: (details) {
            final line = logicalLineFromDy(details.localPosition.dy);
            dragStartLine = line;
            _selectLineRange(line, line);
          },
          onVerticalDragUpdate: (details) {
            if (dragStartLine == null) return;
            final line = logicalLineFromDy(details.localPosition.dy);
            _selectLineRange(dragStartLine!, line);
          },
          onVerticalDragEnd: (_) {
            dragStartLine = null;
            editorFocus.requestFocus();
          },
          onVerticalDragCancel: () {
            dragStartLine = null;
          },
          child: Container(
            width: gutterWidth,
            padding:
                const EdgeInsets.only(top: 12, bottom: 12, right: 8, left: 6),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              border: Border(
                  right: BorderSide(color: Color(0xFF2D2D30), width: 1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(lines.length, (i) {
                return SizedBox(
                  height: lineHeights[i],
                  child: Align(
                    alignment: Alignment.topRight,
                    child: SizedBox(
                      height: exactLineHeight,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: editorFontSize,
                            height: 1.45,
                            color: const Color(0xFF858585),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        );

        final textField = TextField(
          controller: tab.controller,
          focusNode: editorFocus,
          readOnly: keyboardLocked,
          showCursor: true,
          maxLines: null,
          expands: false,
          keyboardType: TextInputType.multiline,
          onTap: () {
            if (isMobile && showExplorer) {
              setState(() => showExplorer = false);
            }
          },
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: editorFontSize,
            height: 1.45,
            color: const Color(0xFFD4D4D4),
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            contentPadding: EdgeInsets.all(12),
          ),
          onChanged: (val) {
            setState(() {
              tab.isDirty = val != tab.lastSavedText;
            });
          },
        );

        return Scrollbar(
          controller: verticalScroll,
          interactive: true,
          child: SingleChildScrollView(
            controller: verticalScroll,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                lineGutter,
                Expanded(
                  child: wordWrap
                      ? textField
                      : SingleChildScrollView(
                          controller: horizontalScroll,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(width: 1400, child: textField),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            Expanded(
              child: Row(
                children: [
                  if (showExplorer) _explorerPanel(),
                  Expanded(
                    child: Column(
                      children: [
                        if (tabs.isNotEmpty)
                          Container(
                            height: 38,
                            color: const Color(0xFF252526),
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: tabs.length,
                              itemBuilder: (_, i) {
                                final t = tabs[i];
                                final selected = i == activeTabIndex;
                                final (tabIcon, tabColor) = _getFileStyle(t.name);
                                return Container(
                                  color: selected
                                      ? const Color(0xFF1E1E1E)
                                      : const Color(0xFF2D2D30),
                                  padding: const EdgeInsets.only(left: 10),
                                  child: Row(
                                    children: [
                                      Icon(tabIcon, size: 14, color: tabColor),
                                      const SizedBox(width: 5),
                                      GestureDetector(
                                        onTap: () =>
                                            setState(() => activeTabIndex = i),
                                        child: Text(
                                          '${t.name}${t.isDirty ? ' *' : ''}',
                                          style: TextStyle(
                                            color: selected
                                                ? Colors.white
                                                : Colors.white60,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.close, size: 14),
                                        onPressed: () => _closeTab(i),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        if (showFind) _findReplaceBar(),
                        Expanded(child: _editorArea()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _bottomBar(),
          ],
        ),
      ),
    );
  }
}

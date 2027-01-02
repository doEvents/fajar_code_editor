import 'dart:io';
import 'dart:math' as math;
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
  // 'off', 'left', 'right'
  String oneHandMode = 'off';
  Offset? fabPos;
  bool fabMenuOpen = false;
  double innerRingAngle = 0.0;
  double outerRingAngle = 0.0;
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
      oneHandMode = prefs.getString('one_hand_mode') ?? 'off';
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('recent_folders', recentFolders);
    await prefs.setDouble('font_size', editorFontSize);
    await prefs.setBool('word_wrap', wordWrap);
    await prefs.setString('one_hand_mode', oneHandMode);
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

  void _scrollToMatchIndex(int matchStartOffset) {
    final tab = activeTab;
    if (tab == null || !verticalScroll.hasClients) return;

    final exactLineHeight = _measureLineHeight();
    final textBefore = tab.controller.text.substring(0, matchStartOffset);
    final lineIndex = '\n'.allMatches(textBefore).length;

    double yOffset = 12.0; // sesuai padding top: 12
    if (!wordWrap) {
      yOffset += lineIndex * exactLineHeight;
    } else {
      final lines = tab.controller.text.split('\n');
      final gutterWidth =
          (lines.length.toString().length * 9.0 + 18.0).clamp(38.0, 72.0);
      final screenW = MediaQuery.of(context).size.width -
          (showExplorer ? 240.0 : 0.0);
      final textAreaWidth =
          (screenW - gutterWidth - 24.0).clamp(50.0, 10000.0);
      final style = TextStyle(
        fontFamily: 'monospace',
        fontSize: editorFontSize,
        height: 1.45,
      );
      for (int i = 0; i < lineIndex && i < lines.length; i++) {
        if (lines[i].isEmpty) {
          yOffset += exactLineHeight;
        } else {
          final tp = TextPainter(
            text: TextSpan(text: lines[i], style: style),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.of(context).textScaler,
          )..layout(maxWidth: textAreaWidth);
          final vLines = tp.computeLineMetrics().length;
          yOffset += (vLines < 1 ? 1 : vLines) * exactLineHeight;
        }
      }
    }

    // Tempatkan tepat di tengah area pandang (viewport)
    final viewportHeight = verticalScroll.position.viewportDimension;
    final targetOffset =
        yOffset - (viewportHeight / 2) + (exactLineHeight / 2);

    verticalScroll.animateTo(
      targetOffset.clamp(0.0, verticalScroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  void _jumpToMatch(int delta, {bool resetToFirst = false}) {
    final tab = activeTab;
    if (tab == null) return;
    final matches = _findMatches(tab.controller.text, findCtrl.text);
    if (matches.isEmpty) return;
    setState(() {
      if (resetToFirst) {
        currentMatchIdx = 0;
      } else {
        currentMatchIdx = (currentMatchIdx + delta) % matches.length;
        if (currentMatchIdx < 0) currentMatchIdx += matches.length;
      }
      final m = matches[currentMatchIdx];
      tab.controller.selection =
          TextSelection(baseOffset: m.start, extentOffset: m.end);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToMatchIndex(matches[currentMatchIdx].start);
    });
  }

  static const String _geminiPatchPrompt = '''
Berikan semua perubahan kode dalam SATU blok teks menggunakan format delimiter berikut (tanpa tambahan teks di dalam blok FIND/REPLACE, dan pastikan teks FIND persis sama dengan kode asli termasuk spasi/indentasi):

<<<FIND>>>
(potongan kode lama yang ingin diganti)
<<<REPLACE>>>
(potongan kode baru penggantinya)
<<<END>>>

Jika ada lebih dari satu perubahan, ulangi blok <<<FIND>>> ... <<<REPLACE>>> ... <<<END>>> secara berurutan.
''';

  Future<void> _copyGeminiPatchPrompt() async {
    await Clipboard.setData(const ClipboardData(text: _geminiPatchPrompt));
    if (!mounted) return;
    setState(() => statusMsg = 'Prompt Gemini disalin!');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Prompt format patch disalin. Tinggal paste ke Gemini!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _applyPatchFromClipboard() async {
    final tab = activeTab;
    if (tab == null) {
      setState(() => statusMsg = 'Buka file dulu sebelum Apply Patch');
      return;
    }

    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text ?? '';
    if (raw.isEmpty || !raw.contains('<<<FIND>>>')) {
      setState(() => statusMsg = 'Clipboard tidak berisi format <<<FIND>>>');
      return;
    }

    final regex = RegExp(
      r'<<<FIND>>>\r?\n([\s\S]*?)\r?\n<<<REPLACE>>>\r?\n([\s\S]*?)\r?\n<<<END>>>',
    );
    final matches = regex.allMatches(raw).toList();
    if (matches.isEmpty) {
      setState(() => statusMsg = 'Format patch tidak lengkap / salah');
      return;
    }

    String updated = tab.controller.text;
    int applied = 0;
    int failed = 0;

    for (final m in matches) {
      final findText = m.group(1) ?? '';
      final replaceText = m.group(2) ?? '';
      if (findText.isEmpty) continue;

      if (updated.contains(findText)) {
        updated = updated.replaceFirst(findText, replaceText);
        applied++;
      } else {
        // Coba samakan newline CRLF <-> LF jika gagal cocok
        final normFind = findText.replaceAll('\r\n', '\n');
        final normUpdated = updated.replaceAll('\r\n', '\n');
        if (normUpdated.contains(normFind)) {
          updated = normUpdated.replaceFirst(
            normFind,
            replaceText.replaceAll('\r\n', '\n'),
          );
          applied++;
        } else {
          failed++;
        }
      }
    }

    if (applied > 0) {
      _pushUndo(tab, tab.controller.text);
      setState(() {
        tab.controller.text = updated;
        tab.isDirty = updated != tab.lastSavedText;
        statusMsg = 'Patch: $applied ok${failed > 0 ? ', $failed gagal' : ''}';
      });
    } else {
      setState(() => statusMsg = 'Patch gagal: 0/$failed cocok');
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          applied > 0
              ? 'Berhasil menerapkan $applied/${matches.length} patch'
                  '${failed > 0 ? ' ($failed tidak ditemukan)' : ''}.'
              : 'Tidak ada blok <<<FIND>>> yang cocok dengan file aktif.',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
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
              const Divider(height: 16, color: Colors.white24),
              Row(
                children: [
                  const Text('Mode 1 Tangan:', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: oneHandMode,
                      items: const [
                        DropdownMenuItem(value: 'off', child: Text('Normal (Atas)')),
                        DropdownMenuItem(value: 'right', child: Text('Tangan Kanan (Bawah Kanan)')),
                        DropdownMenuItem(value: 'left', child: Text('Tangan Kiri (Bawah Kiri)')),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setDlgState(() => oneHandMode = v);
                        setState(() => oneHandMode = v);
                        _savePrefs();
                      },
                    ),
                  ),
                ],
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

    Widget _compactIconBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    Color? color,
    double size = 18,
  }) {
    return SizedBox(
      width: 32,
      height: 30,
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        icon: Icon(icon, size: size, color: color ?? Colors.white70),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  void _cycleOneHandMode() {
    setState(() {
      if (oneHandMode == 'off') {
        oneHandMode = 'right';
        fabMenuOpen = false;
        statusMsg = 'Mode 1 Tangan: Floating Aktif';
      } else {
        oneHandMode = 'off';
        fabMenuOpen = false;
        statusMsg = 'Mode Normal (Atas)';
      }
    });
    _savePrefs();
  }

  Widget _buildFloatingRadialMenu(BoxConstraints constraints) {
    const double fabSize = 52;
    const double itemSize = 38;
    const double innerRadius = 70;
    const double outerRadius = 122;

    final maxX = (constraints.maxWidth - fabSize).clamp(0.0, 10000.0);
    final maxY = (constraints.maxHeight - fabSize).clamp(0.0, 10000.0);

    // Posisi awal di kanan bawah
    final pos = fabPos ?? Offset(maxX - 16, maxY - 24);
    final centerX = pos.dx + fabSize / 2;
    final centerY = pos.dy + fabSize / 2;
    final center = Offset(centerX, centerY);

    // Lingkaran DALAM = mewakili Toolbar Atas
    final innerItems = [
      (Icons.view_sidebar_outlined, 'Explorer',
          () => setState(() => showExplorer = !showExplorer)),
      (Icons.folder_open, 'Buka Folder', _pickFolder),
      (Icons.save_outlined, 'Save', () {
        if (activeTabIndex != null) _saveTab(activeTabIndex!);
      }),
      (Icons.save_as_outlined, 'Save All', _saveAll),
      (Icons.close, 'Close Tab', () {
        if (activeTabIndex != null) _closeTab(activeTabIndex!);
      }),
      (Icons.search, 'Find', () => setState(() => showFind = !showFind)),
      (Icons.auto_awesome_outlined, 'Copy Prompt Gemini',
          _copyGeminiPatchPrompt),
      (Icons.playlist_add_check_rounded, 'Apply Patch',
          _applyPatchFromClipboard),
      (Icons.settings_outlined, 'Settings', _showSettingsDialog),
      (Icons.close_fullscreen, 'Mode Normal', _cycleOneHandMode),
    ];

    // Lingkaran LUAR = mewakili Toolbar Bawah
    final outerItems = [
      (keyboardLocked ? Icons.lock : Icons.lock_open, 'Kunci Keyboard', () {
        setState(() => keyboardLocked = !keyboardLocked);
        if (keyboardLocked) FocusScope.of(context).unfocus();
      }),
      (Icons.undo, 'Undo', _undo),
      (Icons.redo, 'Redo', _redo),
      (Icons.content_copy, 'Copy', () {
        final tab = activeTab;
        if (tab == null) return;
        final sel = tab.controller.selection;
        if (sel.isValid && !sel.isCollapsed) {
          Clipboard.setData(
              ClipboardData(text: sel.textInside(tab.controller.text)));
          setState(() => statusMsg = 'Disalin');
        }
      }),
      (Icons.content_paste, 'Paste', () async {
        final data = await Clipboard.getData(Clipboard.kTextPlain);
        if (data?.text != null) _insertText(data!.text!);
      }),
      (Icons.select_all, 'Select All', () {
        final tab = activeTab;
        if (tab == null) return;
        tab.controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: tab.controller.text.length,
        );
      }),
      (Icons.keyboard_tab, 'Tab', () => _insertText('    ')),
      (Icons.keyboard_arrow_left, 'Kiri', () => _moveCursor('left')),
      (Icons.keyboard_arrow_down, 'Bawah', () => _moveCursor('down')),
      (Icons.keyboard_arrow_up, 'Atas', () => _moveCursor('up')),
      (Icons.keyboard_arrow_right, 'Kanan', () => _moveCursor('right')),
    ];

    void onRotatePan(DragUpdateDetails details, bool isInner) {
      final p1 = details.localPosition - details.delta - center;
      final p2 = details.localPosition - center;
      final a1 = math.atan2(p1.dy, p1.dx);
      final a2 = math.atan2(p2.dy, p2.dx);
      final delta = a2 - a1;
      setState(() {
        if (isInner) {
          innerRingAngle += delta;
        } else {
          outerRingAngle += delta;
        }
      });
    }

    Widget buildRingTrack(double radius, Color borderColor, Color fillColor) {
      return Positioned(
        left: centerX - radius,
        top: centerY - radius,
        child: IgnorePointer(
          child: Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fillColor,
              border: Border.all(color: borderColor, width: 1.5),
            ),
          ),
        ),
      );
    }

    Widget buildRingItem({
      required IconData icon,
      required String tooltip,
      required VoidCallback onTap,
      required double x,
      required double y,
      required Color bgColor,
      required Color borderColor,
      required bool isInner,
    }) {
      return Positioned(
        left: x - itemSize / 2,
        top: y - itemSize / 2,
        child: GestureDetector(
          onPanUpdate: (d) {
            final pLocal = Offset(x, y) + d.localPosition - Offset(itemSize / 2, itemSize / 2);
            final p1 = pLocal - d.delta - center;
            final p2 = pLocal - center;
            final delta = math.atan2(p2.dy, p2.dx) - math.atan2(p1.dy, p1.dx);
            setState(() {
              if (isInner) {
                innerRingAngle += delta;
              } else {
                outerRingAngle += delta;
              }
            });
          },
          child: Material(
            color: bgColor,
            shape: CircleBorder(
              side: BorderSide(color: borderColor, width: 1.4),
            ),
            elevation: 4,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                setState(() => fabMenuOpen = false);
                onTap();
              },
              child: Tooltip(
                message: tooltip,
                child: SizedBox(
                  width: itemSize,
                  height: itemSize,
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final children = <Widget>[];

    if (fabMenuOpen) {
      // Area sentuh latar belakang untuk menutup menu & memutar cincin dengan geser
      children.add(
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => setState(() => fabMenuOpen = false),
            onPanUpdate: (details) {
              final dist = (details.localPosition - center).distance;
              if (dist >= 40 && dist < 96) {
                onRotatePan(details, true); // putar lingkaran dalam
              } else if (dist >= 96 && dist <= 165) {
                onRotatePan(details, false); // putar lingkaran luar
              }
            },
            child: Container(color: Colors.black38),
          ),
        ),
      );

      // Jalur cincin solid tanpa gradien agar 2 toolbar terlihat jelas terpisah
      children.add(buildRingTrack(
        outerRadius,
        const Color(0xFF5A5A5E),
        const Color(0x331E1E1E),
      ));
      children.add(buildRingTrack(
        innerRadius,
        const Color(0xFF007ACC),
        const Color(0x44003A63),
      ));

      // Garis pembatas radial di sebelah kiri (sebelum) ikon urutan pertama (i == 0)
      Widget buildStartDivider({
        required double radius,
        required double itemCount,
        required double ringAngle,
        required Color color,
      }) {
        // Sudut tengah antara ikon terakhir (itemCount - 1) dan ikon pertama (0)
        final halfStep = math.pi / itemCount;
        final dividerAngle = ringAngle - halfStep;
        final dx = centerX + radius * math.cos(dividerAngle);
        final dy = centerY + radius * math.sin(dividerAngle);
        const double lineLength = 34;
        const double lineThickness = 2.5;

        return Positioned(
          left: dx - lineLength / 2,
          top: dy - lineThickness / 2,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: dividerAngle,
              child: Container(
                width: lineLength,
                height: lineThickness,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      children.add(buildStartDivider(
        radius: innerRadius,
        itemCount: innerItems.length.toDouble(),
        ringAngle: innerRingAngle,
        color: const Color(0xFF4FC3F7),
      ));
      children.add(buildStartDivider(
        radius: outerRadius,
        itemCount: outerItems.length.toDouble(),
        ringAngle: outerRingAngle,
        color: const Color(0xFFFFCA28),
      ));

      // Lingkaran Dalam (Toolbar Atas)
      for (int i = 0; i < innerItems.length; i++) {
        final angle = (2 * math.pi * i / innerItems.length) + innerRingAngle;
        final item = innerItems[i];
        children.add(
          buildRingItem(
            icon: item.$1,
            tooltip: item.$2,
            onTap: item.$3,
            x: centerX + innerRadius * math.cos(angle),
            y: centerY + innerRadius * math.sin(angle),
            bgColor: const Color(0xFF0E4F7D),
            borderColor: const Color(0xFF3DA2E8),
            isInner: true,
          ),
        );
      }

      // Lingkaran Luar (Toolbar Bawah)
      for (int i = 0; i < outerItems.length; i++) {
        final angle = (2 * math.pi * i / outerItems.length) + outerRingAngle;
        final item = outerItems[i];
        children.add(
          buildRingItem(
            icon: item.$1,
            tooltip: item.$2,
            onTap: item.$3,
            x: centerX + outerRadius * math.cos(angle),
            y: centerY + outerRadius * math.sin(angle),
            bgColor: const Color(0xFF2D2D30),
            borderColor: const Color(0xFF8A8A8E),
            isInner: false,
          ),
        );
      }
    }

    // Kotak Find/Replace mengambang dekat tombol lingkaran saat Mode 1 Tangan aktif
    if (showFind) {
      const double panelMargin = 8;
      final double panelWidth =
          (constraints.maxWidth - panelMargin * 2).clamp(240.0, 380.0);
      final double estimatedPanelHeight = showReplace ? 96.0 : 52.0;

      // Sejajarkan secara horizontal dengan tombol lingkaran (tetap di dalam layar)
      final double panelLeft = (centerX - panelWidth / 2)
          .clamp(panelMargin, constraints.maxWidth - panelWidth - panelMargin);

      // Taruh di atas tombol lingkaran; jika ruang atas sempit, pindah ke bawahnya
      final double gapAbove = fabMenuOpen ? outerRadius + 16 : fabSize / 2 + 10;
      double panelTop = centerY - gapAbove - estimatedPanelHeight;
      if (panelTop < panelMargin) {
        panelTop = (centerY + gapAbove).clamp(
          panelMargin,
          constraints.maxHeight - estimatedPanelHeight - panelMargin,
        );
      }

      children.add(
        Positioned(
          left: panelLeft,
          top: panelTop,
          width: panelWidth,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xFF252526),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF007ACC),
                    width: 1.2,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _findReplaceBar(),
              ),
            ),
          ),
        ),
      );
    }

    // Tombol utama lingkaran yang bisa di-drag & drop bebas
    children.add(
      Positioned(
        left: pos.dx.clamp(0.0, maxX),
        top: pos.dy.clamp(0.0, maxY),
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              final cur = fabPos ?? pos;
              fabPos = Offset(
                (cur.dx + details.delta.dx).clamp(0.0, maxX),
                (cur.dy + details.delta.dy).clamp(0.0, maxY),
              );
            });
          },
          onTap: () => setState(() => fabMenuOpen = !fabMenuOpen),
          child: Container(
            width: fabSize,
            height: fabSize,
            decoration: BoxDecoration(
              color: fabMenuOpen
                  ? const Color(0xFFE53935)
                  : const Color(0xFF007ACC),
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
              border: Border.all(color: Colors.white24, width: 1.5),
            ),
            child: Icon(
              fabMenuOpen ? Icons.close : Icons.apps_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      ),
    );

    return Stack(children: children);
  }

  Widget _topBar() {
    final isOneHandRight = oneHandMode == 'right';
    return Container(
      width: double.infinity,
      alignment: isOneHandRight ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: const BoxDecoration(
        color: Color(0xFF2D2D30),
        border: Border(bottom: BorderSide(color: Color(0xFF3C3C3C), width: 1)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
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
              icon: const Icon(Icons.close),
              tooltip: 'Close Tab',
              onPressed: activeTabIndex != null
                  ? () => _closeTab(activeTabIndex!)
                  : null,
            ),
            _toolbarDivider(),
            // Grup 3: Pencarian, Mode 1 Tangan & Pengaturan
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Find / Replace',
              color: showFind ? const Color(0xFF007ACC) : Colors.white70,
              onPressed: () => setState(() => showFind = !showFind),
            ),
            IconButton(
              icon: const Icon(Icons.auto_awesome_outlined),
              tooltip: 'Copy Prompt Patch untuk Gemini',
              color: const Color(0xFF4FC3F7),
              onPressed: _copyGeminiPatchPrompt,
            ),
            IconButton(
              icon: const Icon(Icons.playlist_add_check_rounded),
              tooltip: 'Apply Patch (<<<FIND>>>) dari Clipboard',
              color: const Color(0xFF81C784),
              onPressed: _applyPatchFromClipboard,
            ),
            IconButton(
              icon: Icon(
                oneHandMode == 'right'
                    ? Icons.align_horizontal_right
                    : oneHandMode == 'left'
                        ? Icons.align_horizontal_left
                        : Icons.pan_tool_alt_outlined,
              ),
              tooltip: 'Mode 1 Tangan (Off / Kanan / Kiri)',
              color: oneHandMode != 'off'
                  ? const Color(0xFF007ACC)
                  : Colors.white70,
              onPressed: _cycleOneHandMode,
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
    final isOneHandRight = oneHandMode == 'right';
    Widget modBtn(String label, bool active, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                active ? const Color(0xFF007ACC) : const Color(0xFF333337),
            foregroundColor: Colors.white,
            minimumSize: const Size(38, 26),
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          onPressed: onTap,
          child: Text(label, style: const TextStyle(fontSize: 10)),
        ),
      );
    }

    return Container(
      width: double.infinity,
      alignment: isOneHandRight ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: Color(0xFF252526),
        border: Border(
          bottom: BorderSide(color: Color(0xFF3C3C3C), width: 1),
          top: BorderSide(color: Color(0xFF3C3C3C), width: 1),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Grup 1: Mode Baca & Shift
            _compactIconBtn(
              icon: keyboardLocked ? Icons.lock : Icons.lock_open,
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
            _compactIconBtn(
              icon: Icons.undo,
              tooltip: 'Undo',
              onPressed: _undo,
            ),
            _compactIconBtn(
              icon: Icons.redo,
              tooltip: 'Redo',
              onPressed: _redo,
            ),
            _toolbarDivider(),
            // Grup 3: Clipboard & Seleksi
            _compactIconBtn(
              icon: Icons.content_copy,
              tooltip: 'Copy',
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
            _compactIconBtn(
              icon: Icons.content_paste,
              tooltip: 'Paste',
              onPressed: () async {
                final data = await Clipboard.getData(Clipboard.kTextPlain);
                if (data?.text != null) _insertText(data!.text!);
              },
            ),
            _compactIconBtn(
              icon: Icons.select_all,
              tooltip: 'Select All',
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
            _compactIconBtn(
              icon: Icons.keyboard_tab,
              tooltip: 'Tab',
              onPressed: () => _insertText('    '),
            ),
            _toolbarDivider(),
            // Grup 5: Arah Kursor
            _compactIconBtn(
              icon: Icons.keyboard_arrow_left,
              tooltip: 'Kiri',
              onPressed: () => _moveCursor('left'),
            ),
            _compactIconBtn(
              icon: Icons.keyboard_arrow_down,
              tooltip: 'Bawah',
              onPressed: () => _moveCursor('down'),
            ),
            _compactIconBtn(
              icon: Icons.keyboard_arrow_up,
              tooltip: 'Atas',
              onPressed: () => _moveCursor('up'),
            ),
            _compactIconBtn(
              icon: Icons.keyboard_arrow_right,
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
                  onChanged: (_) {
                    setState(() => currentMatchIdx = 0);
                    _jumpToMatch(0, resetToFirst: true);
                  },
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
                    _jumpToMatch(0, resetToFirst: true);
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Column(
                  children: [
                    if (oneHandMode == 'off') ...[
                      _topBar(),
                      _bottomBar(),
                    ],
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
                                        final (tabIcon, tabColor) =
                                            _getFileStyle(t.name);
                                        return Container(
                                          color: selected
                                              ? const Color(0xFF1E1E1E)
                                              : const Color(0xFF2D2D30),
                                          padding:
                                              const EdgeInsets.only(left: 10),
                                          child: Row(
                                            children: [
                                              Icon(tabIcon,
                                                  size: 14, color: tabColor),
                                              const SizedBox(width: 5),
                                              GestureDetector(
                                                onTap: () => setState(
                                                    () => activeTabIndex = i),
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
                                                icon: const Icon(Icons.close,
                                                    size: 14),
                                                onPressed: () => _closeTab(i),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                if (showFind && oneHandMode == 'off')
                                  _findReplaceBar(),
                                Expanded(child: _editorArea()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (oneHandMode != 'off') _buildFloatingRadialMenu(constraints),
              ],
            );
          },
        ),
      ),
    );
  }
}

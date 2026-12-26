import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/localization.dart';
import '../../../core/theme/theme.dart';
import '../data/book_model.dart';
import '../data/book_position.dart';
import '../../continue/last_activity.dart';
import '../../../core/design_system/app_icons.dart';
import '../../../core/utils/text_direction.dart';
import '../../share/export_actions.dart';

part 'book_reader_views.dart';

/// قراءة الكتب والملازم: فصول، أو نص، أو PDF.
class BookReaderScreen extends StatefulWidget {
  final BookModel book;

  /// الفصل الذي يُفتح عليه؛ وnull يفتح الكتاب حيث تُرك.
  final int? initialChapterIndex;

  /// صفحة PDF التي يُفتح عليها (من 0)؛ وnull يفتح الكتاب حيث تُرك.
  final int? initialPdfPage;

  const BookReaderScreen({
    super.key,
    required this.book,
    this.initialChapterIndex,
    this.initialPdfPage,
  });

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  int _currentChapterIndex = 0;

  /// فصول الكتاب، أو المحمّلة من ملف فصوله.
  late List<BookChapter> _chapters = widget.book.chapters;

  /// فصول ملف الفصول صفحات مطبوعة، فتُسمّى «صفحة» لا «مبحثاً».
  bool _paged = false;
  double _fontSize = 17.5;
  final ScrollController _scrollController = ScrollController();

  /// الموضع المحفوظ عند الفتح.
  late final BookPosition _saved = BookPosition.of(widget.book.id);
  late final int _initialChapter = widget.initialChapterIndex ?? _saved.index;

  String? _loadedFileContent;
  bool _isLoadingFile = false;
  String? _fileLoadError;

  String? _localPdfPath;
  bool _isLoadingPdf = false;
  String? _pdfLoadError;
  int _currentPdfPage = 0;
  int _totalPdfPages = 0;

  @override
  void initState() {
    super.initState();
    final total = _chapters.length;
    if (total > 0) {
      _currentChapterIndex = _initialChapter.clamp(0, total - 1);
    } else if (widget.book.isChapterFile) {
      // يبقى الموضع المحفوظ حتى تُحمَّل الفصول، فلا يُسجَّل الفصل الأول مكانه.
      _currentChapterIndex = _initialChapter < 0 ? 0 : _initialChapter;
    } else {
      _currentChapterIndex = 0;
    }
    final pdfPage = widget.initialPdfPage ?? _saved.index;
    _currentPdfPage = pdfPage < 0 ? 0 : pdfPage;
    // الحفظ يُعلم المخزن، فلا يكون أثناء بناء الشاشة.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _recordActivity();
      // يُحفظ عند الفتح أيضاً، فلا يضيع موضع قديم بفتح كتاب بعده.
      _savePosition(_position == _saved.index ? _saved.scroll : 0);
      _restoreScroll();
    });

    if (widget.book.hasAttachedFile && widget.book.isText) {
      _loadFileText();
    }
    if (widget.book.hasAttachedFile && widget.book.isChapterFile) {
      _loadChapterFile();
    }
    if (_chapters.isEmpty && widget.book.isPdf) {
      _loadPdf();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPdf() async {
    final path = widget.book.filePath;
    if (path == null) return;

    setState(() {
      _isLoadingPdf = true;
      _pdfLoadError = null;
    });

    try {
      if (path.startsWith('assets/')) {
        final tempDir = await getTemporaryDirectory();
        final fileName = path.split('/').last;
        final file = File('${tempDir.path}/$fileName');
        if (!await file.exists()) {
          final byteData = await rootBundle.load(path);
          await file.writeAsBytes(
            byteData.buffer.asUint8List(
              byteData.offsetInBytes,
              byteData.lengthInBytes,
            ),
          );
        }
        if (mounted) {
          setState(() {
            _localPdfPath = file.path;
            _isLoadingPdf = false;
          });
        }
        return;
      }

      final file = File(path);
      if (await file.exists()) {
        if (mounted) {
          setState(() {
            _localPdfPath = file.path;
            _isLoadingPdf = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _pdfLoadError = context.l10n.pdfFileMissing;
            _isLoadingPdf = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _pdfLoadError = context.l10n.pdfReadFailed('$e');
          _isLoadingPdf = false;
        });
      }
    }
  }

  Future<void> _loadChapterFile() async {
    setState(() {
      _isLoadingFile = true;
      _fileLoadError = null;
    });
    try {
      final data = await rootBundle.load(widget.book.filePath!);
      final json = jsonDecode(
        utf8.decode(gzip.decode(data.buffer.asUint8List())),
      ) as Map<String, dynamic>;
      final chapters = (json['chapters'] as List)
          .map((c) => BookChapter.fromJson(c as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _chapters = chapters;
        _paged = json['paged'] == true;
        _currentChapterIndex = chapters.isEmpty
            ? 0
            : _initialChapter.clamp(0, chapters.length - 1);
        _isLoadingFile = false;
      });
      _recordActivity();
      _restoreScrollAfterLayout();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _fileLoadError = context.l10n.fileReadFailed('$e');
        _isLoadingFile = false;
      });
    }
  }

  Future<void> _loadFileText() async {
    final path = widget.book.filePath;
    if (path == null) return;

    setState(() {
      _isLoadingFile = true;
      _fileLoadError = null;
    });

    try {
      if (path.startsWith('assets/')) {
        final text = await rootBundle.loadString(path);
        if (mounted) {
          setState(() {
            _loadedFileContent = text;
            _isLoadingFile = false;
          });
          _restoreScrollAfterLayout();
        }
        return;
      }
      final file = File(path);
      if (await file.exists()) {
        final text = await file.readAsString();
        if (mounted) {
          setState(() {
            _loadedFileContent = text;
            _isLoadingFile = false;
          });
          _restoreScrollAfterLayout();
        }
      } else {
        if (mounted) {
          setState(() {
            _fileLoadError = context.l10n.attachedFileMissing;
            _isLoadingFile = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _fileLoadError = context.l10n.fileReadFailed('$e');
          _isLoadingFile = false;
        });
      }
    }
  }

  int get _position => _chapters.isEmpty && widget.book.isPdf
      ? _currentPdfPage
      : _currentChapterIndex;

  /// يسجّل الكتاب وموضعه في «أكمل من حيث توقفت».
  void _recordActivity() => LastActivityStore.record(
    ActivityKind.book,
    ref: widget.book.id,
    title: widget.book.title,
    position: _position,
  );

  void _savePosition([double scroll = 0]) =>
      BookPosition.save(widget.book.id, BookPosition(_position, scroll));

  /// يحفظ موضع التمرير حين يهدأ.
  bool _onScrollEnd(ScrollEndNotification notification) {
    // النص القابل للتحديد له تمرير داخلي لا يعنينا.
    if (notification.depth != 0) return false;
    final metrics = notification.metrics;
    _savePosition(
      metrics.maxScrollExtent <= 0
          ? 0
          : (metrics.pixels / metrics.maxScrollExtent).clamp(0.0, 1.0),
    );
    return false;
  }

  void _restoreScrollAfterLayout() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _restoreScroll());

  /// يعود إلى موضع التمرير المحفوظ إن فُتح الفصل نفسه.
  void _restoreScroll() {
    if (!mounted || !_scrollController.hasClients || _saved.scroll <= 0) return;
    if (_currentChapterIndex != _saved.index) return;
    _scrollController.jumpTo(
      _saved.scroll * _scrollController.position.maxScrollExtent,
    );
  }

  void _changeChapter(int index) {
    if (index < 0 || index >= _chapters.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentChapterIndex = index;
    });
    _recordActivity();
    _savePosition();
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _copyChapterContent() {
    final l10n = context.l10n;
    final signature = l10n.isArabic ? 'تطبيق تَدبِير' : l10n.appName;
    String textToCopy = '';
    if (_chapters.isNotEmpty) {
      final chapter = _chapters[_currentChapterIndex];
      textToCopy =
          '${widget.book.title}\n${chapter.title}\n\n${chapter.content}\n\n— $signature';
    } else if (_loadedFileContent != null) {
      textToCopy =
          '${widget.book.title}\n\n$_loadedFileContent\n\n— $signature';
    }

    if (textToCopy.isEmpty) return;

    Clipboard.setData(ClipboardData(text: textToCopy));
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.textCopied,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: l10n.isArabic ? 'IBMPlexSansArabic' : null,
          ),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// زرا تصغير الخط وتكبيره، وبينهما حجمه الحالي.
  List<Widget> _fontSizeControls() => [
    IconButton(
      tooltip: context.l10n.decreaseFontSize,
      icon: const Icon(AppIcons.minus, size: 20),
      onPressed: _fontSize > 14 ? () => setState(() => _fontSize -= 1.5) : null,
    ),
    Text(
      context.l10n.digits(_fontSize.toInt()),
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
    ),
    IconButton(
      tooltip: context.l10n.increaseFontSize,
      icon: const Icon(AppIcons.plus, size: 20),
      onPressed: _fontSize < 28 ? () => setState(() => _fontSize += 1.5) : null,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Directionality(
      textDirection: context.currentLanguage.direction,
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        appBar: AppBar(
          leading: const BackButton(),
          title: Column(
            children: [
              Text(
                widget.book.title,
                style: const TextStyle(
                  fontFamily: 'IBMPlexSansArabic',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (widget.book.isPdf && _totalPdfPages > 0)
                Text(
                  l10n.pageOfTotal(_currentPdfPage + 1, _totalPdfPages),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                )
              else if (widget.book.author.isNotEmpty)
                Text(
                  widget.book.author,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
          centerTitle: true,
          actions: [
            if (widget.book.hasAttachedFile && !widget.book.isChapterFile)
              IconButton(
                tooltip: l10n.shareFile,
                icon: const Icon(AppIcons.shareNetworkFill),
                onPressed: _shareOrOpenFile,
              ),
            if (_chapters.length > 1)
              IconButton(
                tooltip: l10n.tableOfContents,
                icon: const Icon(AppIcons.listBullets),
                onPressed: _showChapterListSheet,
              ),
            if (_chapters.isNotEmpty || _loadedFileContent != null)
              IconButton(
                tooltip: l10n.copyContent,
                icon: const Icon(AppIcons.copy),
                onPressed: _copyChapterContent,
              ),
          ],
        ),
        body: SafeArea(child: _buildBody(isDark, primaryColor)),
      ),
    );
  }

  Widget _buildPdfView(bool isDark, Color primaryColor) {
    final canUseNative = !kIsWeb && (Platform.isAndroid || Platform.isIOS);

    if (canUseNative) {
      if (_isLoadingPdf) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: primaryColor),
              const SizedBox(height: 16),
              Text(
                context.l10n.preparingDocument,
                style: const TextStyle(
                  fontFamily: 'IBMPlexSansArabic',
                  fontSize: 15,
                ),
              ),
            ],
          ),
        );
      }

      if (_pdfLoadError != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  AppIcons.warningCircle,
                  color: Colors.redAccent,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  _pdfLoadError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _loadPdf,
                  icon: const Icon(AppIcons.arrowClockwise),
                  label: Text(context.l10n.retry),
                ),
              ],
            ),
          ),
        );
      }

      if (_localPdfPath != null) {
        return Stack(
          children: [
            PDFView(
              filePath: _localPdfPath,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
              pageSnap: false,
              defaultPage: _currentPdfPage,
              fitPolicy: FitPolicy.WIDTH,
              nightMode: isDark,
              onRender: (pages) {
                if (mounted) {
                  setState(() {
                    _totalPdfPages = pages ?? 0;
                    _isLoadingPdf = false;
                  });
                }
              },
              onError: (error) {
                if (mounted) {
                  setState(() {
                    _pdfLoadError = context.l10n.pdfShowFailed('$error');
                    _isLoadingPdf = false;
                  });
                }
              },
              onPageError: (page, error) {
                debugPrint('PDF page $page error: $error');
              },
              onPageChanged: (page, total) {
                if (mounted) {
                  final moved = (page ?? 0) != _currentPdfPage;
                  setState(() {
                    _currentPdfPage = page ?? 0;
                    _totalPdfPages = total ?? 0;
                  });
                  if (moved) {
                    _recordActivity();
                    _savePosition();
                  }
                }
              },
            ),
            if (_totalPdfPages > 0)
              Positioned(
                bottom: 16,
                right: 0,
                left: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: (isDark ? Colors.black : Colors.white).withValues(
                        alpha: 0.82,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: Border.all(
                        color:
                            (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder)
                                .withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      context.l10n.pageOfTotal(
                        _currentPdfPage + 1,
                        _totalPdfPages,
                      ),
                      style: TextStyle(
                        fontFamily: 'IBMPlexSansArabic',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      }
    }

    // بديل للمنصات غير المحمولة (سطح المكتب والويب والاختبارات).
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Builder(
                builder: (context) {
                  final pdfAccentColor =
                      widget.book.badgeColor ??
                      (isDark ? AppColors.darkAccentGold : AppColors.olive);
                  return Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: pdfAccentColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: pdfAccentColor.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      AppIcons.filePdfFill,
                      color: pdfAccentColor,
                      size: 46,
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              Text(
                widget.book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.book.subtitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  widget.book.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.darkAccentGold : AppColors.olive)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${widget.book.category} • ${widget.book.formattedFileSize}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkAccentGold
                        : AppColors.oliveDark,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: isDark
                      ? AppColors.darkAccentGold
                      : AppColors.oliveDark,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(AppIcons.arrowSquareOut),
                label: Text(
                  context.l10n.openAndReadPdf,
                  style: const TextStyle(
                    fontFamily: 'IBMPlexSansArabic',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: _shareOrOpenFile,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(AppIcons.shareNetworkFill),
                label: Text(context.l10n.shareFile),
                onPressed: _shareOrOpenFile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyContentView(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              AppIcons.bookOpenFill,
              size: 56,
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.noTextContentAvailable,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../theme/app_colors.dart';
import '../../models/pdf_document.dart';
import '../../services/storage_service.dart';
import '../../utils/toast_helper.dart';

class PdfViewerScreen extends StatefulWidget {
  final PdfDocument document;

  const PdfViewerScreen({super.key, required this.document});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  late PdfViewerController _pdfViewerController;
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  int _currentPage = 1;
  int _totalPages = 0;
  double _progress = 0.0;
  bool _showToolbar = true;
  bool _isSearching = false;
  PdfTextSearchResult? _searchResult;
  final TextEditingController _searchController = TextEditingController();

  // Annotation state
  _AnnotationTool _activeAnnotation = _AnnotationTool.none;

  @override
  void initState() {
    super.initState();
    _pdfViewerController = PdfViewerController();
    _progress = widget.document.progress;
    _currentPage = widget.document.lastPage ?? 1;
  }

  @override
  void dispose() {
    _saveProgress();
    _pdfViewerController.dispose();
    _searchController.dispose();
    _searchResult?.clear();
    super.dispose();
  }

  void _onDocumentLoaded(PdfDocumentLoadedDetails details) {
    setState(() {
      _totalPages = _pdfViewerController.pageCount;
    });

    // Jump to last read page
    final lastPage = widget.document.lastPage;
    if (lastPage != null && lastPage > 1 && lastPage <= _totalPages) {
      _pdfViewerController.jumpToPage(lastPage);
    }
  }

  void _onPageChanged(PdfPageChangedDetails details) {
    setState(() {
      _currentPage = details.newPageNumber;
      _progress = _totalPages > 0 ? _currentPage / _totalPages : 0.0;
    });
    _saveProgress();
  }

  Future<void> _saveProgress() async {
    await StorageService.updatePdfProgress(
      widget.document.id,
      _progress,
      currentPage: _currentPage,
      totalPages: _totalPages,
    );
  }

  void _toggleAnnotation(_AnnotationTool tool) {
    setState(() {
      if (_activeAnnotation == tool) {
        _activeAnnotation = _AnnotationTool.none;
        _pdfViewerController.annotationMode = PdfAnnotationMode.none;
      } else {
        _activeAnnotation = tool;
        switch (tool) {
          case _AnnotationTool.highlight:
            _pdfViewerController.annotationMode =
                PdfAnnotationMode.highlight;
            break;
          case _AnnotationTool.underline:
            _pdfViewerController.annotationMode =
                PdfAnnotationMode.underline;
            break;
          case _AnnotationTool.strikethrough:
            _pdfViewerController.annotationMode =
                PdfAnnotationMode.strikethrough;
            break;
          case _AnnotationTool.squiggly:
            _pdfViewerController.annotationMode =
                PdfAnnotationMode.squiggly;
            break;
          case _AnnotationTool.stickyNote:
            _pdfViewerController.annotationMode =
                PdfAnnotationMode.stickyNote;
            break;
          case _AnnotationTool.none:
            _pdfViewerController.annotationMode = PdfAnnotationMode.none;
            break;
        }
      }
    });
    if (_activeAnnotation != _AnnotationTool.none) {
      ToastHelper.showInfo(
          '${_activeAnnotation.label} mode ON – select text or tap on page');
    }
  }

  void _undoAnnotation() {
    final annotations = _pdfViewerController.getAnnotations();
    if (annotations.isNotEmpty) {
      _pdfViewerController.removeAnnotation(annotations.last);
      ToastHelper.showInfo('Annotation removed');
    }
  }

  void _clearAllAnnotations() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Annotations'),
        content:
            const Text('Remove all annotations from this document?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _pdfViewerController.removeAllAnnotations();
              ToastHelper.showSuccess('All annotations cleared');
            },
            child:
                const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _startSearch() {
    setState(() => _isSearching = true);
  }

  void _performSearch(String query) {
    if (query.isNotEmpty) {
      _searchResult = _pdfViewerController.searchText(query);
      _searchResult?.addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  void _closeSearch() {
    setState(() {
      _isSearching = false;
      _searchResult?.clear();
      _searchController.clear();
    });
  }

  void _showBookmarks() {
    _pdfViewerKey.currentState?.openBookmarkView();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = AppColors.primaryOf(context);
    final filePath = widget.document.filePath;

    if (filePath == null || !File(filePath).existsSync()) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('PDF file not found')),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            if (_showToolbar) _buildTopBar(isDark, primaryColor),

            // Real-time progress bar
            _buildProgressBar(isDark, primaryColor),

            // Search bar
            if (_isSearching) _buildSearchBar(isDark, primaryColor),

            // Annotation toolbar
            if (_showToolbar && !_isSearching)
              _buildAnnotationToolbar(isDark, primaryColor),

            // PDF Viewer
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showToolbar = !_showToolbar),
                child: SfPdfViewer.file(
                  File(filePath),
                  key: _pdfViewerKey,
                  controller: _pdfViewerController,
                  onDocumentLoaded: _onDocumentLoaded,
                  onPageChanged: _onPageChanged,
                  canShowScrollHead: true,
                  canShowScrollStatus: true,
                  canShowPaginationDialog: true,
                  enableTextSelection: true,
                  enableDocumentLinkAnnotation: true,
                  onAnnotationAdded: (annotation) {
                    ToastHelper.showSuccess(
                        '${annotation.runtimeType} added');
                  },
                ),
              ),
            ),

            // Bottom page info
            if (_showToolbar) _buildBottomBar(isDark, primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark, Color primaryColor) {
    final fileName = widget.document.title.length > 28
        ? '${widget.document.title.substring(0, 28)}...'
        : widget.document.title;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios,
                size: 20, color: isDark ? Colors.white : AppColors.textPrimary),
            onPressed: () {
              _saveProgress();
              Navigator.pop(context);
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_totalPages > 0)
                  Text(
                    'Page $_currentPage of $_totalPages',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.search, size: 22, color: primaryColor),
            onPressed: _startSearch,
            tooltip: 'Search',
          ),
          IconButton(
            icon: Icon(Icons.bookmark_outline, size: 22, color: primaryColor),
            onPressed: _showBookmarks,
            tooltip: 'Bookmarks',
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert,
                size: 22,
                color: isDark ? Colors.white : AppColors.textPrimary),
            onSelected: (v) {
              if (v == 'undo') _undoAnnotation();
              if (v == 'clear') _clearAllAnnotations();
              if (v == 'first') _pdfViewerController.firstPage();
              if (v == 'last') _pdfViewerController.lastPage();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'undo', child: Text('Undo Last Annotation')),
              const PopupMenuItem(value: 'clear', child: Text('Clear All Annotations')),
              const PopupMenuItem(value: 'first', child: Text('Go to First Page')),
              const PopupMenuItem(value: 'last', child: Text('Go to Last Page')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(bool isDark, Color primaryColor) {
    return Column(
      children: [
        SizedBox(
          height: 3,
          child: LinearProgressIndicator(
            value: _progress.clamp(0.0, 1.0),
            backgroundColor:
                isDark ? Colors.grey.shade800 : Colors.grey.shade200,
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search in document...',
                hintStyle: GoogleFonts.inter(color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor:
                    isDark ? const Color(0xFF333333) : Colors.grey.shade100,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                prefixIcon:
                    Icon(Icons.search, size: 20, color: Colors.grey.shade500),
                suffixIcon: _searchResult != null &&
                        _searchResult!.totalInstanceCount > 0
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          '${_searchResult!.currentInstanceIndex}/${_searchResult!.totalInstanceCount}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: primaryColor,
                          ),
                        ),
                      )
                    : null,
                suffixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
              ),
              onSubmitted: _performSearch,
            ),
          ),
          if (_searchResult != null &&
              _searchResult!.totalInstanceCount > 0) ...[
            IconButton(
              icon: Icon(Icons.keyboard_arrow_up,
                  color: primaryColor, size: 22),
              onPressed: () => _searchResult?.previousInstance(),
              tooltip: 'Previous',
            ),
            IconButton(
              icon: Icon(Icons.keyboard_arrow_down,
                  color: primaryColor, size: 22),
              onPressed: () => _searchResult?.nextInstance(),
              tooltip: 'Next',
            ),
          ],
          IconButton(
            icon: Icon(Icons.close,
                size: 20, color: isDark ? Colors.white : Colors.grey.shade700),
            onPressed: _closeSearch,
          ),
        ],
      ),
    );
  }

  Widget _buildAnnotationToolbar(bool isDark, Color primaryColor) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2a2a2a) : const Color(0xFFF5F5F5),
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildAnnotationButton(
            _AnnotationTool.highlight,
            Icons.highlight,
            Colors.yellow.shade700,
            isDark,
          ),
          _buildAnnotationButton(
            _AnnotationTool.underline,
            Icons.format_underlined,
            Colors.blue.shade600,
            isDark,
          ),
          _buildAnnotationButton(
            _AnnotationTool.strikethrough,
            Icons.format_strikethrough,
            Colors.red.shade600,
            isDark,
          ),
          _buildAnnotationButton(
            _AnnotationTool.squiggly,
            Icons.gesture,
            Colors.orange.shade600,
            isDark,
          ),
          _buildAnnotationButton(
            _AnnotationTool.stickyNote,
            Icons.sticky_note_2_outlined,
            Colors.green.shade600,
            isDark,
          ),
          Container(
            height: 24,
            width: 1,
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
          ),
          _buildToolButton(
            Icons.undo,
            'Undo',
            isDark,
            _undoAnnotation,
          ),
        ],
      ),
    );
  }

  Widget _buildAnnotationButton(
      _AnnotationTool tool, IconData icon, Color color, bool isDark) {
    final isActive = _activeAnnotation == tool;
    return Tooltip(
      message: tool.label,
      child: InkWell(
        onTap: () => _toggleAnnotation(tool),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? color.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isActive
                ? Border.all(color: color.withValues(alpha: 0.5))
                : null,
          ),
          child: Icon(
            icon,
            size: 22,
            color: isActive
                ? color
                : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
          ),
        ),
      ),
    );
  }

  Widget _buildToolButton(
      IconData icon, String tooltip, bool isDark, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Icon(
            icon,
            size: 22,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(bool isDark, Color primaryColor) {
    final progressPercent = (_progress * 100).toInt();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Page navigation
          Row(
            children: [
              _bottomNavButton(
                Icons.first_page,
                () => _pdfViewerController.firstPage(),
                isDark,
              ),
              _bottomNavButton(
                Icons.chevron_left,
                () => _pdfViewerController.previousPage(),
                isDark,
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF333333) : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$_currentPage / $_totalPages',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              _bottomNavButton(
                Icons.chevron_right,
                () => _pdfViewerController.nextPage(),
                isDark,
              ),
              _bottomNavButton(
                Icons.last_page,
                () => _pdfViewerController.lastPage(),
                isDark,
              ),
            ],
          ),

          // Progress
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '$progressPercent% read',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomNavButton(
      IconData icon, VoidCallback onTap, bool isDark) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 22),
      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
      padding: const EdgeInsets.all(4),
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
    );
  }
}

enum _AnnotationTool {
  none('None'),
  highlight('Highlight'),
  underline('Underline'),
  strikethrough('Strikethrough'),
  squiggly('Squiggly'),
  stickyNote('Sticky Note');

  final String label;
  const _AnnotationTool(this.label);
}

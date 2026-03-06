import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../theme/app_colors.dart';
import '../../models/pdf_document.dart';
import '../../services/storage_service.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';
import '../notes/notes_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';
  _SearchFilter _filter = _SearchFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // --- Search logic ---

  List<_SearchResult> _search() {
    if (_query.isEmpty) return [];
    final q = _query.toLowerCase();
    final results = <_SearchResult>[];

    // Search documents
    if (_filter == _SearchFilter.all || _filter == _SearchFilter.documents) {
      final docs = StorageService.getAllPdfDocuments();
      for (final doc in docs) {
        if (doc.title.toLowerCase().contains(q)) {
          results.add(_SearchResult(
            type: _ResultType.document,
            title: doc.title,
            subtitle: _buildDocSubtitle(doc),
            icon: Icons.picture_as_pdf,
            iconColor: Colors.red.shade600,
            data: doc,
          ));
        }
      }
    }

    // Search notes
    if (_filter == _SearchFilter.all || _filter == _SearchFilter.notes) {
      if (Hive.isBoxOpen('notes')) {
        final box = Hive.box('notes');
        for (var key in box.keys) {
          final note = box.get(key);
          if (note is Map) {
            final map = Map<String, dynamic>.from(note);
            final title = (map['title'] ?? '').toString();
            final content = (map['content'] ?? '').toString();
            if (title.toLowerCase().contains(q) ||
                content.toLowerCase().contains(q)) {
              results.add(_SearchResult(
                type: _ResultType.note,
                title: title.isNotEmpty ? title : 'Untitled Note',
                subtitle: content.length > 80
                    ? '${content.substring(0, 80)}...'
                    : content,
                icon: Icons.sticky_note_2_outlined,
                iconColor: Colors.amber.shade700,
                data: map..['key'] = key,
              ));
            }
          }
        }
      }
    }

    // Search activities
    if (_filter == _SearchFilter.all || _filter == _SearchFilter.activities) {
      final activities = StorageService.getAllActivities(limit: 100);
      for (final act in activities) {
        if (act.title.toLowerCase().contains(q) ||
            act.subtitle.toLowerCase().contains(q)) {
          results.add(_SearchResult(
            type: _ResultType.activity,
            title: act.title,
            subtitle: '${act.subtitle}  •  ${act.timeAgo}',
            icon: _activityIcon(act.type),
            iconColor: _activityColor(act.type),
            data: act,
          ));
        }
      }
    }

    return results;
  }

  String _buildDocSubtitle(PdfDocument doc) {
    final parts = <String>[];
    final ext = doc.title.split('.').last.toUpperCase();
    parts.add(ext);
    if (doc.pageCount != null && doc.pageCount! > 0) {
      parts.add('${doc.pageCount} pages');
    }
    final progress = (doc.progress * 100).toInt();
    parts.add('$progress% read');
    return parts.join('  •  ');
  }

  IconData _activityIcon(dynamic type) {
    final name = type.toString();
    if (name.contains('annotation')) return Icons.edit_note;
    if (name.contains('signature')) return Icons.verified;
    if (name.contains('upload')) return Icons.cloud_upload;
    if (name.contains('download')) return Icons.cloud_download;
    if (name.contains('delete')) return Icons.delete;
    return Icons.history;
  }

  Color _activityColor(dynamic type) {
    final name = type.toString();
    if (name.contains('annotation')) return AppColors.primary;
    if (name.contains('signature')) return Colors.green.shade500;
    if (name.contains('upload')) return Colors.amber.shade500;
    if (name.contains('download')) return Colors.blue.shade500;
    if (name.contains('delete')) return Colors.red.shade500;
    return Colors.grey;
  }

  void _onResultTap(_SearchResult result) {
    if (result.type == _ResultType.document) {
      final doc = result.data as PdfDocument;
      if (doc.filePath != null &&
          File(doc.filePath!).existsSync() &&
          doc.title.toLowerCase().endsWith('.pdf')) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PdfViewerScreen(document: doc)),
        );
      }
    } else if (result.type == _ResultType.note) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NotesScreen()),
      );
    }
  }

  // --- UI ---

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final results = _search();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            _buildSearchBar(isDark),

            // Filter chips
            _buildFilterChips(isDark),

            // Results
            Expanded(
              child: _query.isEmpty
                  ? _buildSuggestions(isDark)
                  : results.isEmpty
                      ? _buildNoResults(isDark)
                      : _buildResults(results, isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios,
                size: 20, color: isDark ? Colors.white : AppColors.textPrimary),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              onChanged: (v) => setState(() => _query = v.trim()),
              style: GoogleFonts.inter(
                fontSize: 16,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search documents, notes, activities...',
                hintStyle: GoogleFonts.inter(
                  color: Colors.grey.shade500,
                  fontSize: 15,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              onPressed: () {
                _searchController.clear();
                setState(() => _query = '');
              },
              icon: Icon(Icons.close,
                  size: 20, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(bool isDark) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: _SearchFilter.values.map((f) {
          final isSelected = _filter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(
                f.label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.grey.shade300 : AppColors.textPrimary),
                ),
              ),
              backgroundColor: isDark ? const Color(0xFF2a2a2a) : Colors.white,
              selectedColor: AppColors.primaryOf(context),
              checkmarkColor: Colors.white,
              side: BorderSide(
                color: isSelected
                    ? Colors.transparent
                    : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              onSelected: (_) => setState(() => _filter = f),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSuggestions(bool isDark) {
    final recentDocs = StorageService.getAllPdfDocuments().take(3).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      children: [
        // Recent documents as quick suggestions
        if (recentDocs.isNotEmpty) ...[
          Text(
            'Recent Documents',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          ...recentDocs.map((doc) => _buildSuggestionItem(
                doc.title,
                Icons.history,
                isDark,
                () {
                  _searchController.text = doc.title.split('.').first;
                  setState(() => _query = _searchController.text.trim());
                },
              )),
          const SizedBox(height: 24),
        ],

        // Search tips
        Text(
          'Search Tips',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        _buildTipItem('Search by document name', Icons.description, isDark),
        _buildTipItem('Find notes by title or content', Icons.sticky_note_2, isDark),
        _buildTipItem('Filter results by category', Icons.filter_list, isDark),
      ],
    );
  }

  Widget _buildSuggestionItem(
      String text, IconData icon, bool isDark, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey.shade500),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: isDark ? Colors.grey.shade300 : AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.north_west, size: 14, color: Colors.grey.shade500),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipItem(String text, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: AppColors.primaryOf(context).withValues(alpha: 0.5)),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off,
              size: 56, color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(
            'No results for "$_query"',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different keyword or filter',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<_SearchResult> results, bool isDark) {
    // Group results by type
    final grouped = <_ResultType, List<_SearchResult>>{};
    for (final r in results) {
      grouped.putIfAbsent(r.type, () => []).add(r);
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        // Result count
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            '${results.length} result${results.length != 1 ? 's' : ''} found',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
        ),

        for (final type in [_ResultType.document, _ResultType.note, _ResultType.activity])
          if (grouped.containsKey(type)) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 8, bottom: 8),
              child: Text(
                type.label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryOf(context),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            ...grouped[type]!.map((r) => _buildResultItem(r, isDark)),
            const SizedBox(height: 8),
          ],
      ],
    );
  }

  Widget _buildResultItem(_SearchResult result, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onResultTap(result),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF242424) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: result.iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(result.icon, color: result.iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.title,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (result.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          result.subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    size: 20,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Models ---

enum _SearchFilter {
  all('All'),
  documents('Documents'),
  notes('Notes'),
  activities('Activities');

  final String label;
  const _SearchFilter(this.label);
}

enum _ResultType {
  document('Documents'),
  note('Notes'),
  activity('Activities');

  final String label;
  const _ResultType(this.label);
}

class _SearchResult {
  final _ResultType type;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final dynamic data;

  _SearchResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    this.data,
  });
}

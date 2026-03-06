import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../models/pdf_document.dart';
import '../../services/storage_service.dart';
import '../../utils/toast_helper.dart';
import '../settings/settings_screen.dart';
import '../tools/tools_screen.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _searchQuery = '';
  String _sortBy = 'recent'; // recent, name, progress
  bool _isImporting = false;

  List<PdfDocument> _getFilteredDocuments() {
    var docs = StorageService.getAllPdfDocuments()
        .where((d) => d.title.toLowerCase().endsWith('.pdf'))
        .toList();
    if (_searchQuery.isNotEmpty) {
      docs = docs
          .where((d) => d.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
    switch (_sortBy) {
      case 'name':
        docs.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
      case 'progress':
        docs.sort((a, b) => b.progress.compareTo(a.progress));
        break;
      default: // recent
        docs.sort((a, b) {
          final aTime = a.lastReadAt ?? DateTime(1970);
          final bTime = b.lastReadAt ?? DateTime(1970);
          return bTime.compareTo(aTime);
        });
    }
    return docs;
  }

  Future<void> _importDocument() async {
    try {
      setState(() => _isImporting = true);
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );
      if (result == null || !mounted) {
        setState(() => _isImporting = false);
        return;
      }

      int imported = 0;
      for (final file in result.files) {
        if (file.path != null) {
          final doc = await StorageService.importPdfDocument(file.path!);
          if (doc != null) imported++;
        }
      }

      if (mounted) {
        setState(() => _isImporting = false);
        if (imported > 0) {
          ToastHelper.showSuccess('$imported PDF${imported > 1 ? 's' : ''} imported');
        } else {
          ToastHelper.showError('Failed to import PDFs');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isImporting = false);
        ToastHelper.showError('Failed to pick files');
      }
    }
  }

  void _openDocument(PdfDocument doc) {
    if (doc.filePath == null || !File(doc.filePath!).existsSync()) {
      ToastHelper.showWarning('File not found on device');
      return;
    }

    // Only PDF is supported; open in-app viewer
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(document: doc),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _deleteDocument(PdfDocument doc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Document'),
        content: Text('Delete "${doc.title}"? This will remove the file from the app.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await StorageService.deletePdfDocument(doc.id);
              if (mounted) {
                setState(() {});
                ToastHelper.showSuccess('Document deleted');
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _onNavItemTapped(BottomNavItem item) {
    if (item == BottomNavItem.library) return;
    if (item == BottomNavItem.home) {
      Navigator.of(context).pop();
    } else if (item == BottomNavItem.settings) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      );
    } else if (item == BottomNavItem.tools) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ToolsScreen()),
      );
    } else if (item == BottomNavItem.add) {
      _importDocument();
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d, y').format(date);
  }

  String _formatFileSize(String? path) {
    if (path == null) return '';
    try {
      final file = File(path);
      if (!file.existsSync()) return '';
      final bytes = file.lengthSync();
      if (bytes < 1024) return '$bytes B';
      if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios),
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                  Text(
                    'Library',
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  _isImporting
                      ? const SizedBox(
                          width: 24, height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          onPressed: _importDocument,
                          icon: Icon(Icons.add, color: AppColors.primaryOf(context)),
                        ),
                ],
              ),
            ),

            // Search + Sort
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  // Search
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search PDFs...',
                        hintStyle: GoogleFonts.inter(color: Colors.grey.shade500),
                        prefixIcon: Icon(Icons.search, color: Colors.grey.shade500, size: 22),
                        filled: true,
                        fillColor: isDark ? const Color(0xFF242424) : Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Sort button
                  PopupMenuButton<String>(
                    onSelected: (v) => setState(() => _sortBy = v),
                    icon: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF242424) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.sort, color: isDark ? Colors.white : AppColors.textPrimary, size: 22),
                    ),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'recent', child: _sortMenuItem('Recent', 'recent', isDark)),
                      PopupMenuItem(value: 'name', child: _sortMenuItem('Name', 'name', isDark)),
                      PopupMenuItem(value: 'progress', child: _sortMenuItem('Progress', 'progress', isDark)),
                    ],
                  ),
                ],
              ),
            ),

            // Document count
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: ValueListenableBuilder<Box<PdfDocument>>(
                valueListenable: Hive.box<PdfDocument>(StorageService.pdfDocumentsBox).listenable(),
                builder: (context, box, _) {
                  final count = _getFilteredDocuments().length;
                  return Text(
                    '$count PDF${count != 1 ? 's' : ''}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: isDark ? Colors.grey.shade500 : AppColors.gray400,
                    ),
                  );
                },
              ),
            ),

            // Documents list
            Expanded(
              child: ValueListenableBuilder<Box<PdfDocument>>(
                valueListenable: Hive.box<PdfDocument>(StorageService.pdfDocumentsBox).listenable(),
                builder: (context, box, _) {
                  final docs = _getFilteredDocuments();
                  if (docs.isEmpty) {
                    return _buildEmptyState(isDark);
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: docs.length,
                    itemBuilder: (context, index) => _buildDocumentCard(docs[index], isDark),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: BottomNavItem.library,
        onTap: _onNavItemTapped,
      ),
    );
  }

  Widget _sortMenuItem(String label, String value, bool isDark) {
    final isSelected = _sortBy == value;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? AppColors.primaryOf(context) : (isDark ? Colors.white : AppColors.textPrimary),
            ),
          ),
        ),
        if (isSelected)
          Icon(Icons.check, size: 18, color: AppColors.primaryOf(context)),
      ],
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 72,
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No PDFs yet',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade400 : AppColors.gray400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Import PDFs from your device',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _importDocument,
            icon: const Icon(Icons.add),
            label: Text(
              'Import PDF',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOf(context),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(PdfDocument doc, bool isDark) {
    final fileSize = _formatFileSize(doc.filePath);
    final lastRead = _formatDate(doc.lastReadAt);
    final ext = doc.title.split('.').last.toUpperCase();
    final progress = (doc.progress * 100).toInt();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openDocument(doc),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF242424) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
              ),
            ),
            child: Row(
              children: [
                // Thumbnail or File icon
                Container(
                  width: 48,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _getExtColor(ext).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: doc.imageUrl.isNotEmpty && File(doc.imageUrl).existsSync()
                        ? Image.file(
                            File(doc.imageUrl),
                            fit: BoxFit.cover,
                            width: 48,
                            height: 56,
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _getExtIcon(ext),
                                color: _getExtColor(ext),
                                size: 24,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ext,
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: _getExtColor(ext),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 14),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.title,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (fileSize.isNotEmpty) ...[
                            Text(
                              fileSize,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                              ),
                            ),
                            Text(
                              '  •  ',
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                            ),
                          ],
                          Text(
                            lastRead.isNotEmpty ? lastRead : 'Never opened',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      if (doc.progress > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: doc.progress,
                                  backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                                  color: AppColors.primaryOf(context),
                                  minHeight: 4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$progress%',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),

                // More menu
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'open') _openDocument(doc);
                    if (v == 'delete') _deleteDocument(doc);
                  },
                  icon: Icon(
                    Icons.more_vert,
                    size: 20,
                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                  ),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'open', child: Text('Open')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getExtColor(String ext) {
    switch (ext) {
      case 'PDF':
        return Colors.red.shade600;
      case 'EPUB':
        return Colors.teal.shade600;
      case 'DOC':
      case 'DOCX':
        return Colors.blue.shade700;
      case 'TXT':
        return Colors.grey.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getExtIcon(String ext) {
    switch (ext) {
      case 'PDF':
        return Icons.picture_as_pdf;
      case 'EPUB':
        return Icons.menu_book;
      case 'DOC':
      case 'DOCX':
        return Icons.description;
      case 'TXT':
        return Icons.article;
      default:
        return Icons.insert_drive_file;
    }
  }
}

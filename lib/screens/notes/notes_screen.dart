import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../theme/app_colors.dart';
import '../../utils/toast_helper.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _initNotesBox();
  }

  Future<void> _initNotesBox() async {
    if (!Hive.isBoxOpen('notes')) {
      await Hive.openBox('notes');
    }
    setState(() {});
  }

  List<Map<String, dynamic>> _getNotes() {
    if (!Hive.isBoxOpen('notes')) return [];
    final box = Hive.box('notes');
    final notes = <Map<String, dynamic>>[];
    for (var key in box.keys) {
      final note = box.get(key);
      if (note is Map) {
        final map = Map<String, dynamic>.from(note);
        map['key'] = key;
        if (_searchQuery.isEmpty ||
            (map['title'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (map['content'] ?? '').toString().toLowerCase().contains(_searchQuery.toLowerCase())) {
          notes.add(map);
        }
      }
    }
    notes.sort((a, b) {
      final aTime = DateTime.tryParse(a['updatedAt'] ?? '') ?? DateTime(1970);
      final bTime = DateTime.tryParse(b['updatedAt'] ?? '') ?? DateTime(1970);
      return bTime.compareTo(aTime);
    });
    return notes;
  }

  void _createNote() {
    _showNoteEditor(null);
  }

  void _editNote(Map<String, dynamic> note) {
    _showNoteEditor(note);
  }

  void _deleteNote(dynamic key) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Hive.box('notes').delete(key);
              Navigator.pop(ctx);
              setState(() {});
              ToastHelper.showSuccess('Note deleted');
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showNoteEditor(Map<String, dynamic>? existingNote) {
    final titleController = TextEditingController(text: existingNote?['title'] ?? '');
    final contentController = TextEditingController(text: existingNote?['content'] ?? '');
    final isEditing = existingNote != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _NoteEditorPage(
          titleController: titleController,
          contentController: contentController,
          isEditing: isEditing,
          isDark: isDark,
          onSave: () {
            final title = titleController.text.trim();
            final content = contentController.text.trim();
            if (title.isEmpty && content.isEmpty) {
              ToastHelper.showWarning('Note is empty');
              return;
            }
            final now = DateTime.now().toIso8601String();
            final noteData = {
              'title': title.isEmpty ? 'Untitled' : title,
              'content': content,
              'updatedAt': now,
              'createdAt': existingNote?['createdAt'] ?? now,
            };
            if (isEditing) {
              Hive.box('notes').put(existingNote['key'], noteData);
            } else {
              Hive.box('notes').add(noteData);
            }
            Navigator.pop(context);
            setState(() {});
            ToastHelper.showSuccess(isEditing ? 'Note updated' : 'Note created');
          },
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notes = _getNotes();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios),
          color: isDark ? Colors.white : AppColors.textPrimary,
        ),
        title: Text(
          'Notes',
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _createNote,
            icon: Icon(Icons.add, color: AppColors.primaryOf(context)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search notes...',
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

            // Notes list
            Expanded(
              child: notes.isEmpty
                  ? _buildEmptyState(isDark)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: notes.length,
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return _buildNoteCard(note, isDark);
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNote,
        backgroundColor: AppColors.primaryOf(context),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 72,
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No notes yet',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade400 : AppColors.gray400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to create your first note',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(Map<String, dynamic> note, bool isDark) {
    final title = note['title'] ?? 'Untitled';
    final content = note['content'] ?? '';
    final updatedAt = _formatDate(note['updatedAt']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _editNote(note),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF242424) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Note icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryOf(context).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.description_outlined,
                    color: AppColors.primaryOf(context),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (content.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          content,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: isDark ? Colors.grey.shade400 : AppColors.gray400,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        updatedAt,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Delete
                IconButton(
                  onPressed: () => _deleteNote(note['key']),
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen note editor page
class _NoteEditorPage extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController contentController;
  final bool isEditing;
  final bool isDark;
  final VoidCallback onSave;

  const _NoteEditorPage({
    required this.titleController,
    required this.contentController,
    required this.isEditing,
    required this.isDark,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios),
          color: isDark ? Colors.white : AppColors.textPrimary,
        ),
        title: Text(
          isEditing ? 'Edit Note' : 'New Note',
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: onSave,
            child: Text(
              'Save',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryOf(context),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Title field
              TextField(
                controller: titleController,
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Title',
                  hintStyle: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade500,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              Divider(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                height: 24,
              ),
              // Content field
              Expanded(
                child: TextField(
                  controller: contentController,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                    height: 1.6,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Start writing...',
                    hintStyle: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

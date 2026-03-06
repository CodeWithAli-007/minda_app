import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../models/activity.dart';
import '../../services/storage_service.dart';
import '../../utils/toast_helper.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Set<String> _readIds = {};
  String _selectedTab = 'all';

  @override
  void initState() {
    super.initState();
    _loadReadIds();
  }

  void _loadReadIds() {
    final box = Hive.box(StorageService.preferencesBox);
    final saved = box.get('read_notification_ids');
    if (saved is List) {
      _readIds.addAll(saved.cast<String>());
    }
  }

  Future<void> _markAsRead(String id) async {
    _readIds.add(id);
    final box = Hive.box(StorageService.preferencesBox);
    await box.put('read_notification_ids', _readIds.toList());
    setState(() {});
  }

  Future<void> _markAllAsRead() async {
    final notifications = _buildNotifications();
    for (final n in notifications) {
      _readIds.add(n.id);
    }
    final box = Hive.box(StorageService.preferencesBox);
    await box.put('read_notification_ids', _readIds.toList());
    setState(() {});
    ToastHelper.showSuccess('All marked as read');
  }

  Future<void> _clearAll() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Notifications'),
        content: const Text('This will clear all activity history and notifications.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await StorageService.clearAllActivities();
              _readIds.clear();
              final box = Hive.box(StorageService.preferencesBox);
              await box.put('read_notification_ids', <String>[]);
              if (mounted) {
                setState(() {});
                ToastHelper.showSuccess('All notifications cleared');
              }
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  List<_NotificationItem> _buildNotifications() {
    final items = <_NotificationItem>[];

    // Activity-based notifications
    final activities = StorageService.getAllActivities(limit: 50);
    for (final act in activities) {
      items.add(_NotificationItem(
        id: 'act_${act.id}',
        title: act.title,
        body: act.subtitle,
        time: act.createdAt,
        type: _NotifType.activity,
        icon: _activityIcon(act.type),
        iconColor: _activityColor(act.type),
      ));
    }

    // Document import notifications
    final docs = StorageService.getAllPdfDocuments();
    for (final doc in docs) {
      items.add(_NotificationItem(
        id: 'import_${doc.id}',
        title: 'Document imported',
        body: doc.title,
        time: doc.lastReadAt ?? DateTime.now(),
        type: _NotifType.docImport,
        icon: Icons.file_download_done,
        iconColor: Colors.green.shade600,
      ));
      // Reading milestone notifications
      if (doc.progress >= 1.0) {
        items.add(_NotificationItem(
          id: 'done_${doc.id}',
          title: 'Reading complete!',
          body: 'You finished reading ${doc.title}',
          time: doc.lastReadAt ?? DateTime.now(),
          type: _NotifType.milestone,
          icon: Icons.emoji_events,
          iconColor: Colors.amber.shade600,
        ));
      } else if (doc.progress >= 0.5) {
        items.add(_NotificationItem(
          id: 'half_${doc.id}',
          title: 'Halfway there!',
          body: 'You\'re 50%+ through ${doc.title}',
          time: doc.lastReadAt ?? DateTime.now(),
          type: _NotifType.milestone,
          icon: Icons.flag,
          iconColor: Colors.blue.shade600,
        ));
      }
    }

    // Note-based notifications
    if (Hive.isBoxOpen('notes')) {
      final box = Hive.box('notes');
      for (var key in box.keys) {
        final note = box.get(key);
        if (note is Map) {
          final title = (note['title'] ?? 'Untitled').toString();
          final createdAt =
              DateTime.tryParse((note['createdAt'] ?? '').toString()) ??
                  DateTime.now();
          items.add(_NotificationItem(
            id: 'note_$key',
            title: 'Note created',
            body: title,
            time: createdAt,
            type: _NotifType.note,
            icon: Icons.sticky_note_2,
            iconColor: Colors.amber.shade700,
          ));
        }
      }
    }

    // Sort by time
    items.sort((a, b) => b.time.compareTo(a.time));
    return items;
  }

  List<_NotificationItem> _getFilteredNotifications() {
    final all = _buildNotifications();
    if (_selectedTab == 'unread') {
      return all.where((n) => !_readIds.contains(n.id)).toList();
    }
    return all;
  }

  int get _unreadCount {
    final all = _buildNotifications();
    return all.where((n) => !_readIds.contains(n.id)).length;
  }

  IconData _activityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.annotation:
        return Icons.edit_note;
      case ActivityType.signature:
        return Icons.verified;
      case ActivityType.upload:
        return Icons.cloud_upload;
      case ActivityType.download:
        return Icons.cloud_download;
      case ActivityType.delete:
        return Icons.delete;
    }
  }

  Color _activityColor(ActivityType type) {
    switch (type) {
      case ActivityType.annotation:
        return AppColors.primary;
      case ActivityType.signature:
        return Colors.green.shade500;
      case ActivityType.upload:
        return Colors.amber.shade500;
      case ActivityType.download:
        return Colors.blue.shade500;
      case ActivityType.delete:
        return Colors.red.shade500;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(time);
  }

  // --- UI ---

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notifications = _getFilteredNotifications();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            _buildTopBar(isDark),

            // Tabs
            _buildTabs(isDark),

            // Notifications list
            Expanded(
              child: notifications.isEmpty
                  ? _buildEmptyState(isDark)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: notifications.length,
                      itemBuilder: (_, i) =>
                          _buildNotificationCard(notifications[i], isDark),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
            child: Text(
              'Notifications',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: Text(
                'Read all',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryOf(context),
                ),
              ),
            ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert,
                size: 22,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
            onSelected: (v) {
              if (v == 'clear') _clearAll();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'clear',
                child: Text('Clear all notifications'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _buildTab('All', 'all', isDark),
          const SizedBox(width: 8),
          _buildTab('Unread ($_unreadCount)', 'unread', isDark),
        ],
      ),
    );
  }

  Widget _buildTab(String label, String value, bool isDark) {
    final isSelected = _selectedTab == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryOf(context)
              : (isDark ? const Color(0xFF2a2a2a) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.grey.shade300 : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _selectedTab == 'unread'
                ? Icons.done_all
                : Icons.notifications_none,
            size: 56,
            color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
          ),
          const SizedBox(height: 14),
          Text(
            _selectedTab == 'unread'
                ? 'All caught up!'
                : 'No notifications yet',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _selectedTab == 'unread'
                ? 'You\'ve read all your notifications'
                : 'Notifications will appear as you use the app',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(_NotificationItem item, bool isDark) {
    final isRead = _readIds.contains(item.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _markAsRead(item.id),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isRead
                  ? (isDark ? const Color(0xFF222222) : Colors.white)
                  : (isDark
                      ? AppColors.primaryOf(context).withValues(alpha: 0.08)
                      : AppColors.primaryOf(context).withValues(alpha: 0.04)),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isRead
                    ? (isDark ? Colors.grey.shade800 : Colors.grey.shade100)
                    : AppColors.primaryOf(context).withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: item.iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, color: item.iconColor, size: 20),
                ),
                const SizedBox(width: 12),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight:
                                    isRead ? FontWeight.w500 : FontWeight.w600,
                                color: isDark
                                    ? (isRead
                                        ? Colors.grey.shade400
                                        : Colors.white)
                                    : (isRead
                                        ? Colors.grey.shade600
                                        : AppColors.textPrimary),
                              ),
                            ),
                          ),
                          Text(
                            _formatTime(item.time),
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.body,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: isDark
                              ? Colors.grey.shade500
                              : Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Unread dot
                if (!isRead)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 4),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.primaryOf(context),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Models ---

enum _NotifType { activity, docImport, milestone, note }

class _NotificationItem {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final _NotifType type;
  final IconData icon;
  final Color iconColor;

  _NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    required this.icon,
    required this.iconColor,
  });
}

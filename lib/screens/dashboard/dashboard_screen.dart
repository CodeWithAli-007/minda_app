import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:file_picker/file_picker.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../models/pdf_document.dart';
import '../../models/activity.dart';
import '../../models/user_data.dart';
import '../../services/storage_service.dart';
import '../../utils/toast_helper.dart';
import '../settings/settings_screen.dart';
import '../tools/tools_screen.dart';
import '../library/library_screen.dart';
import '../pdf_viewer/pdf_viewer_screen.dart';
import '../search/search_screen.dart';
import '../notifications/notifications_screen.dart';
import '../games/games_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _initializeSampleData();
    // Generate thumbnails for any existing PDFs that are missing them
    StorageService.generateMissingThumbnails().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _initializeSampleData() {
    // Initialize user data if not exists
    if (StorageService.getCurrentUser() == null) {
      final user = UserData(
        id: '1',
        name: 'Alex',
        email: 'alex@example.com',
        avatarUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuCrpYPYEtcmNXg9YBnto6g_GVN6Z8L-XWpqa9zT7HHs5cg8ldBJ4XdXxgSNF5Rh9s3qU_jutAXcVF8BZgF_b_nECYFkdcg30exrCOe-ud4eqZ_3RcxucUVjEcrnRGkyrGwjtmRs96gZa6B7jvGSrupDL-LEehEQOhtB5I5NAyn0xplPqYp4_KO7IpONKXYk7yUFygAl1np0trcoFH4EyoqKBXJlHNXKeuc7eMoyDmu8EI_e9BTDs8wXHZGZlLuGRY8C8XN4IEYYMwEF',
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
      StorageService.saveUserData(user);
    }

    // Initialize sample PDF documents if empty
    if (StorageService.getAllPdfDocuments().isEmpty) {
      final documents = [
        PdfDocument(
          id: '1',
          title: 'Project_Proposal_v2.pdf',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBAC9fvnX8cBqfJC6qW63iYZEuoplokI2nm71h6jnQLzRLnHpOqVgqOeoFh-tCz-RL62BsQ2gfQec3hudv0bSNPq3mJUkp1X5mi8CCj55QRjoL6lVL-40YolURtBauc2ad7P4kmpWwrv9tLM-TOqevNnlAPYWamcVmXplYC8p0abBCEEx9-lxdETlo_RxNCEjkbmIJjR0iBtI5rsw6rjE_qOKVcS8gdr0Cl2gz02FwhuO_VlI_4cosvNBdL7GvzPXaIawsZLy88-Q0m',
          progress: 0.65,
          lastReadAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        PdfDocument(
          id: '2',
          title: 'Quarterly_Financial_Review.pdf',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDK-Sd-3SinkJxQp33tJ5e8JSiNpk9dGihKCZOy02z25SoNWDC_JkFM_7Z0RlYzzI_9J1eDFa1Tti-vmBuUZM6_bT_u8lyqOkW_soNCsHz6DZD3g88nTpPF2ShlElaWHsi5J3g821zF120_A5WuIVr4tVRWJpaz4ryoE888fmURJUFT0NOb9qDVU0JLb6RqPxpcdZbX5U1gd3wUACUo80bmkLQI5t5XWFQDNHORXErksXQ17SRBRT_wff8Ff6YiM0ggJDul_RDuP_U7',
          progress: 0.12,
          lastReadAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];

      for (var doc in documents) {
        StorageService.savePdfDocument(doc);
      }
    }

    // Initialize sample activities if empty
    if (StorageService.getAllActivities().isEmpty) {
      final activities = [
        Activity(
          id: '1',
          title: 'Research_Notes.pdf',
          subtitle: 'You added 3 annotations',
          createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
          type: ActivityType.annotation,
          documentId: '1',
        ),
        Activity(
          id: '2',
          title: 'Invoice_Signed.pdf',
          subtitle: 'Digital signature applied',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          type: ActivityType.signature,
          documentId: '2',
        ),
        Activity(
          id: '3',
          title: 'Annual_Budget_Draft.pdf',
          subtitle: 'Uploaded to iCloud',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          type: ActivityType.upload,
          documentId: '3',
        ),
      ];

      for (var activity in activities) {
        StorageService.saveActivity(activity);
      }
    }
  }

  void _onNavItemTapped(BottomNavItem item) {
    // Handle navigation logic
    if (item == BottomNavItem.settings) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const SettingsScreen(),
        ),
      );
    } else if (item == BottomNavItem.library) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const LibraryScreen()),
      );
    } else if (item == BottomNavItem.tools) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ToolsScreen()),
      );
    } else if (item == BottomNavItem.add) {
      _importDocument();
    }
  }

  Future<void> _importDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );
      if (result == null || !mounted) return;
      int imported = 0;
      for (final file in result.files) {
        if (file.path != null) {
          final doc = await StorageService.importPdfDocument(file.path!);
          if (doc != null) imported++;
        }
      }
      if (mounted && imported > 0) {
        setState(() {});
        ToastHelper.showSuccess('$imported PDF${imported > 1 ? 's' : ''} imported');
      }
    } catch (_) {
      ToastHelper.showError('Failed to pick files');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1c23) : Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top App Bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1a1c23).withValues(alpha: 0.8)
                          : Colors.white.withValues(alpha: 0.8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // User Profile Section
                        ValueListenableBuilder<Box<UserData>>(
                          valueListenable: Hive.box<UserData>(StorageService.userDataBox).listenable(),
                          builder: (context, box, _) {
                            final user = StorageService.getCurrentUser();
                            final greeting = _getGreeting();
                            
                            return Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOf(context).withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.primaryOf(context).withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.grey.shade300,
                                    ),
                                    child: ClipOval(
                                      child: user?.avatarUrl != null && user!.avatarUrl!.startsWith('http')
                                          ? Image.network(user.avatarUrl!, fit: BoxFit.cover, width: 40, height: 40,
                                              errorBuilder: (_, __, ___) => Icon(Icons.person, color: Colors.grey.shade600, size: 22))
                                          : user?.avatarUrl != null && File(user!.avatarUrl!).existsSync()
                                              ? Image.file(File(user.avatarUrl!), fit: BoxFit.cover, width: 40, height: 40)
                                              : Icon(Icons.person, color: Colors.grey.shade600, size: 22),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      greeting,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: isDark
                                            ? Colors.grey.shade400
                                            : Colors.grey.shade500,
                                      ),
                                    ),
                                    Text(
                                      user?.name ?? 'User',
                                      style: GoogleFonts.inter(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white : AppColors.textPrimary,
                                        letterSpacing: -0.5,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),
                        // Action Buttons
                        Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                      builder: (_) => const SearchScreen()),
                                );
                              },
                              icon: Icon(
                                Icons.search,
                                color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.transparent,
                              ),
                            ),
                            Stack(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const NotificationsScreen()),
                                    ).then((_) {
                                      if (mounted) setState(() {});
                                    });
                                  },
                                  icon: Icon(
                                    Icons.notifications,
                                    color: isDark ? Colors.white : AppColors.textPrimary,
                                  ),
                                  style: IconButton.styleFrom(
                                    backgroundColor: isDark
                                        ? Colors.grey.shade800
                                        : Colors.grey.shade100,
                                  ),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryOf(context),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isDark
                                            ? const Color(0xFF1a1c23)
                                            : Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Continue Reading Section
                  _buildContinueReadingSection(isDark),

                  // Quick Actions Section
                  _buildQuickActionsSection(isDark),

                  // Recent Activity Section
                  _buildRecentActivitySection(isDark),

                ],
              ),
            ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: BottomNavItem.home,
        onTap: _onNavItemTapped,
      ),
    );
  }

  Widget _buildContinueReadingSection(bool isDark) {
    return ValueListenableBuilder<Box<PdfDocument>>(
      valueListenable: Hive.box<PdfDocument>(StorageService.pdfDocumentsBox).listenable(),
      builder: (context, box, _) {
        final allDocuments = StorageService.getAllPdfDocuments()
            .where((d) => d.title.toLowerCase().endsWith('.pdf'))
            .toList();

        if (allDocuments.isEmpty) {
          return _buildEmptyDocumentsState(isDark);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your PDFs',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LibraryScreen()),
                      );
                    },
                    child: Text(
                      'View All',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryOf(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 220,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: allDocuments.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(
                        right: index < allDocuments.length - 1 ? 16 : 0),
                    child: _buildReadingCard(
                      document: allDocuments[index],
                      isDark: isDark,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyDocumentsState(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF242424) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.menu_book_rounded,
              size: 48,
              color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'No PDFs yet',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Import PDFs to start reading',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _importDocument,
              icon: const Icon(Icons.add, size: 18),
              label: Text(
                'Import PDF',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOf(context),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingCard({
    required PdfDocument document,
    required bool isDark,
  }) {
    final ext = document.title.split('.').last.toUpperCase();
    final progress = (document.progress * 100).toInt();
    final pageInfo = document.lastPage != null &&
            document.pageCount != null &&
            document.pageCount! > 0
        ? 'Page ${document.lastPage} of ${document.pageCount}'
        : document.pageCount != null && document.pageCount! > 0
            ? '${document.pageCount} pages'
            : 'Not opened yet';

    // Check if thumbnail exists
    final hasThumbnail = document.imageUrl.isNotEmpty &&
        File(document.imageUrl).existsSync();

    return GestureDetector(
      onTap: () {
        if (document.filePath != null &&
            File(document.filePath!).existsSync() &&
            document.title.toLowerCase().endsWith('.pdf')) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PdfViewerScreen(document: document),
            ),
          ).then((_) {
            if (mounted) setState(() {});
          });
        }
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF242424) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail / cover area
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _getExtColor(ext).withValues(alpha: isDark ? 0.12 : 0.06),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: hasThumbnail
                    ? Image.file(
                        File(document.imageUrl),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 120,
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getExtIcon(ext),
                              size: 36,
                              color: _getExtColor(ext).withValues(alpha: 0.6),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getExtColor(ext).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                ext,
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: _getExtColor(ext),
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),

            // Info section
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      document.title,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pageInfo,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                      ),
                    ),
                    const Spacer(),
                    // Progress bar + percentage aligned together
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: document.progress.clamp(0.0, 1.0),
                              backgroundColor: isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade200,
                              color: document.progress > 0
                                  ? AppColors.primaryOf(context)
                                  : (isDark
                                      ? Colors.grey.shade700
                                      : Colors.grey.shade300),
                              minHeight: 4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$progress%',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: document.progress > 0
                                ? AppColors.primaryOf(context)
                                : (isDark
                                    ? Colors.grey.shade500
                                    : Colors.grey.shade400),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getExtColor(String ext) {
    switch (ext) {
      case 'PDF': return Colors.red.shade600;
      case 'EPUB': return Colors.teal.shade600;
      case 'DOC': case 'DOCX': return Colors.blue.shade700;
      case 'TXT': return Colors.grey.shade600;
      default: return Colors.grey.shade600;
    }
  }

  IconData _getExtIcon(String ext) {
    switch (ext) {
      case 'PDF': return Icons.picture_as_pdf;
      case 'EPUB': return Icons.menu_book;
      case 'DOC': case 'DOCX': return Icons.description;
      case 'TXT': return Icons.article;
      default: return Icons.insert_drive_file;
    }
  }

  Widget _buildQuickActionsSection(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.sports_esports_outlined,
                  label: 'Games',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const GamesScreen(),
                      ),
                    );
                  },
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.smart_toy_outlined,
                  label: 'AI Assistant',
                  onTap: () {
                    ToastHelper.showInfo('AI Assistant coming soon!');
                  },
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryOf(context).withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primaryOf(context).withValues(alpha: 0.1),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: AppColors.primaryOf(context),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection(bool isDark) {
    return ValueListenableBuilder<Box<Activity>>(
      valueListenable: Hive.box<Activity>(StorageService.activitiesBox).listenable(),
      builder: (context, box, _) {
        final activities = StorageService.getRecentActivities(limit: 10);
        
        if (activities.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activity',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
              IconButton(
                onPressed: () {
                  ToastHelper.showInfo('More options coming soon!');
                },
                icon: Icon(
                  Icons.more_horiz,
                  color: Colors.grey.shade400,
                  size: 24,
                ),
              ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                children: activities.asMap().entries.map((entry) {
                  final index = entry.key;
                  final activity = entry.value;
                  return _buildActivityItem(
                    activity: activity,
                    isDark: isDark,
                    isLast: index == activities.length - 1,
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActivityItem({
    required Activity activity,
    required bool isDark,
    bool isLast = false,
  }) {
    IconData icon;
    Color iconColor;

    switch (activity.type) {
      case ActivityType.annotation:
        icon = Icons.edit_note;
        iconColor = AppColors.primaryOf(context);
        break;
      case ActivityType.signature:
        icon = Icons.verified;
        iconColor = Colors.green.shade500;
        break;
      case ActivityType.upload:
        icon = Icons.cloud_upload;
        iconColor = Colors.amber.shade500;
        break;
      case ActivityType.download:
        icon = Icons.cloud_download;
        iconColor = Colors.blue.shade500;
        break;
      case ActivityType.delete:
        icon = Icons.delete;
        iconColor = Colors.red.shade500;
        break;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade100,
              ),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        activity.title,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      activity.timeAgo,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  activity.subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }
}

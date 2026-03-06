import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../models/user_data.dart';
import '../../services/storage_service.dart';
import '../../utils/toast_helper.dart';
import '../../providers/theme_provider.dart';
import '../login/login_screen.dart';
import '../profile/profile_edit_screen.dart';
import '../tools/tools_screen.dart';
import '../library/library_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  BottomNavItem _currentNavItem = BottomNavItem.settings;
  bool _darkModeEnabled = false;
  bool _notificationsEnabled = true;
  bool _cloudSyncEnabled = true;
  String _defaultView = 'Continuous';

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadSettings();
  }

  void _loadSettings() {
    // Load dark mode state from app theme preference
    final provider = ThemeModeProvider.of(context);
    final mode = provider?.themeMode ?? ThemeMode.light;
    setState(() {
      _darkModeEnabled = mode == ThemeMode.dark;
    });
  }

  void _onNavItemTapped(BottomNavItem item) {
    setState(() {
      _currentNavItem = item;
    });
    if (item == BottomNavItem.home) {
      Navigator.of(context).pop();
    } else if (item == BottomNavItem.settings) {
      // Already on Settings, do nothing
    } else if (item == BottomNavItem.tools) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ToolsScreen()),
      );
    } else if (item == BottomNavItem.library) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LibraryScreen()),
      );
    } else {
      Navigator.of(context).pop();
      ToastHelper.showInfo('Add document feature coming soon!');
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Log Out'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await StorageService.logout();
                if (mounted) {
                  ToastHelper.showInfo('Logged out successfully');
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
              child: const Text(
                'Log Out',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      body: SafeArea(
        child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top App Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1a1a1a).withValues(alpha: 0.8)
                          : const Color(0xFFf8f9fa).withValues(alpha: 0.8),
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
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.arrow_back_ios),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Settings',
                          style: GoogleFonts.inter(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(width: 40), // Spacer for balance
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Account Section
                        _buildSection(
                          title: 'Account',
                          children: [
                            ValueListenableBuilder<Box<UserData>>(
                              valueListenable: Hive.box<UserData>(StorageService.userDataBox).listenable(),
                              builder: (context, box, _) {
                                final user = StorageService.getCurrentUser();
                                return _buildProfileRow(
                                  name: user?.name ?? 'User',
                                  email: user?.email ?? 'user@example.com',
                                  avatarUrl: user?.avatarUrl,
                                  isDark: isDark,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const ProfileEditScreen(),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                            _buildDivider(isDark),
                            _buildSettingRow(
                              icon: Icons.auto_awesome,
                              title: 'Subscription Plan',
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Pro Plan',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.primaryOf(context),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey.shade400,
                                    size: 20,
                                  ),
                                ],
                              ),
                              onTap: () {
                                ToastHelper.showInfo('Subscription management coming soon!');
                              },
                              isDark: isDark,
                            ),
                          ],
                          isDark: isDark,
                        ),

                        // Preferences Section
                        _buildSection(
                          title: 'Preferences',
                          children: [
                            _buildToggleRow(
                              icon: Icons.dark_mode,
                              title: 'Dark Mode',
                              value: _darkModeEnabled,
                              onChanged: (value) {
                                final provider = ThemeModeProvider.of(context);
                                if (provider != null) {
                                  provider.onThemeModeChanged(
                                    value ? ThemeMode.dark : ThemeMode.light,
                                  );
                                  setState(() {
                                    _darkModeEnabled = value;
                                  });
                                  ToastHelper.showSuccess(
                                    value ? 'Dark mode enabled' : 'Light mode enabled',
                                  );
                                }
                              },
                              isDark: isDark,
                            ),
                            _buildDivider(isDark),
                            _buildSettingRow(
                              icon: Icons.menu_book,
                              title: 'Default View',
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _defaultView,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: isDark ? Colors.grey.shade400 : AppColors.gray400,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.unfold_more,
                                    color: Colors.grey.shade400,
                                    size: 20,
                                  ),
                                ],
                              ),
                              onTap: () {
                                _showDefaultViewDialog(isDark);
                              },
                              isDark: isDark,
                            ),
                            _buildDivider(isDark),
                            _buildToggleRow(
                              icon: Icons.notifications,
                              title: 'Notifications',
                              value: _notificationsEnabled,
                              onChanged: (value) {
                                setState(() {
                                  _notificationsEnabled = value;
                                });
                                ToastHelper.showSuccess(
                                  value ? 'Notifications enabled' : 'Notifications disabled',
                                );
                              },
                              isDark: isDark,
                            ),
                          ],
                          isDark: isDark,
                        ),

                        // Storage Section
                        _buildSection(
                          title: 'Storage',
                          children: [
                            _buildToggleRowWithSubtitle(
                              icon: Icons.cloud_sync,
                              title: 'Cloud Sync',
                              subtitle: 'Last synced 2 mins ago',
                              value: _cloudSyncEnabled,
                              onChanged: (value) {
                                setState(() {
                                  _cloudSyncEnabled = value;
                                });
                                ToastHelper.showSuccess(
                                  value ? 'Cloud sync enabled' : 'Cloud sync disabled',
                                );
                              },
                              isDark: isDark,
                            ),
                            _buildDivider(isDark),
                            _buildSettingRow(
                              icon: Icons.delete_sweep,
                              title: 'Clear Cache',
                              subtitle: '124.5 MB available to free up',
                              trailing: null,
                              onTap: () {
                                _showClearCacheDialog(isDark);
                              },
                              isDark: isDark,
                              iconColor: Colors.red.shade500,
                              iconBackgroundColor: Colors.red.shade100,
                            ),
                          ],
                          isDark: isDark,
                        ),

                        // Support Section
                        _buildSection(
                          title: 'Support',
                          children: [
                            _buildSettingRow(
                              icon: Icons.help_center,
                              title: 'Help Center',
                              trailing: Icon(
                                Icons.open_in_new,
                                color: Colors.grey.shade400,
                                size: 20,
                              ),
                              onTap: () {
                                ToastHelper.showInfo('Help center coming soon!');
                              },
                              isDark: isDark,
                            ),
                            _buildDivider(isDark),
                            _buildSettingRow(
                              icon: Icons.info,
                              title: 'About',
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'v2.4.0',
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: isDark ? Colors.grey.shade400 : AppColors.gray400,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey.shade400,
                                    size: 20,
                                  ),
                                ],
                              ),
                              onTap: () {
                                ToastHelper.showInfo('IndigoPDF v2.4.0\nDesigned for Focus. Minimalist Reader © 2024');
                              },
                              isDark: isDark,
                            ),
                          ],
                          isDark: isDark,
                        ),

                        // Logout Button
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _handleLogout,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isDark
                                  ? const Color(0xFF242424)
                                  : Colors.white,
                              foregroundColor: Colors.red.shade500,
                              side: BorderSide(
                                color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Log Out',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        // Footer
                        Padding(
                          padding: const EdgeInsets.only(top: 24, bottom: 24),
                          child: Text(
                            'Minda © 2026',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: isDark ? Colors.grey.shade500 : AppColors.gray400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _currentNavItem,
        onTap: _onNavItemTapped,
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8, top: 32),
          child: Text(
            title.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.grey.shade400 : AppColors.gray400,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF242424) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileRow({
    required String name,
    required String email,
    String? avatarUrl,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryOf(context).withValues(alpha: 0.1),
                  width: 2,
                ),
                color: avatarUrl == null ? Colors.grey.shade300 : null,
              ),
              child: ClipOval(
                child: avatarUrl != null && avatarUrl.startsWith('http')
                    ? Image.network(avatarUrl, fit: BoxFit.cover, width: 56, height: 56,
                        errorBuilder: (_, __, ___) => Icon(Icons.person, color: Colors.grey.shade600, size: 28))
                    : avatarUrl != null && File(avatarUrl).existsSync()
                        ? Image.file(File(avatarUrl), fit: BoxFit.cover, width: 56, height: 56)
                        : Icon(Icons.person, color: Colors.grey.shade600, size: 28),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.grey.shade400 : AppColors.gray400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingRow({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
    required bool isDark,
    Color? iconColor,
    Color? iconBackgroundColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBackgroundColor ?? AppColors.primaryOf(context).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: iconColor ?? AppColors.primaryOf(context),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : AppColors.gray400,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildToggleRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryOf(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryOf(context),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.normal,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primaryOf(context),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRowWithSubtitle({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryOf(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryOf(context),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isDark ? Colors.grey.shade400 : AppColors.gray400,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primaryOf(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
      ),
    );
  }

  void _showDefaultViewDialog(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF242424) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Default View',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              _buildViewOption('Continuous', isDark),
              _buildViewOption('Single Page', isDark),
              _buildViewOption('Two Page', isDark),
            ],
          ),
        );
      },
    );
  }

  Widget _buildViewOption(String option, bool isDark) {
    final isSelected = _defaultView == option;
    return ListTile(
      title: Text(
        option,
        style: GoogleFonts.inter(
          fontSize: 16,
          color: isDark ? Colors.white : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check,
              color: AppColors.primaryOf(context),
            )
          : null,
      onTap: () {
        setState(() {
          _defaultView = option;
        });
        Navigator.pop(context);
        ToastHelper.showSuccess('Default view set to $option');
      },
    );
  }

  void _showClearCacheDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF242424) : Colors.white,
          title: Text(
            'Clear Cache',
            style: GoogleFonts.inter(
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          content: Text(
            'This will free up 124.5 MB of storage. This action cannot be undone.',
            style: GoogleFonts.inter(
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ToastHelper.showSuccess('Cache cleared successfully!');
              },
              child: Text(
                'Clear',
                style: GoogleFonts.inter(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

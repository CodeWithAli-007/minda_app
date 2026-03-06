import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

enum BottomNavItem {
  home,
  library,
  add,
  tools,
  settings,
}

class CustomBottomNavigationBar extends StatelessWidget {
  final BottomNavItem currentIndex;
  final Function(BottomNavItem) onTap;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.backgroundDarkAlt1.withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            context: context,
            icon: Icons.home,
            label: 'Home',
            isSelected: currentIndex == BottomNavItem.home,
            onTap: () => onTap(BottomNavItem.home),
            isDark: isDark,
          ),
          _buildNavItem(
            context: context,
            icon: Icons.folder_open,
            label: 'Library',
            isSelected: currentIndex == BottomNavItem.library,
            onTap: () => onTap(BottomNavItem.library),
            isDark: isDark,
          ),
          // Center Add Button
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onTap(BottomNavItem.add),
                borderRadius: BorderRadius.circular(28),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primaryOf(context),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryOf(context).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
          _buildNavItem(
            context: context,
            icon: Icons.build,
            label: 'Tools',
            isSelected: currentIndex == BottomNavItem.tools,
            onTap: () => onTap(BottomNavItem.tools),
            isDark: isDark,
          ),
          _buildNavItem(
            context: context,
            icon: Icons.settings,
            label: 'Settings',
            isSelected: currentIndex == BottomNavItem.settings,
            onTap: () => onTap(BottomNavItem.settings),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 24,
                color: isSelected
                    ? AppColors.primaryOf(context)
                    : (isDark ? Colors.grey.shade500 : Colors.grey.shade400),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? AppColors.primaryOf(context)
                      : (isDark ? Colors.grey.shade500 : Colors.grey.shade400),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

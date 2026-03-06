import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import 'onboarding_screen_2.dart';
import '../login/login_screen.dart';

class OnboardingScreen1 extends StatelessWidget {
  final VoidCallback? onSkip;
  final VoidCallback? onNext;

  const OnboardingScreen1({
    super.key,
    this.onSkip,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDarkAlt1 : AppColors.backgroundLightAlt1,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
            // Top App Bar / Logo and Skip Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/minda_logo.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  TextButton(
                    onPressed: onSkip ?? () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Skip',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark 
                            ? Colors.grey.shade400 
                            : AppColors.gray400,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Main content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Illustration Area
                    Expanded(
                      child: Center(
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(
                            maxWidth: 400,
                            maxHeight: 300,
                          ),
                          decoration: BoxDecoration(
                            color: isDark 
                                ? Colors.grey.shade900 
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark 
                                  ? Colors.grey.shade800 
                                  : Colors.grey.shade100,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha:0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              // Folder Background
                              Positioned(
                                left: 8,
                                right: 8,
                                top: 32,
                                bottom: 16,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOf(context).withValues(alpha:0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.primaryOf(context).withValues(alpha:0.2),
                                    ),
                                  ),
                                  transform: Matrix4.rotationZ(-0.05),
                                ),
                              ),
                              
                              // Main Folder
                              Positioned(
                                left: 8,
                                right: 8,
                                top: 32,
                                bottom: 16,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isDark 
                                        ? Colors.grey.shade800 
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark 
                                          ? Colors.grey.shade700 
                                          : Colors.grey.shade100,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha:0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Folder header
                                      Row(
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryOf(context),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Container(
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: isDark 
                                                    ? Colors.grey.shade700 
                                                    : Colors.grey.shade200,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      
                                      // File items
                                      _buildFileItem(
                                        icon: Icons.description,
                                        color: AppColors.primaryOf(context),
                                        isDark: isDark,
                                      ),
                                      const SizedBox(height: 12),
                                      _buildFileItem(
                                        icon: Icons.description,
                                        color: AppColors.primaryOf(context),
                                        isDark: isDark,
                                      ),
                                      const SizedBox(height: 12),
                                      _buildFileItem(
                                        icon: Icons.description,
                                        color: Colors.grey.shade300,
                                        isDark: isDark,
                                        width: 0.5,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              
                              // Floating PDF Icon
                              Positioned(
                                top: -16,
                                right: -8,
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOf(context),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryOf(context).withValues(alpha:0.3),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  transform: Matrix4.rotationZ(0.2),
                                  child: const Icon(
                                    Icons.picture_as_pdf,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ),
                              
                              // Tag Decorative
                              Positioned(
                                bottom: 8,
                                left: -16,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark 
                                        ? Colors.grey.shade100 
                                        : Colors.grey.shade800,
                                    borderRadius: BorderRadius.circular(999),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha:0.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '#Research',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isDark 
                                          ? Colors.grey.shade900 
                                          : Colors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    // Text Content Block
                    Padding(
                      padding: const EdgeInsets.only(top: 40, bottom: 24),
                      child: Column(
                        children: [
                          Text(
                            'Organize Your Knowledge',
                            style: GoogleFonts.inter(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                              letterSpacing: -0.5,
                              height: 1.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              'Keep all your PDFs, notes, and research papers in one place. Categorize them with folders and tags for instant access.',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                                color: isDark 
                                    ? Colors.grey.shade400 
                                    : AppColors.textSecondary,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Footer Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
              child: Column(
                children: [
                  // Pagination Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.primaryOf(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade700 
                              : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade700 
                              : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  
                  // Primary Action Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onNext ?? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const OnboardingScreen2(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOf(context),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 24,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 4,
                        shadowColor: AppColors.primaryOf(context).withValues(alpha:0.3),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Next',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
              ],
            ),
            
            // Decorative top border
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 4,
                color: AppColors.primaryOf(context).withValues(alpha:0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileItem({
    required IconData icon,
    required Color color,
    required bool isDark,
    double width = 1.0,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 6,
            width: double.infinity * width,
            decoration: BoxDecoration(
              color: isDark 
                  ? Colors.grey.shade700 
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ],
    );
  }
}

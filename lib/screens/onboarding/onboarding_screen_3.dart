import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../register/register_screen.dart';
import '../login/login_screen.dart';

class OnboardingScreen3 extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onGetStarted;

  const OnboardingScreen3({
    super.key,
    this.onBack,
    this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDarkAlt3 : AppColors.backgroundLightAlt3,
      body: SafeArea(
        child: Column(
          children: [
            // Content Area
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Hero Illustration
                        SizedBox(
                          width: double.infinity,
                          height: 256,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Cloud Icon Background
                              Positioned(
                                child: Opacity(
                                  opacity: isDark ? 0.2 : 0.1,
                                  child: Icon(
                                    Icons.cloud,
                                    size: 160,
                                    color: AppColors.primaryOf(context),
                                  ),
                                ),
                              ),
                              
                              // Smartphone Outline
                              Positioned(
                                child: Container(
                                  width: 96,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    color: isDark 
                                        ? AppColors.backgroundDarkAlt3 
                                        : AppColors.backgroundLightAlt3,
                                    borderRadius: BorderRadius.circular(32),
                                    border: Border.all(
                                      color: AppColors.primaryOf(context),
                                      width: 4,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha:0.15),
                                        blurRadius: 20,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(4),
                                  child: Column(
                                    children: [
                                      // Notch
                                      Container(
                                        width: 32,
                                        height: 4,
                                        margin: const EdgeInsets.only(top: 8, bottom: 16),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryOf(context).withValues(alpha:0.2),
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                      
                                      // Screen content
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          child: Column(
                                            children: [
                                              Container(
                                                height: 8,
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryOf(context).withValues(alpha:0.1),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Container(
                                                height: 8,
                                                width: 96 * 0.75,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryOf(context).withValues(alpha:0.1),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              
                                              // Sync icon
                                              Icon(
                                                Icons.sync,
                                                color: AppColors.primaryOf(context),
                                                size: 24,
                                              ),
                                              const SizedBox(height: 4),
                                              Container(
                                                height: 4,
                                                width: 40,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primaryOf(context),
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              
                              // Floating Data Bits
                              Positioned(
                                right: 16,
                                top: 32,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOf(context),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryOf(context).withValues(alpha:0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.description,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                              
                              Positioned(
                                left: 24,
                                bottom: 48,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOf(context).withValues(alpha:0.3),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha:0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.edit,
                                    color: AppColors.primaryOf(context),
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // Text Content
                        Text(
                          'Sync Across Devices',
                          style: GoogleFonts.inter(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Your PDFs and annotations are automatically backed up and synced across all your devices in real-time.',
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
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Footer Area
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 16, 32, 48),
              child: Column(
                children: [
                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade700 
                              : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade700 
                              : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 24,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.primaryOf(context),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onGetStarted ?? () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const RegisterScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOf(context),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        shadowColor: AppColors.primaryOf(context).withValues(alpha:0.2),
                      ),
                      child: Text(
                        'Get Started',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

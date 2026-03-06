import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import 'onboarding_screen_3.dart';
import '../login/login_screen.dart';

class OnboardingScreen2 extends StatelessWidget {
  final VoidCallback? onSkip;
  final VoidCallback? onNext;

  const OnboardingScreen2({
    super.key,
    this.onSkip,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDarkAlt2 : AppColors.backgroundLightAlt2,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar / Skip Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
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
                        fontWeight: FontWeight.w600,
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
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Illustration Area
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: SizedBox(
                            width: double.infinity,
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Background decorative element
                                Positioned(
                                  child: Container(
                                    width: 288,
                                    height: 288,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryOf(context).withValues(alpha:0.05),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                
                                // Main document illustration
                                Positioned(
                                  child: Transform.rotate(
                                    angle: -0.035, // -2 degrees
                                    child: Container(
                                      width: 256,
                                      height: 320,
                                      decoration: BoxDecoration(
                                        color: isDark 
                                            ? Colors.grey.shade800 
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isDark 
                                              ? Colors.grey.shade700 
                                              : Colors.grey.shade100,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha:0.15),
                                            blurRadius: 20,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.all(32),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Text lines
                                          Container(
                                            height: 16,
                                            width: 192,
                                            decoration: BoxDecoration(
                                              color: isDark 
                                                  ? Colors.grey.shade700 
                                                  : Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          
                                          // Highlighted line
                                          Container(
                                            height: 16,
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryOf(context).withValues(alpha:0.2),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryOf(context).withValues(alpha:0.3),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          
                                          Container(
                                            height: 16,
                                            width: 160,
                                            decoration: BoxDecoration(
                                              color: isDark 
                                                  ? Colors.grey.shade700 
                                                  : Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          
                                          Container(
                                            height: 16,
                                            width: 128,
                                            decoration: BoxDecoration(
                                              color: isDark 
                                                  ? Colors.grey.shade700 
                                                  : Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          
                                          const Spacer(),
                                          
                                          // Bottom icons
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 24,
                                                    height: 24,
                                                    decoration: BoxDecoration(
                                                      color: AppColors.primaryOf(context).withValues(alpha:0.1),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.edit,
                                                      size: 12,
                                                      color: AppColors.primaryOf(context),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    width: 24,
                                                    height: 24,
                                                    decoration: BoxDecoration(
                                                      color: isDark 
                                                          ? Colors.grey.shade700 
                                                          : Colors.grey.shade50,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.highlight,
                                                      size: 12,
                                                      color: isDark 
                                                          ? Colors.grey.shade400 
                                                          : Colors.grey.shade400,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Container(
                                                width: 32,
                                                height: 32,
                                                decoration: BoxDecoration(
                                                  color: isDark 
                                                      ? Colors.grey.shade700 
                                                      : Colors.grey.shade50,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                
                                // Floating Sticky Note
                                Positioned(
                                  right: -16,
                                  top: 128,
                                  child: Transform.translate(
                                    offset: const Offset(0, -64),
                                    child: Transform.rotate(
                                      angle: 0.1, // 6 degrees
                                      child: Container(
                                        width: 128,
                                        height: 128,
                                        decoration: BoxDecoration(
                                          color: isDark 
                                              ? Colors.yellow.shade900.withValues(alpha:0.3)
                                              : Colors.yellow.shade50,
                                          border: Border.all(
                                            color: isDark 
                                                ? Colors.yellow.shade700.withValues(alpha:0.5)
                                                : Colors.yellow.shade200,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha:0.1),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.sticky_note_2,
                                                  size: 14,
                                                  color: isDark 
                                                      ? Colors.yellow.shade400 
                                                      : Colors.yellow.shade600,
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  width: 32,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: isDark 
                                                        ? Colors.yellow.shade700 
                                                        : Colors.yellow.shade200,
                                                    borderRadius: BorderRadius.circular(2),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            Container(
                                              height: 4,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: isDark 
                                                    ? Colors.yellow.shade800 
                                                    : Colors.yellow.shade100,
                                                borderRadius: BorderRadius.circular(2),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              height: 4,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: isDark 
                                                    ? Colors.yellow.shade800 
                                                    : Colors.yellow.shade100,
                                                borderRadius: BorderRadius.circular(2),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              height: 4,
                                              width: 128 * 0.8,
                                              decoration: BoxDecoration(
                                                color: isDark 
                                                    ? Colors.yellow.shade800 
                                                    : Colors.yellow.shade100,
                                                borderRadius: BorderRadius.circular(2),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // Content Area
                        Text(
                          'Powerful Annotations',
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
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            'Highlight key insights, add detailed sticky notes, and organize your thoughts directly on the page. Your ideas, perfectly preserved.',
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
                ),
              ),
            ),
            
            // Footer Navigation
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 32, 32, 48),
              child: Column(
                children: [
                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade700 
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 24,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.primaryOf(context),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade700 
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Primary CTA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onNext ?? () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const OnboardingScreen3(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOf(context),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 32,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        shadowColor: AppColors.primaryOf(context).withValues(alpha:0.2),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Next',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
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
      ),
    );
  }
}

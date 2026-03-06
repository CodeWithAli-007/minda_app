import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../services/storage_service.dart';
import '../onboarding/onboarding_screen_1.dart';
import '../dashboard/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate based on authentication status after 2.5 seconds
    Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        _navigateToNextScreen();
      }
    });
  }

  void _navigateToNextScreen() {
    // Check if user is logged in
    if (StorageService.isLoggedIn() && StorageService.getCurrentUser() != null) {
      // User is logged in, go to dashboard
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const DashboardScreen(),
        ),
      );
    } else {
      // User not logged in, go to onboarding
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen1(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: SafeArea(
        child: Stack(
          children: [
            // Background decorative elements
            Positioned(
              top: -MediaQuery.of(context).size.height * 0.1,
              left: -MediaQuery.of(context).size.width * 0.1,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.4,
                height: MediaQuery.of(context).size.width * 0.4,
                decoration: BoxDecoration(
                  color: AppColors.primaryOf(context).withValues(alpha:0.05),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryOf(context).withValues(alpha:0.1),
                      blurRadius: 100,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -MediaQuery.of(context).size.height * 0.05,
              right: -MediaQuery.of(context).size.width * 0.05,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.3,
                height: MediaQuery.of(context).size.width * 0.3,
                decoration: BoxDecoration(
                  color: AppColors.primaryOf(context).withValues(alpha:0.05),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryOf(context).withValues(alpha:0.1),
                      blurRadius: 80,
                    ),
                  ],
                ),
              ),
            ),
            
            // Main content
            Column(
              children: [
                // Top spacer for iOS status bar
                const SizedBox(height: 48),
                
                // Center content: Logo and Title
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo with glow effect
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer glow
                          Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              color: AppColors.primaryOf(context).withValues(alpha:0.1),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryOf(context).withValues(alpha:0.2),
                                  blurRadius: 32,
                                  spreadRadius: 20,
                                ),
                              ],
                            ),
                          ),
                          // App logo
                          Image.asset(
                            'assets/images/minda_logo.png',
                            width: 120,
                            height: 120,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // App Title
                      Text(
                        'Minda',
                        style: GoogleFonts.inter(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                      
                      // Secondary text with lines
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 16,
                            height: 1,
                            color: AppColors.primaryOf(context).withValues(alpha:0.3),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Intelligence',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryOf(context),
                              letterSpacing: 3.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 16,
                            height: 1,
                            color: AppColors.primaryOf(context).withValues(alpha:0.3),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Footer area
                Padding(
                  padding: const EdgeInsets.only(bottom: 48),
                  child: Column(
                    children: [
                      // Progress indicator
                      Container(
                        width: 48,
                        height: 2,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? Colors.grey.shade800 
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 16,
                            height: 2,
                            decoration: BoxDecoration(
                              color: AppColors.primaryOf(context),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Meta text
                      Text(
                        'Powered by AI',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark 
                              ? const Color(0xFF5e6687) 
                              : const Color(0xFFaaaaaa),
                          letterSpacing: 4.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'v1.0.42',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.normal,
                          color: isDark 
                              ? const Color(0xFF333b4d) 
                              : const Color(0xFFcccccc),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

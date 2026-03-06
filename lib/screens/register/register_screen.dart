import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../login/login_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../../services/storage_service.dart';
import '../../utils/toast_helper.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onLogin;

  const RegisterScreen({
    super.key,
    this.onBack,
    this.onLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDarkAlt4 : AppColors.backgroundLightAlt3,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 430,
              minHeight: MediaQuery.of(context).size.height - 
                         MediaQuery.of(context).padding.top - 
                         MediaQuery.of(context).padding.bottom,
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border.symmetric(
                  vertical: BorderSide(
                    color: isDark 
                        ? Colors.grey.shade800 
                        : Colors.grey.shade100,
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8,),
                  // Logo and Headline Text
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/images/minda_logo.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Create Account',
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Join our community of focused readers.',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: isDark 
                                ? Colors.grey.shade400 
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Form Section
                  Form(
                    key: _formKey,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Full Name Field
                          _buildTextField(
                            label: 'Full Name',
                            controller: _nameController,
                            placeholder: 'Jane Doe',
                            isDark: isDark,
                          ),
                          const SizedBox(height: 20),
                          
                          // Email Field
                          _buildTextField(
                            label: 'Email Address',
                            controller: _emailController,
                            placeholder: 'jane@example.com',
                            keyboardType: TextInputType.emailAddress,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 20),
                          
                          // Password Field
                          _buildPasswordField(
                            label: 'Password',
                            controller: _passwordController,
                            placeholder: 'Min. 8 characters',
                            isDark: isDark,
                          ),
                          const SizedBox(height: 20),
                          
                          // Terms & Conditions Checkbox
                          Row(
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: Checkbox(
                                  value: _agreeToTerms,
                                  onChanged: (value) {
                                    setState(() {
                                      _agreeToTerms = value ?? false;
                                    });
                                  },
                                  activeColor: AppColors.primaryOf(context),
                                  side: BorderSide(
                                    color: isDark 
                                        ? Colors.grey.shade600 
                                        : Colors.grey.shade300,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      color: isDark 
                                          ? Colors.grey.shade400 
                                          : Colors.grey.shade600,
                                    ),
                                    children: [
                                      const TextSpan(text: 'I agree to the '),
                                      WidgetSpan(
                                        child: GestureDetector(
                                          onTap: () {
                                            // Handle terms tap
                                          },
                                          child: Text(
                                            'Terms & Conditions',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              color: AppColors.primaryOf(context),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Main CTA
                            SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : () async {
                                        if (_formKey.currentState!.validate() && _agreeToTerms) {
                                          setState(() {
                                            _isLoading = true;
                                          });

                                          final success = await StorageService.registerUser(
                                            name: _nameController.text.trim(),
                                            email: _emailController.text.trim(),
                                            password: _passwordController.text,
                                          );

                                          if (mounted) {
                                            setState(() {
                                              _isLoading = false;
                                            });

                                            if (success) {
                                              // Show success toast
                                              ToastHelper.showSuccess('Account created successfully!');
                                              
                                              // Navigate to dashboard
                                              Navigator.of(context).pushAndRemoveUntil(
                                                MaterialPageRoute(
                                                  builder: (context) => const DashboardScreen(),
                                                ),
                                                (route) => false,
                                              );
                                            } else {
                                              // Show error toast
                                              ToastHelper.showError('Registration failed. Email may already be registered.');
                                            }
                                          }
                                        } else if (!_agreeToTerms) {
                                          ToastHelper.showWarning('Please agree to Terms & Conditions');
                                        }
                                      },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryOf(context),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 4,
                                shadowColor: AppColors.primaryOf(context).withValues(alpha:0.2),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'Create Account',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Social Divider
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: isDark 
                                ? Colors.grey.shade800 
                                : Colors.grey.shade100,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Or continue with',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark 
                                  ? Colors.grey.shade500 
                                  : Colors.grey.shade400,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: isDark 
                                ? Colors.grey.shade800 
                                : Colors.grey.shade100,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Social Buttons
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                    child: Column(
                      children: [
                        _buildSocialButton(
                          icon: Icons.g_mobiledata,
                          label: 'Continue with Google',
                          isDark: isDark,
                          onTap: () {
                            // Handle Google sign in
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildSocialButton(
                          icon: Icons.phone_iphone,
                          label: 'Continue with Apple',
                          isDark: isDark,
                          onTap: () {
                            ToastHelper.showInfo('Apple sign in coming soon!');
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  // Footer Link
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Center(
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: isDark 
                                ? Colors.grey.shade400 
                                : Colors.grey.shade500,
                          ),
                          children: [
                            const TextSpan(text: 'Already have an account? '),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: widget.onLogin ?? () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Log In',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: AppColors.primaryOf(context),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    required bool isDark,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark 
                  ? Colors.grey.shade300 
                  : Colors.grey.shade600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.normal,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.inter(
              color: Colors.grey.shade400,
            ),
            filled: true,
            fillColor: isDark 
                ? const Color(0xFF25282d) 
                : AppColors.backgroundLightAlt3,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark 
                    ? Colors.grey.shade700 
                    : Colors.grey.shade200,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark 
                    ? Colors.grey.shade700 
                    : Colors.grey.shade200,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.primaryOf(context),
                width: 1,
              ),
            ),
            contentPadding: const EdgeInsets.all(15),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark 
                  ? Colors.grey.shade300 
                  : Colors.grey.shade600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          obscureText: _obscurePassword,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.normal,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.inter(
              color: Colors.grey.shade400,
            ),
            filled: true,
            fillColor: isDark 
                ? const Color(0xFF25282d) 
                : AppColors.backgroundLightAlt3,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark 
                    ? Colors.grey.shade700 
                    : Colors.grey.shade200,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark 
                    ? Colors.grey.shade700 
                    : Colors.grey.shade200,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: AppColors.primaryOf(context),
                width: 1,
              ),
            ),
            contentPadding: const EdgeInsets.all(15),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword 
                    ? Icons.visibility 
                    : Icons.visibility_off,
                color: Colors.grey.shade400,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: isDark 
              ? Colors.transparent 
              : AppColors.backgroundLightAlt3,
          side: BorderSide(
            color: isDark 
                ? Colors.grey.shade700 
                : Colors.grey.shade200,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isDark ? Colors.white : AppColors.textPrimary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../app/theme/app_theme.dart';
import '../../../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light
          ? AppTheme.offWhite
          : const Color(0xFF221810),
      body: SafeArea(
        child: Column(
          children: [
            // Header with Clip2Cook
            _buildHeader(),
            
            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    
                    // Title
                    _buildTitle(),
                    
                    const SizedBox(height: 32),
                    
                    // Error Message
                    if (_errorMessage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: TextStyle(color: Colors.red, fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    // Registration Form
                    _buildRegistrationForm(),
                    
                    const SizedBox(height: 24),
                    
                    // Divider and Google Sign Up
                    _buildGoogleSignUp(),
                  ],
                ),
              ),
            ),
            
            // Bottom Link
            _buildBottomLink(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 480),
      child: AspectRatio(
        aspectRatio: 16/9,
        child: Container(
          decoration: BoxDecoration(
            image: const DecorationImage(
              image: NetworkImage(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuCFB0jfU0NSgfhENd9b9zJ9pQUFRh9LYbdfZKUuGEoS_tOVmIyB9njrsMpiXKIn54LUQXvnvAtA5i3YI85-k9-tE5Wq95y0ztcZeWpFZh7GTKIBTb3v7iTM-WOoiOMkPzom1yl5VdR8Jz8kG-GdHMkWmdI8JmZppGCIHbX-sVH7Ag7L6sZt5PPHPD9L9Bm6dxc5eizKp_V9XdyaBX4y3WGal-5m_NMX0POoesw7dpDhzT4NEZ4KKpPiBWO064pgXsfRehcLN8Odv08',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      children: [
        Text(
          'Clip2Cook',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.light
                ? AppTheme.chocolateBrown
                : AppTheme.mandarinOrange,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Join our digital kitchen',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).brightness == Brightness.light
                ? AppTheme.chocolateBrown.withOpacity(0.8)
                : Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.w500,
            letterSpacing: -0.015,
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationForm() {
    return Column(
      children: [
        // Name Field
        _buildInputField(
          'Name',
          'Your Name',
          _nameController,
          Icons.person,
          false,
        ),
        
        // Email Field
        _buildInputField(
          'Email',
          'chef@example.com',
          _emailController,
          Icons.email,
          false,
        ),
        
        // Password Field
        _buildInputField(
          'Password',
          '•••••••',
          _passwordController,
          Icons.lock,
          true,
          obscurePassword: _obscurePassword,
          onToggleObscure: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
        
        // Confirm Password Field
        _buildInputField(
          'Confirm Password',
          '•••••••',
          _confirmPasswordController,
          Icons.lock_outline,
          true,
          obscurePassword: _obscureConfirmPassword,
          onToggleObscure: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
        ),
        
        const SizedBox(height: 24),
        
        // Create Account Button
        ElevatedButton(
          onPressed: _isLoading ? null : _handleRegister,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.mandarinOrange,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 8,
            shadowColor: AppTheme.mandarinOrange.withOpacity(0.2),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  'Create Account',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.015,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildInputField(
    String label,
    String placeholder,
    TextEditingController controller,
    IconData icon,
    bool isPassword, {
    bool obscurePassword = false,
    VoidCallback? onToggleObscure,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown
                    : Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : const Color(0xFF221810).withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown.withOpacity(0.1)
                    : Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      hintText: placeholder,
                      hintStyle: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light
                            ? AppTheme.chocolateBrown.withOpacity(0.4)
                            : Colors.white.withOpacity(0.4),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(15),
                    ),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).brightness == Brightness.light
                          ? AppTheme.chocolateBrown
                          : Colors.white,
                    ),
                  ),
                ),
                if (isPassword)
                  Container(
                    width: 50,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.white
                          : const Color(0xFF221810).withOpacity(0.5),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.light
                            ? AppTheme.chocolateBrown.withOpacity(0.1)
                            : Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (controller.text.isNotEmpty)
                          Icon(
                            Symbols.check_circle,
                            color: AppTheme.basilGreen,
                            size: 24,
                          ),
                        if (onToggleObscure != null)
                          GestureDetector(
                            onTap: onToggleObscure,
                            child: Icon(
                              obscurePassword ? Symbols.visibility : Symbols.visibility_off,
                              color: Theme.of(context).brightness == Brightness.light
                                  ? AppTheme.chocolateBrown.withOpacity(0.4)
                                  : Colors.white.withOpacity(0.4),
                              size: 24,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleSignUp() {
    return Column(
      children: [
        // Divider
        Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown.withOpacity(0.1)
                    : Colors.white.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'OR',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).brightness == Brightness.light
                      ? AppTheme.chocolateBrown.withOpacity(0.4)
                      : Colors.white.withOpacity(0.4),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: 1,
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.chocolateBrown.withOpacity(0.1)
                    : Colors.white.withOpacity(0.1),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Google Sign Up Button
        ElevatedButton(
          onPressed: () {
            // Handle Google sign up
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : Colors.white,
            foregroundColor: AppTheme.chocolateBrown,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
            shadowColor: Colors.black.withOpacity(0.05),
            side: BorderSide(
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.chocolateBrown.withOpacity(0.1)
                  : Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Google Logo
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(
                      'https://developers.google.com/identity/images/g-logo.png',
                    ),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Sign up with Google',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.chocolateBrown,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.015,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomLink() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Text.rich(
        TextSpan(
          text: "Already have an account? ",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).brightness == Brightness.light
                ? AppTheme.chocolateBrown.withOpacity(0.6)
                : Colors.white.withOpacity(0.5),
          ),
          children: [
            WidgetSpan(
              child: GestureDetector(
                onTap: () {
                  context.go('/auth/login');
                },
                child: Text(
                  'Log in',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).brightness == Brightness.light
                        ? AppTheme.chocolateBrown
                        : AppTheme.mandarinOrange,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: Theme.of(context).brightness == Brightness.light
                        ? AppTheme.chocolateBrown
                        : AppTheme.mandarinOrange,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleRegister() async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // Validation
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please fill in all fields';
        _isLoading = false;
      });
      return;
    }

    if (password != confirmPassword) {
      setState(() {
        _errorMessage = 'Passwords do not match';
        _isLoading = false;
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _errorMessage = 'Password must be at least 6 characters';
        _isLoading = false;
      });
      return;
    }

    final result = await _authService.register(
      email: email,
      password: password,
      name: name,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success']) {
      // Navigate to onboarding for new users
      if (!mounted) return;
      context.go('/onboarding/welcome');
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Registration failed';
      });
    }
  }
}

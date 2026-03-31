import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import 'main_navigation.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ==================== FORM VALIDATION ====================

  /// Validates all form fields
  /// Returns error message if validation fails, null if success
  String? _validateForm() {
    if (_firstNameController.text.trim().isEmpty) {
      return 'Please enter your first name';
    }
    if (_lastNameController.text.trim().isEmpty) {
      return 'Please enter your last name';
    }
    if (_emailController.text.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!_isValidEmail(_emailController.text.trim())) {
      return 'Please enter a valid email address';
    }
    if (_passwordController.text.isEmpty) {
      return 'Please enter a password';
    }
    if (_passwordController.text.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (_confirmPasswordController.text.isEmpty) {
      return 'Please retype your password';
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Checks if email format is valid
  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.');
  }

  // ==================== DATA PREPARATION ====================

  /// Extracts form data into a clean map
  Map<String, dynamic> _getSignupData() {
    return {
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      're_password': _confirmPasswordController.text,
      'phone_number': null, // Optional field
    };
  }

  // ==================== API CALLS ====================

  /// Calls the signup API
  Future<bool> _callSignupApi(Map<String, dynamic> signupData) async {
    return await AuthService.instance.signup(
      first_name: signupData['first_name'],
      last_name: signupData['last_name'],
      email: signupData['email'],
      password: signupData['password'],
      re_password: signupData['re_password'],
    );
  }

  // ==================== RESPONSE HANDLING ====================

  /// Handles successful signup
  void _handleSignupSuccess() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MainNavigation()),
    );
  }

  /// Handles signup failure
  void _handleSignupFailure(String message) {
    _showMessage(message, isError: true);
  }

  // ==================== MAIN SIGNUP FLOW ====================

  /// Orchestrates the entire signup process
  void _handleSignup() async {
    // Step 1: Validate form
    final validationError = _validateForm();
    if (validationError != null) {
      _showMessage(validationError);
      return;
    }

    // Step 2: Set loading state
    _setLoadingState(true);

    try {
      // Step 3: Prepare data
      final signupData = _getSignupData();

      // Step 4: Call API
      final success = await _callSignupApi(signupData);

      // Step 5: Handle response
      if (success) {
        _handleSignupSuccess();
      } else {
        _handleSignupFailure('Signup failed. Please try again.');
      }
    } catch (e) {
      // Handle unexpected errors
      _handleSignupFailure('An unexpected error occurred. Please try again.');
      print('Signup error: $e');
    } finally {
      // Step 6: Reset loading state
      _setLoadingState(false);
    }
  }

  // ==================== UI HELPERS ====================

  /// Updates loading state
  void _setLoadingState(bool isLoading) {
    if (mounted) {
      setState(() => _isLoading = isLoading);
    }
  }

  /// Shows feedback message to user
  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  // ==================== BUILD METHODS ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildTitle(),
              const SizedBox(height: 12),
              _buildSubtitle(),
              const SizedBox(height: 40),
              _buildFormFields(),
              const SizedBox(height: 32),
              _buildSignupButton(),
              const SizedBox(height: 32),
              _buildLoginLink(),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds title text
  Widget _buildTitle() {
    return Text(
      'Sign Up',
      style: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  /// Builds subtitle text
  Widget _buildSubtitle() {
    return Text(
      'You need a valid email address to sign up.',
      style: TextStyle(
        fontSize: 16,
        color: AppColors.grey,
      ),
    );
  }

  /// Builds all form input fields
  Widget _buildFormFields() {
    return Column(
      children: [
        _buildTextField(
          controller: _firstNameController,
          labelText: 'First Name',
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _lastNameController,
          labelText: 'Last Name',
        ),
        const SizedBox(height: 20),
        _buildTextField(
          controller: _emailController,
          labelText: 'Email Address',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        _buildPasswordField(
          controller: _passwordController,
          labelText: 'New Password',
          obscureText: _obscurePassword,
          onToggle: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        const SizedBox(height: 20),
        _buildPasswordField(
          controller: _confirmPasswordController,
          labelText: 'Retype above password',
          obscureText: _obscureConfirmPassword,
          onToggle: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
        ),
      ],
    );
  }

  /// Builds signup button with loading state
  Widget _buildSignupButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSignup,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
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
            : const Text(
          'Sign Up',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// Builds login redirect link
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(
            color: AppColors.grey,
            fontSize: 14,
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Text(
            'Log in',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  // ==================== REUSABLE WIDGETS ====================

  /// Builds a standard text field
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 16,
        color: Colors.black,
      ),
      decoration: _getInputDecoration(labelText),
    );
  }

  /// Builds a password field with visibility toggle
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String labelText,
    required bool obscureText,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: const TextStyle(
        fontSize: 16,
        color: Colors.black,
      ),
      decoration: _getInputDecoration(
        labelText,
        suffixIcon: IconButton(
          icon: Icon(
            obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.grey,
            size: 24,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }

  /// Returns standard input decoration (DRY)
  InputDecoration _getInputDecoration(String labelText, {Widget? suffixIcon}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(
        color: AppColors.grey,
        fontSize: 16,
      ),
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.lightGrey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.lightGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }
}
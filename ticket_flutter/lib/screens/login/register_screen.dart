import 'dart:convert';
import 'package:ticket_flutter/api/services/auth_service.dart';
import 'package:ticket_flutter/screens/login/login_screen.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // --- Controllers for input fields ---
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();

  // --- State Variables for UI and validation ---
  bool _isLoading = false;
  String? _nameValidationError;
  String? _emailValidationError;
  String? _passwordValidationError;
  String? _confirmPasswordValidationError;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- Input Validation Logic ---
  void _validateNameField() {
    final value = _nameController.text;
    if (value.isEmpty) {
      if (mounted) {
        setState(() => _nameValidationError = 'Please enter your name');
      }
    } else if (value.length < 3) {
      if (mounted) {
        setState(
            () => _nameValidationError = 'Name must be at least 3 characters');
      }
    } else {
      if (mounted) setState(() => _nameValidationError = null);
    }
  }

  void _validateEmailField() {
    final value = _emailController.text;
    if (value.isEmpty) {
      if (mounted) {
        setState(() => _emailValidationError = 'Please enter your email');
      }
    } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      if (mounted) {
        setState(
            () => _emailValidationError = 'Please enter a valid email address');
      }
    } else {
      if (mounted) setState(() => _emailValidationError = null);
    }
  }

  void _validatePasswordField() {
    final value = _passwordController.text;
    if (value.isEmpty) {
      if (mounted) {
        setState(() => _passwordValidationError = 'Please enter a password');
      }
    } else if (value.length < 8) {
      if (mounted) {
        setState(() => _passwordValidationError =
            'Password must be at least 8 characters long');
      }
    } else {
      if (mounted) setState(() => _passwordValidationError = null);
    }
    if (_confirmPasswordController.text.isNotEmpty) {
      _validateConfirmPasswordField();
    }
  }

  void _validateConfirmPasswordField() {
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    if (confirmPassword.isEmpty) {
      if (mounted) {
        setState(() =>
            _confirmPasswordValidationError = 'Please confirm your password');
      }
    } else if (password != confirmPassword) {
      if (mounted) {
        setState(
            () => _confirmPasswordValidationError = 'Passwords do not match');
      }
    } else {
      if (mounted) setState(() => _confirmPasswordValidationError = null);
    }
  }

  // --- Authentication Logic ---
  Future<void> _signUp() async {
    if (mounted) {
      setState(() {
        _nameValidationError = null;
        _emailValidationError = null;
        _passwordValidationError = null;
        _confirmPasswordValidationError = null;
        _errorMessage = null;
      });
    }

    _validateNameField();
    _validateEmailField();
    _validatePasswordField();
    _validateConfirmPasswordField();

    if (_nameValidationError != null ||
        _emailValidationError != null ||
        _passwordValidationError != null ||
        _confirmPasswordValidationError != null) {
      return;
    }

    if (mounted) setState(() => _isLoading = true);

    try {
      final String name = _nameController.text.trim();
      final String email = _emailController.text.trim();
      final String password = _passwordController.text.trim();
      final String passwordConfirmation =
          _confirmPasswordController.text.trim();

      final response = await _authService.registerUser(
          name, email, password, passwordConfirmation);
      final responseBody = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Registration successful! Please log in.')),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) =>
              false, // ဒါက navigation history အားလုံးကို clear လုပ်ပေးပါတယ်။
        );
      } else if (response.statusCode == 422) {
        final errors = responseBody['errors'] as Map<String, dynamic>;
        setState(() {
          _nameValidationError = errors['name']?[0];
          _emailValidationError = errors['email']?[0];
          _passwordValidationError = errors['password']?[0];

          if (_nameValidationError == null &&
              _emailValidationError == null &&
              _passwordValidationError == null) {
            _errorMessage =
                responseBody['message'] ?? 'Please check your input.';
          }
        });
      } else {
        setState(() {
          _errorMessage =
              responseBody['message'] ?? 'An unknown server error occurred.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'An error occurred. Please check your internet connection.';
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.black, size: 20),
            ),
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Image.asset('images/R.png', height: 200, width: 500),
                const SizedBox(height: 18.0),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Create your Account',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 18.0),

                // --- Name Input Field ---
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: TextFormField(
                    controller: _nameController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    onChanged: (value) => _validateNameField(),
                    decoration: InputDecoration(
                      hintText: 'Name',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide:
                              const BorderSide(color: Colors.blue, width: 1.0)),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 16.0, horizontal: 20.0),
                    ),
                  ),
                ),
                if (_nameValidationError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(_nameValidationError!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 13.0)),
                    ),
                  ),
                const SizedBox(height: 18.0),

                // --- Email Input Field ---
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (value) => _validateEmailField(),
                    decoration: InputDecoration(
                      hintText: 'Email',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide:
                              const BorderSide(color: Colors.blue, width: 1.0)),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 16.0, horizontal: 20.0),
                    ),
                  ),
                ),
                if (_emailValidationError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(_emailValidationError!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 13.0)),
                    ),
                  ),
                const SizedBox(height: 18.0),

                // --- Password Field ---
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    onChanged: (value) => _validatePasswordField(),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      filled: true,
                      fillColor: Colors.white,
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide:
                              const BorderSide(color: Colors.blue, width: 1.0)),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 16.0, horizontal: 20.0),
                    ),
                  ),
                ),
                if (_passwordValidationError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(_passwordValidationError!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 13.0)),
                    ),
                  ),
                const SizedBox(height: 18.0),

                // --- Confirm Password Field ---
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onChanged: (value) => _validateConfirmPasswordField(),
                    decoration: InputDecoration(
                      hintText: 'Confirm Password',
                      filled: true,
                      fillColor: Colors.white,
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey),
                        onPressed: () => setState(() =>
                            _obscureConfirmPassword = !_obscureConfirmPassword),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide:
                              const BorderSide(color: Colors.blue, width: 1.0)),
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 16.0, horizontal: 20.0),
                    ),
                  ),
                ),
                if (_confirmPasswordValidationError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 12.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(_confirmPasswordValidationError!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 13.0)),
                    ),
                  ),

                const SizedBox(height: 18.0),

                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(_errorMessage!,
                        style:
                            const TextStyle(color: Colors.red, fontSize: 14.0),
                        textAlign: TextAlign.center),
                  ),
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _signUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 32, 72, 143),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0)),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white))
                          : const Text('Sign up',
                              style:
                                  TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(height: 18.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Text("Already have an account?",
                        style: TextStyle(color: Colors.black54, fontSize: 16)),
                    const SizedBox(width: 4.0),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text('Sign In',
                          style: TextStyle(
                              color: Color.fromARGB(255, 32, 72, 143),
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

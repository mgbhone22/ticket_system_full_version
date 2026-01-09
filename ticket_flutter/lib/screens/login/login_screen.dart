import 'dart:convert';
import 'package:ticket_flutter/api/services/auth_service.dart';
import 'package:ticket_flutter/screens/main_screen.dart';
import 'package:ticket_flutter/screens/login/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../user_manager.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();

  late FocusNode _emailFocusNode;
  late FocusNode _passwordFocusNode;
  bool _isLoading = false;
  String? _emailValidationError;
  String? _passwordValidationError;
  String? _errorMessage;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).unfocus();
    });
  }

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validateEmailField() {
    final value = _emailController.text;
    if (value.isEmpty) {
      setState(() => _emailValidationError = 'Please enter your email');
    } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      setState(
          () => _emailValidationError = 'Please enter a valid email address');
    } else {
      setState(() => _emailValidationError = null);
    }
  }

  void _validatePasswordField() {
    final value = _passwordController.text;
    if (value.isEmpty) {
      setState(() => _passwordValidationError = 'Please enter your password');
    } else if (value.length < 6) {
      setState(() => _passwordValidationError =
          'Password must be at least 6 characters long');
    } else {
      setState(() => _passwordValidationError = null);
    }
  }

  Future<void> _signIn() async {
    setState(() {
      _emailValidationError = null;
      _passwordValidationError = null;
      _errorMessage = null;
    });

    _validateEmailField();
    _validatePasswordField();

    if (_emailValidationError != null || _passwordValidationError != null) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String email = _emailController.text.trim();
      final String password = _passwordController.text.trim();

      final response = await _authService.loginUser(email, password);

      print('API Response Status Code: ${response.statusCode}');
      print('API Response Body: ${response.body}');
      final responseBody = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final String token = responseBody['access_token'];
        final Map<String, dynamic> userData = responseBody['user'];
        final dynamic idValue = userData['user_id'];
        final String userId = idValue != null ? idValue.toString() : 'null';

        print('Login Successful!');
        print('User ID: $userId');
        print('Access Token: $token');

        // UserManager ကို token နဲ့ user data အသစ်နဲ့ update လုပ်ပါ။
        await UserManager().setToken(token);
        await UserManager().updateUserData(userData);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_token', token);
        await prefs.setString('user_id', userId);
        await prefs.setString('user_data', jsonEncode(userData));

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        setState(() {
          _errorMessage = responseBody['message'] ?? 'An error occurred.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'Could not connect to the server. Please check your connection.';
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
                    'WELCOME BACK!',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 18.0),

                // Email Input Field
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: TextFormField(
                    focusNode: _emailFocusNode,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (value) => _validateEmailField(),
                    onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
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
                      errorText: null,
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

                // Password Input Field
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: TextFormField(
                    focusNode: _passwordFocusNode,
                    controller: _passwordController,
                    obscureText: _obscureText,
                    textInputAction: TextInputAction.done,
                    onChanged: (value) => _validatePasswordField(),
                    onFieldSubmitted: (_) => _signIn(),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      filled: true,
                      fillColor: Colors.white,
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscureText
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey),
                        onPressed: () =>
                            setState(() => _obscureText = !_obscureText),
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
                      errorText: null,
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

                // General Error Message
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(_errorMessage!,
                        style:
                            const TextStyle(color: Colors.red, fontSize: 14.0),
                        textAlign: TextAlign.center),
                  ),

                // Sign In Button
                Card(
                  elevation: 2.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _signIn,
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
                          : const Text('Sign in',
                              style:
                                  TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ),
                ),
                const SizedBox(height: 18.0),

                // "Don't have an account?" Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Text("Don't have an account?",
                        style: TextStyle(color: Colors.black54, fontSize: 16)),
                    const SizedBox(width: 4.0),
                    GestureDetector(
                      onTap: () {
                        _emailFocusNode.unfocus();
                        _passwordFocusNode.unfocus();
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => const RegisterScreen()));
                      },
                      child: const Text(
                        'Sign up',
                        style: TextStyle(
                            color: Color.fromARGB(255, 32, 72, 143),
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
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

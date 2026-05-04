import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/widgets.dart';
import '../providers/index.dart';
import 'sign_up.dart';
import 'forgot_password.dart';
import 'main_screen.dart'; // Đã thay home.dart thành main_screen.dart

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập email và mật khẩu.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.signIn(email: email, password: password);

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(authProvider.error ?? 'Đăng nhập thất bại.'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CurvedHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sign In',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Welcome back, Yoo Jin',
                    style: TextStyle(fontSize: 18, color: primaryColor),
                  ),
                  const SizedBox(height: 40),

                  CustomTextField(
                    labelText: 'Email',
                    hintText: 'yoojin@gmail.com',
                    controller: _emailController,
                  ),
                  CustomTextField(
                    labelText: 'Password',
                    hintText: '••••••',
                    isPassword: true,
                    controller: _passwordController,
                  ),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      ),
                      child: const Text(
                        'Forgot Password',
                        style: TextStyle(color: hintColor, fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      return PrimaryButton(
                        text: authProvider.isLoading ? 'LOADING...' : 'SIGN IN',
                        onPressed: authProvider.isLoading
                            ? () {}
                            : _handleLogin,
                      );
                    },
                  ),
                  const SizedBox(height: 30),

                  const Center(
                    child: Text(
                      'or sign in with',
                      style: TextStyle(color: hintColor, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Social Login Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _socialIcon(const Color(0xFF3B5998), 'f', isIcon: true),
                      const SizedBox(width: 15),
                      _socialIcon(
                        const Color(0xFFFFE812),
                        'TALK',
                        textColor: Colors.black,
                      ),
                      const SizedBox(width: 15),
                      _socialIcon(const Color(0xFF00C300), 'LINE'),
                    ],
                  ),
                  const SizedBox(height: 40),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: hintColor, fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpScreen(),
                          ),
                        ),
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialIcon(
    Color bgColor,
    String text, {
    bool isIcon = false,
    Color textColor = Colors.white,
  }) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontSize: isIcon ? 28 : 11,
            fontWeight: FontWeight.bold,
            fontFamily: isIcon ? 'serif' : 'sans-serif',
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../routes/app_router.dart';
import 'widgets/auth_header.dart';

class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AuthHeader(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Check Email",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Please check your email for the instructions on how to reset your password.",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 60),

                // Envelope Icon Placeholder
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.email_outlined,
                      size: 80,
                      color: Color(0xFF23D9A1),
                    ),
                  ),
                ),

                const SizedBox(height: 80),
                TextButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRouter.login,
                    (route) => false,
                  ),
                  child: const Text(
                    "Back to Sign In",
                    style: TextStyle(color: Color(0xFF23D9A1)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

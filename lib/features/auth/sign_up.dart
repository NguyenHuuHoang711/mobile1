import 'package:flutter/material.dart';
import '../../routes/app_router.dart';
import 'widgets/header_clipper.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'services/auth_services.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  String _userRole = 'Traveler';
  bool _isLoading = false;

  // Khai báo controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  final AuthService _authService = AuthService(); // Khởi tạo service
  void _handleSignUp() async {
    final String firstName = _firstNameController.text.trim();
    final String lastName = _lastNameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();
    final String confirmPassword = _confirmPasswordController.text.trim();
    final String country = _countryController.text.trim();

    // Kiểm tra dữ liệu cơ bản
    if (firstName.isEmpty ||
        lastName.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      _showSnackBar("Please fill in all fields");
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar("Passwords do not match");
      return;
    }

    setState(() => _isLoading = true);

    // Gọi service
    final result = await _authService.signUp(
      fullName: "$firstName $lastName",
      email: email,
      password: password,
      userType: _userRole,
      country: country,
    );

    setState(() => _isLoading = false);

    if (result != null) {
      _showSnackBar("Account created successfully!");
      Navigator.pushReplacementNamed(context, AppRouter.signin);
    } else {
      _showSnackBar("Signup failed. Please try again.");
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    // Hủy các controller khi không dùng nữa
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- HEADER SECTION ---
            Stack(
              children: [
                ClipPath(
                  clipper: HeaderClipper(),
                  child: Container(height: 200, color: const Color(0xFF23D9A1)),
                ),
                Positioned(
                  top: 60,
                  left: 25,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    // child: SvgPicture.asset(
                    //   'assets/svg/miniLogo.svg',
                    //   width: 50,
                    // ), // Thay bằng Logo SVG của bạn
                  ),
                ),
              ],
            ),

            // --- FORM SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 25),

                  // Role Selection
                  Row(
                    children: [
                      _buildRoleOption("Traveler"),
                      const SizedBox(width: 30),
                      _buildRoleOption("Guide"),
                    ],
                  ),
                  const SizedBox(height: 25),

                  // Name Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          "First Name",
                          "Yoo",
                          _firstNameController,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _buildTextField(
                          "Last Name",
                          "Jin",
                          _lastNameController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  _buildTextField("Country", "Korea", _countryController),
                  const SizedBox(height: 15),
                  _buildTextField(
                    "Email",
                    "yoojin@gmail.com",
                    _emailController,
                  ),
                  const SizedBox(height: 15),
                  _buildTextField(
                    "Password",
                    "******",
                    _passwordController,
                    isPassword: true,
                  ),
                  const SizedBox(height: 15),
                  _buildTextField(
                    "Confirm Password",
                    "******",
                    _confirmPasswordController,
                    isPassword: true,
                  ),

                  const SizedBox(height: 30),

                  // Sign Up Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        _handleSignUp();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF23D9A1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "SIGN UP",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Link to Sign In
                  Center(
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, AppRouter.signin),
                      child: RichText(
                        text: const TextSpan(
                          text: "Already have an account? ",
                          style: TextStyle(color: Colors.black54),
                          children: [
                            TextSpan(
                              text: "Sign In",
                              style: TextStyle(
                                color: Color(0xFF23D9A1),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleOption(String role) {
    bool isSelected = _userRole == role;
    return InkWell(
      onTap: () => setState(() => _userRole = role),
      child: Row(
        children: [
          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: const Color(0xFF23D9A1),
          ),
          const SizedBox(width: 8),
          Text(
            role,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller, {
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black12),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF23D9A1)),
            ),
          ),
        ),
      ],
    );
  }
}

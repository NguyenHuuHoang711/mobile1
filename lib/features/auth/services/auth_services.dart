import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // Thay url này bằng link API thật của bạn
  static const String baseUrl = "http://localhost:5000/api";

  Future<Map<String, dynamic>?> signIn(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/signin');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type':
              'application/json', // Bắt buộc phải có để server hiểu JSON
        },
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        // Đăng nhập thành công
        return jsonDecode(response.body);
      } else {
        // Lỗi từ server (ví dụ 401: sai mật khẩu)
        print("Login Failed: ${response.body}");
        return null;
      }
    } catch (e) {
      // Lỗi kết nối, mạng...
      print("Error: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> signUp({
    required String fullName,
    required String email,
    required String password,
    required String userType,
    required String country,
  }) async {
    final url = Uri.parse('$baseUrl/auth/signup');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "full_name": fullName,
          "email": email,
          "password": password,
          "user_type": userType,
          "country": country,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Đăng ký thành công
        return jsonDecode(response.body);
      } else {
        // Server trả lỗi (ví dụ: email đã tồn tại)
        print("Signup Error: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Network Error: $e");
      return null;
    }
  }
}

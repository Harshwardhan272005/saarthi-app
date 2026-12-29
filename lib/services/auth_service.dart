import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl =
      "http://192.168.1.7:3000/api/auth";

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/$endpoint"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 15));

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> sendOtp(
    String email,
  ) {
    return post("send-otp", {
      "email": email,
    });
  }

  static Future<Map<String, dynamic>> verifyOtp(
    String email,
    String otp,
  ) {
    return post("verify-otp", {
      "email": email,
      "otp": otp,
    });
  }

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String verificationToken,
  }) {
    return post("register", {
      "fullName": fullName,
      "phone": phone,
      "email": email,
      "password": password,
      "verificationToken": verificationToken,
    });
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) {
    return post("login", {
      "email": email,
      "password": password,
    });
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Use localhost for Chrome; use 10.0.2.2 for Android Emulator
  static const String baseUrl = 'http://localhost:8080/api/auth';

  Future<Map<String, dynamic>> authenticate({
    required String email,
    required String password,
    String? name,
    required bool isLogin,
  }) async {
    final url = Uri.parse('$baseUrl/${isLogin ? 'login' : 'register'}');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          if (!isLogin) 'name': name,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setString(
          'user_name',
          name ?? data['user']?['name'] ?? "User",
        );
        return {'success': true};
      }
      return {'success': false, 'message': data['error']};
    } catch (e) {
      return {'success': false, 'message': 'Connection to 5001 failed'};
    }
  }
}

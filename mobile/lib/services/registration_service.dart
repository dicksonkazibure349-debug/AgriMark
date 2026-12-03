import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class RegistrationService {
  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String location,
    required String password,
  }) async {
    final url = Uri.parse('${AuthService.baseUrl}/auth/register');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'email': email.trim(),
        'location': location.trim(),
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['accessToken']);
      await prefs.setString('auth_user', jsonEncode(data['user']));

      return {
        'success': true,
        'message': 'Account created successfully',
        'user': data['user'],
      };
    }

    return {
      'success': false,
      'message': data['message'] ?? 'Registration failed',
    };
  }
}

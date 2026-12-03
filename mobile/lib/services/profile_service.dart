import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class ProfileService {
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String phoneNumber,
    required String location,
  }) async {
    final token = await _authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Tafadhali ingia kwenye akaunti yako tena.');
    }

    final response = await http.put(
      Uri.parse('${AuthService.baseUrl}/farmers/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'location': location,
      }),
    );

    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      // API inaweza kurudisha majibu yasiyo JSON.
    }

    if (response.statusCode == 200) {
      if (data.isEmpty) {
        throw Exception('Server imerudisha majibu yasiyotambulika.');
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user', jsonEncode(data));
      return data;
    }

    final message = data['message'] ??
        data['error'] ??
        'Imeshindwa kusasisha taarifa za profile.';

    throw Exception(message.toString());
  }
}

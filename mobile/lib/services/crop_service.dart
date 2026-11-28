import 'dart:convert';
import 'package:http/http.dart' as http;

class CropService {
  static const String baseUrl = 'http://localhost:8080/api/crops';

  static Future<List<dynamic>> getCrops() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Imeshindwa kupata mazao: ${response.statusCode}');
  }

  static Future<Map<String, dynamic>> addCrop({
    required String name,
    required String quantity,
    required String unit,
    required String price,
    required String location,
    required String description,
    required String farmerName,
  }) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'price': price,
        'location': location,
        'description': description,
        'farmerName': farmerName,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('Imeshindwa kuhifadhi zao: ${response.statusCode} ${response.body}');
  }
}

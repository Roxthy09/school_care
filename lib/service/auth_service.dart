import 'dart:convert';
import '/service/storage_service.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl = "http://127.0.0.1:8000/api";

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Login gagal');
    }
  }
   Future<Map<String, dynamic>> getUser() async {
    String? token = await StorageService.getToken();

    final response = await http.get(
      Uri.parse("$baseUrl/user"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    return jsonDecode(response.body);
  }
  Future<List<dynamic>> getPengaduan() async {
  String? token = await StorageService.getToken();

  final response = await http.get(
    Uri.parse("$baseUrl/pengaduan"),
    headers: {
      "Authorization": "Bearer $token",
    },
  );

  return jsonDecode(response.body);
}
Future<Map<String, dynamic>> getDashboardData() async {
    String? token = await StorageService.getToken();
 
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
 
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal memuat data dashboard');
    }
  }
  Future<void> logout() async {
  String? token = await StorageService.getToken();

  final response = await http.post(
    Uri.parse("$baseUrl/logout"),
    headers: {
      "Authorization": "Bearer $token",
      "Accept": "application/json",
    },
  );

  if (response.statusCode == 200) {
    // hapus token dari storage
    await StorageService.removeToken();
  } else {
    throw Exception("Logout gagal");
  }
}
}
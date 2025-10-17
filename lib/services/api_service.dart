import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/pegawai.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8085"; // emulator localhost

  // Login
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login.php'),
      body: {'username': username, 'password': password},
    );
    return jsonDecode(response.body);
  }

  // Register
  static Future<Map<String, dynamic>> register(String fullname, String username, String email, String password, String confirmPassword) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register.php'),
      body: {
        'fullname': fullname,
        'username': username,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword
      },
    );
    return jsonDecode(response.body);
  }

  // Get Pegawai
  static Future<List<Pegawai>> getPegawaiList() async {
    final response = await http.get(Uri.parse('$baseUrl/pegawai-list.php'));
    final data = jsonDecode(response.body);
    if (data['isSuccess']) {
      return (data['data'] as List).map((e) => Pegawai.fromJson(e)).toList();
    }
    return [];
  }

  // Add Pegawai
  static Future<Map<String, dynamic>> addPegawai(Map<String, String> body, String? filePath) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pegawai-add.php'));
    request.fields.addAll(body);
    if (filePath != null) {
      request.files.add(await http.MultipartFile.fromPath('gambar', filePath));
    }
    var res = await request.send();
    final respStr = await res.stream.bytesToString();
    return jsonDecode(respStr);
  }

  // Edit Pegawai - Updated version
  static Future<Map<String, dynamic>> editPegawai(Map<String, String> body, String? filePath) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pegawai-edit.php'));

      // Add all fields from body
      request.fields.addAll(body);

      // Add file if exists
      if (filePath != null && filePath.isNotEmpty) {
        request.files.add(await http.MultipartFile.fromPath('gambar', filePath));
      } else if (filePath != null && filePath.isEmpty) {
        // This indicates image removal
        request.fields['remove_image'] = '1';
      }

      print('Sending edit request with fields: ${request.fields}');

      var response = await request.send();
      final responseStr = await response.stream.bytesToString();
      print('Edit response: $responseStr');

      return jsonDecode(responseStr);
    } catch (e) {
      print('Error in editPegawai: $e');
      return {'isSuccess': false, 'message': 'Network error: $e'};
    }
  }
  // Delete Pegawai
  static Future<Map<String, dynamic>> deletePegawai(String id) async {
    final response = await http.post(Uri.parse('$baseUrl/pegawai-delete.php'), body: {'id': id});
    return jsonDecode(response.body);
  }
}

import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';

class auth_services {
  // static const String baseUrl = 'http://localhost:3000';
  static const String baseUrl = 'https://unfeeling-flypaper-booted.ngrok-free.dev';


  Future<User> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final body = jsonDecode(res.body);

    if (res.statusCode == 200) {
      return User.fromJson(body['user']);
    }
    throw Exception(body['error'] ?? 'Login gagal');
  }
  Future<void> register(String name, String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (res.statusCode != 201) {
      final body = jsonDecode(res.body);
      throw Exception(body['error'] ?? 'Registrasi gagal');
    }
  }

  Future<User> uploadFoto(int userId, XFile foto) async {
  final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/users/$userId/foto'));
  req.files.add(http.MultipartFile.fromBytes(
    'foto', // sama dengan upload.single('foto') di Express
    await foto.readAsBytes(),
    filename: foto.name,
  ));
  final res = await http.Response.fromStream(await req.send());
  final body = jsonDecode(res.body);
  if (res.statusCode == 200) return User.fromJson(body['user']);
  throw Exception(body['error'] ?? 'Gagal mengunggah foto');
}

}

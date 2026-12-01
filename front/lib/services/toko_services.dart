import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/toko.dart';

import 'package:image_picker/image_picker.dart';

class TokoService {
  // static const String baseUrl = 'http://localhost:3000'; // Chrome
  static const String baseUrl = 'https://unfeeling-flypaper-booted.ngrok-free.dev';


  Future<List<Toko>> getToko() async {
    final res = await http.get(Uri.parse('$baseUrl/toko'));

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Toko.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data toko');
  }

  Future<List<Toko>> getTokoTerdekat(
    double lat,
    double lng, {
    double radius = 5,
  }) async {
    final res = await http.get(
      Uri.parse('$baseUrl/toko/terdekat?lat=$lat&lng=$lng&radius=$radius'),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Toko.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil toko terdekat');
  }

  Future<void> daftarkanToko({
    required String nama,
    required String alamat,
    required int pemilikId,
    String? deskripsi,
    String? kategori,
    double? latitude,
    double? longitude,
    XFile? foto,
  }) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/toko'));
    req.fields['nama'] = nama;
    req.fields['alamat'] = alamat;
    req.fields['pemilik_id'] = pemilikId.toString();
    if (deskripsi != null) req.fields['deskripsi'] = deskripsi;
    if (kategori != null) req.fields['kategori'] = kategori;
    if (latitude != null) req.fields['latitude'] = latitude.toString();
    if (longitude != null) req.fields['longitude'] = longitude.toString();

    if (foto != null) {
      req.files.add(
        http.MultipartFile.fromBytes(
          'gambar', // harus sama dengan upload.single('gambar') di Express
          await foto.readAsBytes(),
          filename: foto.name,
        ),
      );
    }

    final res = await http.Response.fromStream(await req.send());
    if (res.statusCode != 201) {
      throw Exception(
        jsonDecode(res.body)['error'] ?? 'Gagal mendaftarkan toko',
      );
    }
  }

  Future<List<Toko>> getTokoSaya(int userId) async {
  final res = await http.get(Uri.parse('$baseUrl/users/$userId/toko'));
  if (res.statusCode == 200) {
    final List data = jsonDecode(res.body);
    return data.map((e) => Toko.fromJson(e)).toList();
  }
  throw Exception('Gagal mengambil toko');
}
}

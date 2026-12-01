import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/dashboardtoko.dart';
import 'toko_services.dart';

class KelolaService {
  final String _base = TokoService.baseUrl;

  Map<String, dynamic> _baca(http.Response res) {
    dynamic body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {
      throw Exception('Server error (${res.statusCode})');
    }
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body is Map<String, dynamic> ? body : {};
    }
    throw Exception(body is Map ? (body['error'] ?? 'Terjadi kesalahan') : 'Terjadi kesalahan');
  }

  Future<DashboardToko> dashboard(int tokoId, int userId) async {
    final res = await http.get(Uri.parse('$_base/toko/$tokoId/dashboard?user_id=$userId'));
    return DashboardToko.fromJson(_baca(res));
  }

  /// menuId == null -> tambah baru, selain itu -> ubah
  Future<void> simpanMenu({
    required int userId,
    required int tokoId,
    int? menuId,
    required String nama,
    String? deskripsi,
    required int harga,
    int? hargaNormal,
    required int stok,
    required DateTime batasJual,
    bool aktif = true,
    XFile? foto,
  }) async {
    final req = http.MultipartRequest(
      menuId == null ? 'POST' : 'PUT',
      Uri.parse(menuId == null ? '$_base/toko/$tokoId/menu' : '$_base/menu/$menuId'),
    );
    req.fields.addAll({
      'user_id': '$userId',
      'nama': nama,
      'deskripsi': deskripsi ?? '',
      'harga': '$harga',
      'harga_normal': hargaNormal?.toString() ?? '',
      'stok': '$stok',
      'batas_jual': batasJual.toUtc().toIso8601String(),
      'aktif': '$aktif',
    });
    if (foto != null) {
      req.files.add(http.MultipartFile.fromBytes(
        'gambar',
        await foto.readAsBytes(),
        filename: foto.name,
      ));
    }
    _baca(await http.Response.fromStream(await req.send()));
  }

  Future<void> hapusMenu(int menuId, int userId) async {
    _baca(await http.delete(Uri.parse('$_base/menu/$menuId?user_id=$userId')));
  }

  Future<void> ubahStatusPesanan(int pesananId, int userId, String status) async {
    final res = await http.patch(
      Uri.parse('$_base/pesanan/$pesananId/status'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId, 'status': status}),
    );
    _baca(res);
  }

  Future<void> buatPesanan(int userId, int menuId, int jumlah) async {
    final res = await http.post(
      Uri.parse('$_base/pesanan'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId, 'menu_id': menuId, 'jumlah': jumlah}),
    );
    _baca(res);
  }

  Future<Map<String, dynamic>> pesananSaya(int userId) async {
    final res = await http.get(Uri.parse('$_base/users/$userId/pesanan'));
    return _baca(res);
  }

  Future<void> hapusPesanan(int pesananId, int userId, {required String peran}) async {
    _baca(await http.delete(
      Uri.parse('$_base/pesanan/$pesananId?user_id=$userId&peran=$peran'),
    ));
  }
}
import 'package:flutter/material.dart';
import '../models/pesananSaya.dart';
import '../services/kelola_service.dart';

class PesananProvider extends ChangeNotifier {
  final _service = KelolaService();

  List<PesananSaya> _daftar = [];
  int _jumlah = 0;
  bool _loading = false;
  String? _error;

  List<PesananSaya> get daftar => _daftar;
  int get jumlah => _jumlah;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> muat(int userId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _service.pesananSaya(userId);
      _jumlah = (data['jumlah'] as num).toInt();
      _daftar = (data['pesanan'] as List)
          .map((e) => PesananSaya.fromJson(e))
          .toList();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> hapus(int userId, int pesananId) async {
    await _service.hapusPesanan(pesananId, userId, peran: 'pembeli');
    await muat(userId);
  }
}
import 'package:flutter/material.dart';
import '../models/toko.dart';
import 'dart:async';
import '../../services/toko_services.dart';

class TokoProvider extends ChangeNotifier {
  final _service = TokoService();

  List<Toko> _daftarToko = [];
  bool _loading = false;
  String? _error;
  Timer? _timer;

  TokoProvider() {
    // cek ulang tiap 30 detik, supaya produk yang lewat batas jual langsung hilang
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => notifyListeners());
  }

  List<Toko> get daftarToko => _daftarToko;
  List<Toko> get tokoAktif =>
    _daftarToko.where((t) => t.menuAktif.isNotEmpty).toList();
  bool get isLoading => _loading;
  String? get error => _error;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> muatToko() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _daftarToko = await _service.getToko();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    }

    _loading = false;
    notifyListeners();
  }
}
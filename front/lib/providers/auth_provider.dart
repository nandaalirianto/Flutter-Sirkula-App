import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_services.dart';
import '../services/session.dart';

import 'package:image_picker/image_picker.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = auth_services();

  User? _user;
  bool _loading = true;

  User? get user => _user;
  bool get isLoading => _loading;
  bool get isLoggedIn => _user != null;

  Future<void> muatSesi() async {
    _user = await SessionService.ambil();
    _loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final user = await _auth.login(email, password);
    await SessionService.simpan(user);
    _user = user;
    notifyListeners(); // beri tahu semua halaman bahwa data berubah
  }

  Future<void> ubahFoto(XFile foto) async {
    final userBaru = await _auth.uploadFoto(_user!.id, foto);
    await SessionService.simpan(userBaru);
    _user = userBaru;
    notifyListeners(); // avatar di semua halaman ikut berubah
  }

  Future<void> logout() async {
    await SessionService.hapus();
    _user = null;
    notifyListeners();
  }
}

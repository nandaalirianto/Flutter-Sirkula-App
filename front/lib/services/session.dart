import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

class SessionService {
  static Future<void> simpan(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('id', user.id);
    await prefs.setString('name', user.name);
    await prefs.setString('email', user.email);
    if (user.foto != null) {
      await prefs.setString('foto', user.foto!);
    } else {
      await prefs.remove('foto');
    }
  }

  static Future<User?> ambil() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('id');
    if (id == null) return null;
    return User(
      id: id,
      name: prefs.getString('name') ?? '',
      email: prefs.getString('email') ?? '',
      foto: prefs.getString('foto'),
    );
  }

  static Future<void> hapus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

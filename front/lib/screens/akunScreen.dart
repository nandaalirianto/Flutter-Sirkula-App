import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'kelolaTokoScreen.dart';
import '../models/toko.dart';
import '../providers/auth_provider.dart';
import '../services/toko_services.dart';
import 'daftarTokoScreen.dart'; // sesuaikan nama file layar daftar toko
import 'pesananSayaScreen.dart';

const _hijau = Color(0xFF319005);

class AkunScreen extends StatefulWidget {
  const AkunScreen({super.key});
  @override
  State<AkunScreen> createState() => _AkunScreenState();
}

class _AkunScreenState extends State<AkunScreen> {
  final _tokoService = TokoService();
  late Future<List<Toko>> _tokoSaya;

  @override
  void initState() {
    super.initState();
    _muatToko();
  }

  void _muatToko() {
    final user = context.read<AuthProvider>().user;
    if (user != null) _tokoSaya = _tokoService.getTokoSaya(user.id);
  }

  Future<void> _gantiFoto() async {
    final f = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (f == null || !mounted) return;
    try {
      await context.read<AuthProvider>().ubahFoto(f);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  void _segera(String nama) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$nama belum tersedia')));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    final fotoUrl = (user.foto != null && user.foto!.isNotEmpty)
        ? (user.foto!.startsWith('/')
              ? '${TokoService.baseUrl}${user.foto}'
              : user.foto!)
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: ListView(
          children: [
            const SizedBox(height: 24),

            // ---------- Foto, nama, email ----------
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: _hijau,
                    backgroundImage: fotoUrl != null
                        ? NetworkImage(fotoUrl)
                        : null,
                    child: fotoUrl == null
                        ? Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 32,
                              color: Colors.white,
                            ),
                          )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _gantiFoto,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: _hijau,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit,
                          size: 14,
                          color: Colors.amber,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                user.name,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Center(
              child: Text(
                user.email,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Kartu toko ----------
            FutureBuilder<List<Toko>>(
              future: _tokoSaya,
              builder: (context, snap) {
                final punyaToko = snap.hasData && snap.data!.isNotEmpty;
                return _KartuToko(
                  punyaToko: punyaToko,
                  onTap: () async {
                    if (punyaToko) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              KelolaTokoScreen(toko: snap.data!.first),
                        ),
                      );
                    } else {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DaftarTokoScreen(),
                        ),
                      );
                      if (mounted)
                        setState(_muatToko); // cek ulang setelah kembali
                    }
                  },
                );
              },
            ),

            // ---------- Aktivitas Pengguna ----------
            Container(
              color: Colors.white,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Judul('Aktivitas Pengguna'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _TileAktivitas(
                        Icons.thumb_up,
                        Colors.teal,
                        'Produk Yang\nDisukai',
                        () => _segera('Produk disukai'),
                      ),
                      _TileAktivitas(
                        Icons.receipt_long,
                        Colors.orange,
                        'Riwayat\nTransaksi',
                        () => _segera('Riwayat transaksi'),
                      ),
                      _TileAktivitas(
                        Icons.description,
                        Colors.cyan,
                        'Pesananmu',
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PesananSayaScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ---------- Bantuan & dukungan ----------
            Container(
              color: Colors.white,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Judul('Bantuan & dukungan'),
                  const SizedBox(height: 12),
                  _ItemMenu(
                    Icons.chat,
                    'Pusat Bantuan',
                    () => _segera('Pusat bantuan'),
                  ),
                  _ItemMenu(
                    Icons.warning_amber,
                    'Laporkan Masalah',
                    () => _segera('Laporkan masalah'),
                  ),
                  _ItemMenu(
                    Icons.menu_book,
                    'Ketentuan Dan Kebijakan',
                    () => _segera('Ketentuan'),
                  ),
                  const SizedBox(height: 8),
                  const _Judul('Pengaturan Akun'),
                  const SizedBox(height: 12),
                  _ItemMenu(
                    Icons.lock,
                    'Ganti kata sandi',
                    () => _segera('Ganti kata sandi'),
                  ),
                  _ItemMenu(
                    Icons.person,
                    'Ganti akun',
                    () => _konfirmasiKeluar(context),
                  ),
                  _ItemMenu(
                    Icons.logout,
                    'Keluar',
                    () => _konfirmasiKeluar(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _konfirmasiKeluar(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

// ================= Widget kecil =================

class _Judul extends StatelessWidget {
  final String teks;
  const _Judul(this.teks);
  @override
  Widget build(BuildContext context) => Text(
    teks,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
  );
}

class _KartuToko extends StatelessWidget {
  final bool punyaToko;
  final VoidCallback onTap;
  const _KartuToko({required this.punyaToko, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 26,
              backgroundColor: _hijau,
              child: Icon(Icons.storefront, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    punyaToko ? 'Kunjungi Tokomu' : 'Daftarkan Tokomu',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'Ayo berkontribusi mengurangi sampah sisa makanan',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: _hijau,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _TileAktivitas extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String label;
  final VoidCallback onTap;
  const _TileAktivitas(this.ikon, this.warna, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 75,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: warna.withValues(alpha: 0.25),
              child: Icon(ikon, size: 14, color: warna),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 8),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  final IconData ikon;
  final String label;
  final VoidCallback onTap;
  const _ItemMenu(this.ikon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: Colors.grey.shade300,
                child: Icon(ikon, size: 16, color: Colors.grey.shade700),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

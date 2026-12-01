import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/toko_provider.dart';
import '../services/toko_services.dart';
import 'pilihLokasiScreen.dart';

const _hijau = Color(0xFF319005);

class DaftarTokoScreen extends StatefulWidget {
  const DaftarTokoScreen({super.key});

  @override
  State<DaftarTokoScreen> createState() => _DaftarTokoScreenState();
}

class _DaftarTokoScreenState extends State<DaftarTokoScreen> {
  final _nama = TextEditingController();
  final _alamat = TextEditingController();
  final _kategori = TextEditingController();
  final _deskripsi = TextEditingController();
  final _service = TokoService();

  XFile? _foto;
  Uint8List? _bytes;
  LatLng? _lokasi;
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _alamat.dispose();
    _kategori.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    final f = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      imageQuality: 80,
    );
    if (f == null) return;
    final b = await f.readAsBytes();
    setState(() {
      _foto = f;
      _bytes = b;
    });
  }

  Future<void> _pilihLokasi() async {
    final hasil = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(builder: (_) => PilihLokasiScreen(awal: _lokasi)),
    );
    if (hasil != null) setState(() => _lokasi = hasil);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _simpan() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    if (_nama.text.trim().isEmpty || _alamat.text.trim().isEmpty) {
      _pesan('Nama dan alamat wajib diisi');
      return;
    }
    if (_lokasi == null) {
      _pesan('Pilih lokasi toko di peta dulu');
      return;
    }

    setState(() => _loading = true);
    try {
      await _service.daftarkanToko(
        nama: _nama.text.trim(),
        alamat: _alamat.text.trim(),
        deskripsi:
            _deskripsi.text.trim().isEmpty ? null : _deskripsi.text.trim(),
        kategori:
            _kategori.text.trim().isEmpty ? null : _kategori.text.trim(),
        latitude: _lokasi!.latitude,
        longitude: _lokasi!.longitude,
        pemilikId: user.id,
        foto: _foto,
      );
      if (!mounted) return;
      await context.read<TokoProvider>().muatToko();
      if (!mounted) return;
      _pesan('Toko berhasil didaftarkan');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _pesan(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftarkan Toko')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // ---- foto ----
          GestureDetector(
            onTap: _pilihFoto,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _bytes != null
                  ? Image.memory(_bytes!,
                      height: 160, width: double.infinity, fit: BoxFit.cover)
                  : Container(
                      height: 160,
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_a_photo, size: 36),
                            SizedBox(height: 8),
                            Text('Tambah foto toko'),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // ---- data toko ----
          TextField(
            controller: _nama,
            decoration: const InputDecoration(
                labelText: 'Nama toko', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _kategori,
            decoration: const InputDecoration(
                labelText: 'Kategori (mis. Aneka roti)',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _deskripsi,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'Deskripsi toko',
              hintText: 'Ceritakan tentang tokomu, jenis makanan, jam buka...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _alamat,
            maxLines: 2,
            decoration: const InputDecoration(
                labelText: 'Alamat lengkap', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),

          // ---- lokasi ----
          InkWell(
            onTap: _pilihLokasi,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(
                    color: _lokasi == null ? Colors.grey : _hijau),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on,
                      color: _lokasi == null ? Colors.grey : _hijau),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _lokasi == null
                              ? 'Pilih lokasi di peta'
                              : 'Lokasi sudah dipilih',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600),
                        ),
                        if (_lokasi != null)
                          Text(
                            '${_lokasi!.latitude.toStringAsFixed(6)}, '
                            '${_lokasi!.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          ElevatedButton(
            onPressed: _loading ? null : _simpan,
            style: ElevatedButton.styleFrom(
              backgroundColor: _hijau,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
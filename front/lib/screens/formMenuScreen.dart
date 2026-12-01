import 'dart:typed_data';
import 'package:Sirkula/providers/toko_provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/toko.dart';
import '../providers/auth_provider.dart';
import '../services/kelola_service.dart';
import '../utils.dart';
import 'beranda.dart'; // gambarJaringan

const _hijau = Color(0xFF319005);

class FormMenuScreen extends StatefulWidget {
  final int tokoId;
  final MenuToko? menu; // null = tambah baru
  const FormMenuScreen({super.key, required this.tokoId, this.menu});

  @override
  State<FormMenuScreen> createState() => _FormMenuScreenState();
}

class _FormMenuScreenState extends State<FormMenuScreen> {
  late final TextEditingController _nama;
  late final TextEditingController _deskripsi;
  late final TextEditingController _harga;
  late final TextEditingController _hargaNormal;
  late final TextEditingController _stok;
  late DateTime _batas;
  late bool _aktif;

  XFile? _foto;
  Uint8List? _bytes;
  bool _loading = false;

  bool get _edit => widget.menu != null;

  @override
  void initState() {
    super.initState();
    final m = widget.menu;
    _nama = TextEditingController(text: m?.nama);
    _deskripsi = TextEditingController(text: m?.deskripsi);
    _harga = TextEditingController(text: m?.harga.toString());
    _hargaNormal = TextEditingController(text: m?.hargaNormal?.toString());
    _stok = TextEditingController(text: (m?.stok ?? 1).toString());
    _batas = m?.batasJual ?? DateTime.now().add(const Duration(hours: 3));
    _aktif = m?.aktif ?? true;
  }

  @override
  void dispose() {
    _nama.dispose();
    _deskripsi.dispose();
    _harga.dispose();
    _hargaNormal.dispose();
    _stok.dispose();
    super.dispose();
  }

  void _pesan(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _pilihFoto() async {
    final f = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1080, imageQuality: 80);
    if (f == null) return;
    final b = await f.readAsBytes();
    setState(() {
      _foto = f;
      _bytes = b;
    });
  }

  Future<void> _pilihBatas() async {
    final sekarang = DateTime.now();
    final awal = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final tgl = await showDatePicker(
      context: context,
      initialDate: _batas.isBefore(awal) ? awal : _batas,
      firstDate: awal,
      lastDate: awal.add(const Duration(days: 30)),
    );
    if (tgl == null || !mounted) return;
    final jam = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_batas),
    );
    if (jam == null) return;
    setState(() => _batas = DateTime(tgl.year, tgl.month, tgl.day, jam.hour, jam.minute));
  }

  Future<void> _simpan() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final harga = int.tryParse(_harga.text.trim());
    final hargaNormal = int.tryParse(_hargaNormal.text.trim());
    final stok = int.tryParse(_stok.text.trim());

    if (_nama.text.trim().isEmpty) return _pesan('Nama produk wajib diisi');
    if (harga == null || harga <= 0) return _pesan('Harga jual tidak valid');
    if (hargaNormal != null && hargaNormal <= harga) {
      return _pesan('Harga normal harus lebih besar dari harga jual');
    }
    if (stok == null || stok < 0) return _pesan('Stok tidak valid');
    if (_aktif && _batas.isBefore(DateTime.now())) {
      return _pesan('Batas jual harus di waktu yang akan datang');
    }

    setState(() => _loading = true);
    try {
      await KelolaService().simpanMenu(
        userId: user.id,
        tokoId: widget.tokoId,
        menuId: widget.menu?.id,
        nama: _nama.text.trim(),
        deskripsi: _deskripsi.text.trim(),
        harga: harga,
        hargaNormal: hargaNormal,
        stok: stok,
        batasJual: _batas,
        aktif: _aktif,
        foto: _foto,
      );
      await context.read<TokoProvider>().muatToko();
      if (!mounted) return;
      Navigator.pop(context, true);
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
      appBar: AppBar(title: Text(_edit ? 'Ubah Produk' : 'Tambah Produk')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GestureDetector(
            onTap: _pilihFoto,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _bytes != null
                  ? Image.memory(_bytes!, height: 160, width: double.infinity, fit: BoxFit.cover)
                  : (_edit && (widget.menu!.gambar ?? '').isNotEmpty)
                      ? gambarJaringan(widget.menu!.gambar, double.infinity, 160, 0)
                      : Container(
                          height: 160,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.add_a_photo, size: 36),
                              SizedBox(height: 8),
                              Text('Foto produk'),
                            ]),
                          ),
                        ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nama,
            decoration: const InputDecoration(labelText: 'Nama produk', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _deskripsi,
            maxLines: 3,
            decoration: const InputDecoration(
                labelText: 'Deskripsi (isi, kondisi, alergen)',
                alignLabelWithHint: true,
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _hargaNormal,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Harga normal (Rp)', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _harga,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Harga jual (Rp)', border: OutlineInputBorder()),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _stok,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Stok (porsi)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pilihBatas,
            borderRadius: BorderRadius.circular(4),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Dijual sampai',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.schedule),
                helperText: 'Atur lebih awal dari perkiraan makanan mulai tidak layak dikonsumsi',
                helperMaxLines: 2,
              ),
              child: Text('${fmtBatas(_batas)}  (${sisaWaktu(_batas)})'),
            ),
          ),
          if (_edit)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Produk aktif (ditampilkan ke pembeli)'),
              value: _aktif,
              activeThumbColor: _hijau,
              onChanged: (v) => setState(() => _aktif = v),
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loading ? null : _simpan,
            style: ElevatedButton.styleFrom(
                backgroundColor: _hijau,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48)),
            child: _loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
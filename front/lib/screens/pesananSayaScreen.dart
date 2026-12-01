import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pesananSaya.dart';
import '../providers/auth_provider.dart';
import '../providers/pesanan_provider.dart';
import '../utils.dart';
import 'beranda.dart'; // rupiah & gambarJaringan
import 'ruteScreen.dart';

const _hijau = Color(0xFF319005);

class PesananSayaScreen extends StatefulWidget {
  const PesananSayaScreen({super.key});

  @override
  State<PesananSayaScreen> createState() => _PesananSayaScreenState();
}

class _PesananSayaScreenState extends State<PesananSayaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    final user = context.read<AuthProvider>().user;
    if (user != null) await context.read<PesananProvider>().muat(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PesananProvider>();

    Widget isi;
    if (p.isLoading && p.daftar.isEmpty) {
      isi = const Center(child: CircularProgressIndicator());
    } else if (p.error != null && p.daftar.isEmpty) {
      isi = Center(child: Text(p.error!));
    } else if (p.daftar.isEmpty) {
      isi = ListView(children: const [
        Padding(
          padding: EdgeInsets.all(48),
          child: Center(child: Text('Belum ada pesanan hari ini')),
        ),
      ]);
    } else {
      isi = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: p.daftar.length,
        itemBuilder: (_, i) => _KartuPesanan(pesanan: p.daftar[i]),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(title: const Text('Pesananmu hari ini')),
      body: RefreshIndicator(onRefresh: _muat, child: isi),
    );
  }
}

class _KartuPesanan extends StatelessWidget {
  final PesananSaya pesanan;
  const _KartuPesanan({required this.pesanan});

  Future<void> _hapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus pesanan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    try {
      await context.read<PesananProvider>().hapus(user.id, pesanan.id);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = switch (pesanan.status) {
      'dipesan' => Colors.orange,
      'diambil' => _hijau,
      'kedaluwarsa' => Colors.red,
      _ => Colors.grey,
    };
    final label = switch (pesanan.status) {
      'dipesan' => 'Menunggu diambil',
      'diambil' => 'Sudah diambil',
      'kedaluwarsa' => 'Waktu habis',
      _ => 'Dibatalkan',
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              gambarJaringan(pesanan.tokoGambar, 50, 50, 8),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${pesanan.jumlah}x ${pesanan.namaMenu}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(pesanan.tokoNama,
                        style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(label, style: TextStyle(fontSize: 10, color: warna)),
              ),
            ]),
            const SizedBox(height: 6),
            Text('${rupiah(pesanan.total)}  •  dipesan ${fmtJam(pesanan.dibuat)}',
                style: const TextStyle(fontSize: 12)),
            Text(pesanan.tokoAlamat,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.black54)),
            if (pesanan.status == 'kedaluwarsa')
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('Waktu pengambilan sudah habis',
                    style: TextStyle(fontSize: 11, color: Colors.red)),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: pesanan.status == 'dipesan'
                  ? OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => RuteScreen(toko: pesanan.toko)),
                      ),
                      icon: const Icon(Icons.directions, size: 18),
                      label: const Text('Lihat rute ke toko'),
                    )
                  : OutlinedButton.icon(
                      onPressed: () => _hapus(context),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Hapus'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
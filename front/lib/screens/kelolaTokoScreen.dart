import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dashboardtoko.dart';
import '../models/toko.dart';
import '../providers/auth_provider.dart';
import '../providers/toko_provider.dart';
import '../services/kelola_service.dart';
import '../utils.dart';
import 'beranda.dart'; // rupiah & gambarJaringan
import 'formMenuScreen.dart';

const _hijau = Color(0xFF319005);

class KelolaTokoScreen extends StatefulWidget {
  final Toko toko;
  const KelolaTokoScreen({super.key, required this.toko});

  @override
  State<KelolaTokoScreen> createState() => _KelolaTokoScreenState();
}

class _KelolaTokoScreenState extends State<KelolaTokoScreen> {
  final _service = KelolaService();
  late final int _userId;
  late Future<DashboardToko> _data;

  @override
  void initState() {
    super.initState();
    _userId = context.read<AuthProvider>().user!.id;
    _data = _service.dashboard(widget.toko.id, _userId);
  }

  Future<void> _muat() async {
    final f = _service.dashboard(widget.toko.id, _userId);
    setState(() => _data = f);
    try {
      await f;
    } catch (_) {}
    // segarkan beranda & peta supaya ikut berubah
    if (mounted) await context.read<TokoProvider>().muatToko();
  }

  void _pesan(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _bukaForm([MenuToko? menu]) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormMenuScreen(tokoId: widget.toko.id, menu: menu),
      ),
    );
    if (ok == true) _muat();
  }

  Future<void> _hapus(MenuToko m) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus "${m.nama}"?'),
        content: const Text('Riwayat pesanan tetap tersimpan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await _service.hapusMenu(m.id, _userId);
      _muat();
    } catch (e) {
      _pesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _ubahStatus(Pesanan p, String status) async {
    try {
      await _service.ubahStatusPesanan(p.id, _userId, status);
      _muat();
    } catch (e) {
      _pesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _hapusPesanan(Pesanan p) async {
    try {
      await _service.hapusPesanan(p.id, _userId, peran: 'toko');
      _muat();
    } catch (e) {
      _pesan(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F2),
        appBar: AppBar(
          title: Text(widget.toko.nama),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Produk'),
              Tab(text: 'Pesanan'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _bukaForm(),
          backgroundColor: _hijau,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Produk'),
        ),
        body: FutureBuilder<DashboardToko>(
          future: _data,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(snap.error.toString().replaceFirst('Exception: ', '')),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _muat,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              );
            }
            final d = snap.data!;
            return Column(
              children: [
                _Ringkasan(d: d),
                Expanded(
                  child: TabBarView(
                    children: [_daftarProduk(d), _daftarPesanan(d)],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ---------------- tab Produk ----------------
  Widget _daftarProduk(DashboardToko d) {
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
        children: d.menu.isEmpty
            ? const [
                Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: Text(
                      'Belum ada produk. Tekan + Produk untuk menambah.',
                    ),
                  ),
                ),
              ]
            : d.menu.map(_kartuProduk).toList(),
      ),
    );
  }

  Widget _kartuProduk(MenuToko m) {
    final warna = switch (m.status) {
      'Dijual' => _hijau,
      'Habis' => Colors.orange,
      'Kedaluwarsa' => Colors.red,
      _ => Colors.grey,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            gambarJaringan(m.gambar, 70, 70, 8),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      _Chip(m.status, warna),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    m.hargaNormal != null && m.hargaNormal! > m.harga
                        ? '${rupiah(m.harga)}  (normal ${rupiah(m.hargaNormal!)})'
                        : rupiah(m.harga),
                    style: const TextStyle(fontSize: 12),
                  ),
                  Text(
                    'Stok ${m.stok}  •  Terjual hari ini ${m.terjualHariIni}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  if (m.batasJual != null)
                    Text(
                      m.kedaluwarsa
                          ? 'Batas jual lewat (${fmtBatas(m.batasJual!)})'
                          : 'Dijual sampai ${fmtBatas(m.batasJual!)} (${sisaWaktu(m.batasJual!)})',
                      style: TextStyle(
                        fontSize: 11,
                        color: m.kedaluwarsa ? Colors.red : Colors.black54,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) => v == 'edit' ? _bukaForm(m) : _hapus(m),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                PopupMenuItem(value: 'hapus', child: Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- tab Pesanan ----------------
  Widget _daftarPesanan(DashboardToko d) {
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
        children: d.pesanan.isEmpty
            ? const [
                Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text('Belum ada pesanan masuk.')),
                ),
              ]
            : d.pesanan.map(_kartuPesanan).toList(),
      ),
    );
  }

  Widget _kartuPesanan(Pesanan p) {
    final warna = switch (p.status) {
      'dipesan' => Colors.orange,
      'diambil' => _hijau,
      'kedaluwarsa' => Colors.red,
      _ => Colors.grey,
    };
    final label = switch (p.status) {
      'dipesan' => 'Menunggu',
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${p.jumlah}x ${p.namaMenu}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                _Chip(label, warna),
              ],
            ),
            Text(
              '${p.pemesan}  •  ${rupiah(p.total)}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              fmtBatas(p.dibuat),
              style: const TextStyle(fontSize: 11, color: Colors.black54),
            ),
            if (p.status == 'dipesan')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => _ubahStatus(p, 'dibatalkan'),
                      child: const Text('Batalkan'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _ubahStatus(p, 'diambil'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _hijau,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Sudah diambil'),
                    ),
                  ],
                ),
              ),

            if (p.status != 'dipesan')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  onPressed: () => _hapusPesanan(p),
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

class _Ringkasan extends StatelessWidget {
  final DashboardToko d;
  const _Ringkasan({required this.d});

  @override
  Widget build(BuildContext context) {
    Widget kotak(String judul, String isi, IconData ikon) => Expanded(
      child: Card(
        margin: const EdgeInsets.all(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(ikon, color: _hijau),
              const SizedBox(height: 4),
              Text(
                isi,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                judul,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          kotak('Terjual hari ini', '${d.terjualHariIni}', Icons.shopping_bag),
          kotak(
            'Pendapatan hari ini',
            rupiah(d.pendapatanHariIni),
            Icons.payments,
          ),
          kotak('Pesanan menunggu', '${d.menunggu}', Icons.pending_actions),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String teks;
  final Color warna;
  const _Chip(this.teks, this.warna);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: warna.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(teks, style: TextStyle(fontSize: 10, color: warna)),
  );
}

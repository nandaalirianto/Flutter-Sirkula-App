import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pesanan_provider.dart';
import '../models/toko.dart';
import '../providers/auth_provider.dart';
import '../providers/toko_provider.dart';
import '../services/kelola_service.dart';
import '../utils.dart';
import 'beranda.dart';
import 'ruteScreen.dart';

Future<void> tampilkanPesan(BuildContext context, Toko toko, MenuToko menu) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PesanSheet(toko: toko, menu: menu),
  );
}

class _PesanSheet extends StatefulWidget {
  final Toko toko;
  final MenuToko menu;
  const _PesanSheet({required this.toko, required this.menu});

  @override
  State<_PesanSheet> createState() => _PesanSheetState();
}

class _PesanSheetState extends State<_PesanSheet> {
  int _jumlah = 1;
  bool _loading = false;
  bool _berhasil = false;

  Future<void> _pesan() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() => _loading = true);
    try {
      await KelolaService().buatPesanan(user.id, widget.menu.id, _jumlah);
      context.read<PesananProvider>().muat(user.id);
      if (!mounted) return;
      context.read<TokoProvider>().muatToko(); // stok di beranda ikut berkurang
      setState(() => _berhasil = true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.menu;
    final t = widget.toko;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: _berhasil ? _sukses(t) : _form(m, t),
    );
  }

  Widget _form(MenuToko m, Toko t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          gambarJaringan(m.gambar, 80, 80, 8),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(t.nama, style: const TextStyle(color: Colors.black54)),
              Text(rupiah(m.harga), style: const TextStyle(fontWeight: FontWeight.w600)),
              if (m.batasJual != null)
                Text('Dijual sampai ${fmtBatas(m.batasJual!)}',
                    style: const TextStyle(fontSize: 12, color: Colors.red)),
            ]),
          ),
        ]),
        if (m.deskripsi.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(m.deskripsi),
        ],
        const SizedBox(height: 12),
        Row(children: [
          const Text('Jumlah'),
          const Spacer(),
          IconButton(
            onPressed: _jumlah > 1 ? () => setState(() => _jumlah--) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$_jumlah', style: const TextStyle(fontSize: 16)),
          IconButton(
            onPressed: _jumlah < m.stok ? () => setState(() => _jumlah++) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ]),
        Text('Sisa stok ${m.stok}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _loading ? null : _pesan,
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF319005),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48)),
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('Pesan • ${rupiah(m.harga * _jumlah)}'),
        ),
      ],
    );
  }

  Widget _sukses(Toko t) {
    final nav = Navigator.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, color: Color(0xFF319005), size: 56),
        const SizedBox(height: 8),
        const Text('Pesanan berhasil dibuat',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Ambil pesananmu di ${t.nama}', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () {
            nav.pop();
            nav.push(MaterialPageRoute(builder: (_) => RuteScreen(toko: t)));
          },
          icon: const Icon(Icons.directions),
          label: const Text('Lihat lokasi & rute'),
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF319005),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48)),
        ),
        TextButton(onPressed: () => nav.pop(), child: const Text('Tutup')),
      ],
    );
  }
}
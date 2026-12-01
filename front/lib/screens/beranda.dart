import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../utils.dart';
import 'pesanSheet.dart';
import '../models/toko.dart';
import '../providers/auth_provider.dart';
import '../providers/toko_provider.dart';
import '../services/toko_services.dart'; // BARU: untuk baseUrl
import '../providers/pesanan_provider.dart';
import 'pesananSayaScreen.dart';

String rupiah(int n) =>
    'Rp ${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

// BERUBAH: mendukung path relatif dari database
Widget gambarJaringan(String? url, double w, double h, double radius) {
  Widget fotoCadangan() => Container(
    width: w,
    height: h,
    color: const Color(0xFFEEEEEE),
    child: Icon(
      Icons.fastfood,
      color: Colors.grey,
      size: (w < h ? w : h) * 0.4,
    ),
  );

  String? alamat;
  if (url != null && url.isNotEmpty) {
    alamat = url.startsWith('/') ? '${TokoService.baseUrl}$url' : url;
  }

  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: alamat != null
        ? Image.network(
            alamat,
            width: w,
            height: h,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fotoCadangan(),
          )
        : fotoCadangan(),
  );
}

class homesirkula extends StatefulWidget {
  const homesirkula({super.key});

  @override
  State<homesirkula> createState() => _homesirkulaState();
}

class _homesirkulaState extends State<homesirkula> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user != null) context.read<PesananProvider>().muat(user.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        leadingWidth: 72,
        titleSpacing: 2,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 14, bottom: 14),
          child: Image.asset('assets/images/iconapk.png', fit: BoxFit.contain),
        ),
        centerTitle: false,
        title: Text(
          'Halo, ${user.name} 🖐️',
          style: const TextStyle(fontSize: 18, fontFamily: 'Poppins'),
        ),
        actions: [
          Consumer<PesananProvider>(
            builder: (_, pesanan, __) => IconButton(
              icon: Badge(
                isLabelVisible: pesanan.jumlah > 0,
                label: Text('${pesanan.jumlah}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              color: const Color.fromARGB(255, 49, 144, 5),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PesananSayaScreen()),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 16.0, left: 8.0),
            child: CircleAvatar(
              backgroundColor: const Color.fromARGB(255, 49, 144, 5),
              child: Text(initial, style: const TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<TokoProvider>(
          builder: (context, p, _) {
            return RefreshIndicator(
              onRefresh: () => context.read<TokoProvider>().muatToko(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const _BannerAtas(),
                  const _Judulsection(),
                  if (p.isLoading && p.daftarToko.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (p.tokoAktif.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('Belum ada produk yang dijual saat ini'),
                      ),
                    )
                  else if (p.daftarToko.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('Belum ada toko')),
                    )
                  else
                    ...p.daftarToko.map((t) => _BlokToko(toko: t)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BannerAtas extends StatelessWidget {
  const _BannerAtas();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Image.asset(
              'assets/images/Banner aplikasi sirkula.jpeg',
              width: double.infinity,
              height: 174,
              fit: BoxFit.cover,
            ),
            Positioned(
              bottom: 20,
              right: 25,
              child: ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 44, 79, 4),
                  foregroundColor: Colors.yellow,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                ),
                icon: const FaIcon(FontAwesomeIcons.bowlFood, size: 20),
                label: const Text(
                  'Cari makan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w100,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Judulsection extends StatelessWidget {
  const _Judulsection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF1DB954),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Toko Terdekat',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F6EC),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Buka Sekarang',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1DB954),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlokToko extends StatelessWidget {
  final Toko toko;
  const _BlokToko({required this.toko});

  @override
  Widget build(BuildContext context) {
    final menu = toko.menuAktif;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderToko(toko: toko),
          const SizedBox(height: 16),

          // judul + chip jumlah menu
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(left: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      left: BorderSide(color: Color(0xFF319005), width: 3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Menu-menu yang ada di ${toko.nama}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (toko.deskripsi.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          toko.deskripsi,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${menu.length} Menu Tersedia',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF319005),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (menu.isEmpty)
            const Text('Belum ada menu',
                style: TextStyle(fontFamily: 'Poppins', fontSize: 12))
          else
            SizedBox(
              height: 165,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: menu.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => _KartuMenu(menu: menu[i], toko: toko),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeaderToko extends StatefulWidget {
  final Toko toko;
  const _HeaderToko({required this.toko});

  @override
  State<_HeaderToko> createState() => _HeaderTokoState();
}

class _HeaderTokoState extends State<_HeaderToko> {
  bool _suka = false;

  @override
  Widget build(BuildContext context) {
    final toko = widget.toko;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        gambarJaringan(toko.gambar, 83, 83, 8),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      toko.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  InkWell(
                    onTap: () => setState(() => _suka = !_suka),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        _suka ? Icons.favorite : Icons.favorite_border,
                        size: 22,
                        color: _suka ? Colors.red : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.star, size: 16, color: Color(0xFFFF9800)),
                  const SizedBox(width: 4),
                  Text(toko.rating.toStringAsFixed(1),
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  if (toko.kategori != null) ...[
                    const SizedBox(width: 8),
                    Container(width: 1, height: 12, color: Colors.black26),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(toko.kategori!,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontFamily: 'Poppins', fontSize: 12)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: const Color(0xFF8B8B8B), width: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on, size: 14),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(toko.alamat,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KartuMenu extends StatelessWidget {
  final MenuToko menu;
  final Toko toko;
  const _KartuMenu({required this.menu, required this.toko});

  @override
  Widget build(BuildContext context) {
    final diskon = menu.diskonPersen;

    return GestureDetector(
      onTap: () => tampilkanPesan(context, toko, menu),
      child: SizedBox(
        width: 115,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                children: [
                  gambarJaringan(menu.gambar, 115, 75, 0),
                  if (diskon != null)
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE5173F),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(8),
                          ),
                        ),
                        child: Text(
                          '-$diskon%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            if (menu.batasJual != null)
              Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    size: 12,
                    color: Color(0xFFE5173F),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      fmtBatas(menu.batasJual!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 4),
            Text(
              menu.nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF4C4C4C),
                fontFamily: 'Poppins',
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 5,
              children: [
                Text(
                  rupiah(menu.harga),
                  style: const TextStyle(
                    color: Color(0xFF4C4C4C),
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (menu.hargaNormal != null && diskon != null)
                  Text(
                    rupiah(menu.hargaNormal!),
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

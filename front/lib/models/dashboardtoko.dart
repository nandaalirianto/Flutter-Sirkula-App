import 'toko.dart';

class Pesanan {
  final int id;
  final String namaMenu;
  final int jumlah;
  final int total;
  final String status;
  final String pemesan;
  final DateTime dibuat;

  Pesanan({
    required this.id,
    required this.namaMenu,
    required this.jumlah,
    required this.total,
    required this.status,
    required this.pemesan,
    required this.dibuat,
  });

  factory Pesanan.fromJson(Map<String, dynamic> j) => Pesanan(
        id: j['id'],
        namaMenu: j['nama_menu'],
        jumlah: (j['jumlah'] as num).toInt(),
        total: (j['total'] as num).toInt(),
        status: j['status'],
        pemesan: j['pemesan'] ?? '-',
        dibuat: DateTime.parse(j['dibuat_pada']).toLocal(),
      );
}

class DashboardToko {
  final int terjualHariIni;
  final int pendapatanHariIni;
  final int menunggu;
  final List<MenuToko> menu;
  final List<Pesanan> pesanan;

  DashboardToko({
    required this.terjualHariIni,
    required this.pendapatanHariIni,
    required this.menunggu,
    required this.menu,
    required this.pesanan,
  });

  factory DashboardToko.fromJson(Map<String, dynamic> j) {
    final r = j['ringkasan'] as Map<String, dynamic>;
    return DashboardToko(
      terjualHariIni: (r['terjual'] as num).toInt(),
      pendapatanHariIni: (r['pendapatan'] as num).toInt(),
      menunggu: (r['menunggu'] as num).toInt(),
      menu: (j['menu'] as List).map((e) => MenuToko.fromJson(e)).toList(),
      pesanan: (j['pesanan'] as List).map((e) => Pesanan.fromJson(e)).toList(),
    );
  }
}
import 'toko.dart';

class PesananSaya {
  final int id;
  final String namaMenu;
  final int jumlah;
  final int total;
  final String status;
  final DateTime dibuat;
  final int tokoId;
  final String tokoNama;
  final String tokoAlamat;
  final String? tokoGambar;
  final double? latitude;
  final double? longitude;

  PesananSaya({
    required this.id,
    required this.namaMenu,
    required this.jumlah,
    required this.total,
    required this.status,
    required this.dibuat,
    required this.tokoId,
    required this.tokoNama,
    required this.tokoAlamat,
    this.tokoGambar,
    this.latitude,
    this.longitude,
  });

  factory PesananSaya.fromJson(Map<String, dynamic> j) => PesananSaya(
        id: j['id'],
        namaMenu: j['nama_menu'],
        jumlah: (j['jumlah'] as num).toInt(),
        total: (j['total'] as num).toInt(),
        status: j['status'],
        dibuat: DateTime.parse(j['dibuat_pada']).toLocal(),
        tokoId: j['toko_id'],
        tokoNama: j['toko_nama'],
        tokoAlamat: j['toko_alamat'] ?? '',
        tokoGambar: j['toko_gambar'],
        latitude: (j['latitude'] as num?)?.toDouble(),
        longitude: (j['longitude'] as num?)?.toDouble(),
      );

  /// Objek Toko ringan untuk dikirim ke RuteScreen
  Toko get toko => Toko(
        id: tokoId,
        nama: tokoNama,
        alamat: tokoAlamat,
        deskripsi: '',
        menu: const [],
        gambar: tokoGambar,
        latitude: latitude,
        longitude: longitude,
      );
}
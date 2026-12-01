class MenuToko {
  final int id;
  final String nama;
  final int harga;
  final String deskripsi;
  final int? hargaNormal;
  final String? jamMulai;
  final String? jamSelesai;
  final String? gambar;
  final int stok;
  final DateTime? batasJual;
  final bool aktif;
  final int terjualHariIni;

  MenuToko({
    required this.id,
    required this.nama,
    required this.harga,
    this.hargaNormal,
    this.deskripsi = '',
    this.jamMulai,
    this.jamSelesai,
    this.gambar,
    this.stok = 0,
    this.batasJual,
    this.aktif = true,
    this.terjualHariIni = 0,
  });

  bool get kedaluwarsa =>
      batasJual != null && batasJual!.isBefore(DateTime.now());

  String get status {
    if (!aktif) return 'Nonaktif';
    if (kedaluwarsa) return 'Kedaluwarsa';
    if (stok <= 0) return 'Habis';
    return 'Dijual';
  }

  int? get diskonPersen {
    if (hargaNormal == null || hargaNormal! <= 0 || hargaNormal! <= harga)
      return null;
    return (((hargaNormal! - harga) / hargaNormal!) * 100).round();
  }

  factory MenuToko.fromJson(Map<String, dynamic> json) {
    return MenuToko(
      id: json['id'],
      nama: json['nama'],
      harga: (json['harga'] as num).toInt(),
      hargaNormal: (json['harga_normal'] as num?)?.toInt(),
      deskripsi: json['deskripsi'] ?? '',
      jamMulai: json['jam_mulai'],
      jamSelesai: json['jam_selesai'],
      gambar: json['gambar'],
      stok: (json['stok'] as num?)?.toInt() ?? 0,
      batasJual: json['batas_jual'] != null
          ? DateTime.parse(json['batas_jual']).toLocal()
          : null,
      aktif: json['aktif'] ?? true,
      terjualHariIni: (json['terjual_hari_ini'] as num?)?.toInt() ?? 0,
    );
  }
}

class Toko {
  final int id;
  final String nama;
  final String alamat;
  final String deskripsi;
  final String? kategori;
  final String? gambar;
  final double rating;
  final List<MenuToko> menu;
  final double? latitude;
  final double? longitude;
  final double? jarakKm;

  List<MenuToko> get menuAktif =>
    menu.where((m) => !m.kedaluwarsa && m.stok > 0).toList();

  // di fromJson:
  Toko({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.deskripsi,
    required this.menu,
    this.kategori,
    this.gambar,
    this.rating = 0,
    this.latitude,
    this.longitude,
    this.jarakKm,
  });

  factory Toko.fromJson(Map<String, dynamic> json) {
    return Toko(
      id: json['id'],
      nama: json['nama'],
      alamat: json['alamat'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      kategori: json['kategori'],
      gambar: json['gambar'],
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      menu: ((json['menu'] ?? []) as List)
          .map((e) => MenuToko.fromJson(e))
          .toList(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      jarakKm: (json['jarak_km'] as num?)?.toDouble(),
    );
  }
}

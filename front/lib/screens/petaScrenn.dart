import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/toko.dart';
import '../providers/toko_provider.dart';
import '../utils.dart';
import 'beranda.dart'; // rupiah & gambarJaringan
import 'pesanSheet.dart';
import 'ruteScreen.dart';

const _hijau = Color(0xFF319005);

class PetaScreen extends StatefulWidget {
  const PetaScreen({super.key});
  @override
  State<PetaScreen> createState() => _PetaScreenState();
}

class _PetaScreenState extends State<PetaScreen> {
  final _mapController = MapController();
  LatLng _posisi = const LatLng(-6.9932, 110.4203);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _ambilLokasi() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) return;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      _posisi = LatLng(p.latitude, p.longitude);
    } catch (_) {}
  }

  Future<void> _muat() async {
    await _ambilLokasi();
    if (mounted) setState(() => _loading = false);
  }

  void _bukaToko(Toko t) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SheetToko(tokoId: t.id, posisi: _posisi),
    );
  }

  Widget _penanda(Toko t) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: _hijau,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4),
              ],
            ),
            child: gambarJaringan(t.gambar, 40, 40, 20),
          ),
          const Icon(Icons.arrow_drop_down, color: _hijau, size: 18),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    // hanya toko yang punya produk aktif dan koordinat
    final daftar = context
        .watch<TokoProvider>()
        .tokoAktif
        .where((t) => t.latitude != null && t.longitude != null)
        .toList();

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(initialCenter: _posisi, initialZoom: 15),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.sirkula',
            ),
            MarkerLayer(markers: [
              Marker(
                point: _posisi,
                width: 40,
                height: 40,
                child: const Icon(Icons.my_location, color: Colors.blue, size: 32),
              ),
              ...daftar.map(
                (t) => Marker(
                  point: LatLng(t.latitude!, t.longitude!),
                  width: 48,
                  height: 66,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    onTap: () => _bukaToko(t),
                    child: _penanda(t),
                  ),
                ),
              ),
            ]),
          ],
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: FloatingActionButton.small(
            heroTag: 'pusatkan',
            onPressed: () => _mapController.move(_posisi, 15),
            child: const Icon(Icons.my_location),
          ),
        ),
      ],
    );
  }
}

// ---------- isi bottom sheet: info toko + produk aktif + pesan ----------
class _SheetToko extends StatelessWidget {
  final int tokoId;
  final LatLng posisi;
  const _SheetToko({required this.tokoId, required this.posisi});

  @override
  Widget build(BuildContext context) {
    final cocok =
        context.watch<TokoProvider>().tokoAktif.where((t) => t.id == tokoId).toList();

    if (cocok.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 40),
        child: Text('Toko ini sudah tidak menjual produk.'),
      );
    }

    final t = cocok.first;
    final produk = t.menuAktif;
    final jarakKm = Geolocator.distanceBetween(
            posisi.latitude, posisi.longitude, t.latitude!, t.longitude!) /
        1000;

    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.75),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              gambarJaringan(t.gambar, 70, 70, 8),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.nama,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  if (t.kategori != null) Text(t.kategori!),
                  Text(t.alamat,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Text('${jarakKm.toStringAsFixed(1)} km dari kamu (garis lurus)',
                      style: const TextStyle(color: _hijau, fontSize: 12)),
                ]),
              ),
            ]),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => RuteScreen(toko: t)));
              },
              icon: const Icon(Icons.directions),
              label: const Text('Lihat rute'),
            ),
            const Divider(height: 24),
            Text('Produk tersedia (${produk.length})',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: produk.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final m = produk[i];
                  return Row(children: [
                    gambarJaringan(m.gambar, 56, 56, 8),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        Row(children: [
                          Text(rupiah(m.harga),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          if (m.hargaNormal != null && m.diskonPersen != null) ...[
                            const SizedBox(width: 6),
                            Text(rupiah(m.hargaNormal!),
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough)),
                          ],
                        ]),
                        Text(
                          'Stok ${m.stok}'
                          '${m.batasJual != null ? '  •  ${sisaWaktu(m.batasJual!)}' : ''}',
                          style: const TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ]),
                    ),
                    ElevatedButton(
                      onPressed: () => tampilkanPesan(context, t, m),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: _hijau, foregroundColor: Colors.white),
                      child: const Text('Pesan'),
                    ),
                  ]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
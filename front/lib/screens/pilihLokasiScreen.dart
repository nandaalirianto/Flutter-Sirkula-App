import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class PilihLokasiScreen extends StatefulWidget {
  final LatLng? awal;
  const PilihLokasiScreen({super.key, this.awal});

  @override
  State<PilihLokasiScreen> createState() => _PilihLokasiScreenState();
}

class _PilihLokasiScreenState extends State<PilihLokasiScreen> {
  final _mapController = MapController();
  LatLng _pusat = const LatLng(-6.9932, 110.4203); // default: Semarang
  LatLng? _dipilih;

  @override
  void initState() {
    super.initState();
    if (widget.awal != null) {
      _pusat = widget.awal!;
      _dipilih = widget.awal;
    } else {
      _lokasiSaya(pindahkanPeta: true);
    }
  }

  Future<void> _lokasiSaya({bool pindahkanPeta = false}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) return;

      final p = await Geolocator.getCurrentPosition();
      final titik = LatLng(p.latitude, p.longitude);
      if (!mounted) return;
      setState(() {
        _pusat = titik;
        if (!pindahkanPeta) _dipilih = titik;
      });
      _mapController.move(titik, 17);
    } catch (_) {
      // lokasi gagal: tetap pakai posisi default
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Lokasi Toko')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _pusat,
              initialZoom: 16,
              onTap: (_, titik) => setState(() => _dipilih = titik),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.sirkula',
              ),
              if (_dipilih != null)
                MarkerLayer(markers: [
                  Marker(
                    point: _dipilih!,
                    width: 48,
                    height: 48,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_on,
                        color: Colors.red, size: 48),
                  ),
                ]),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _dipilih == null
                      ? 'Ketuk peta untuk menandai lokasi toko'
                      : 'Lat ${_dipilih!.latitude.toStringAsFixed(6)}, '
                          'Lng ${_dipilih!.longitude.toStringAsFixed(6)}',
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
                ),
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 90,
            child: FloatingActionButton.small(
              heroTag: 'lokasiSaya',
              onPressed: _lokasiSaya,
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed:
                _dipilih == null ? null : () => Navigator.pop(context, _dipilih),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF319005),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Gunakan lokasi ini'),
          ),
        ),
      ),
    );
  }
}
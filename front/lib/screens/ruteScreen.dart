import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/toko.dart';

class RuteScreen extends StatefulWidget {
  final Toko toko;
  const RuteScreen({super.key, required this.toko});

  @override
  State<RuteScreen> createState() => _RuteScreenState();
}

class _RuteScreenState extends State<RuteScreen> {
  LatLng? _user;
  List<LatLng> _garis = [];
  double? _jarakM;
  double? _durasiS;
  String? _info;
  bool _loading = true;

  LatLng? get _tujuan => (widget.toko.latitude != null && widget.toko.longitude != null)
      ? LatLng(widget.toko.latitude!, widget.toko.longitude!)
      : null;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<LatLng?> _lokasiUser() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) return null;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<void> _muat() async {
    final tujuan = _tujuan;
    if (tujuan == null) {
      setState(() {
        _info = 'Toko ini belum punya koordinat lokasi';
        _loading = false;
      });
      return;
    }

    final user = await _lokasiUser();
    if (user == null) {
      setState(() {
        _info = 'Lokasimu tidak tersedia. Aktifkan izin lokasi untuk melihat rute.';
        _loading = false;
      });
      return;
    }

    try {
      final url = 'https://router.project-osrm.org/route/v1/driving/'
          '${user.longitude},${user.latitude};${tujuan.longitude},${tujuan.latitude}'
          '?overview=full&geometries=geojson';
      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      final r = jsonDecode(res.body)['routes'][0];
      _garis = (r['geometry']['coordinates'] as List)
          .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
          .toList();
      _jarakM = (r['distance'] as num).toDouble();
      _durasiS = (r['duration'] as num).toDouble();
    } catch (_) {
      // cadangan: garis lurus
      _garis = [user, tujuan];
      _jarakM = Geolocator.distanceBetween(
          user.latitude, user.longitude, tujuan.latitude, tujuan.longitude);
      _info = 'Rute jalan tidak tersedia, menampilkan garis lurus';
    }

    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.toko;
    return Scaffold(
      appBar: AppBar(title: Text('Rute ke ${t.nama}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Stack(children: [_peta(), _panel(t)]),
    );
  }

  Widget _peta() {
    final tujuan = _tujuan;
    if (tujuan == null) return const SizedBox.expand();

    final options = _user != null
        ? MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: LatLngBounds.fromPoints([_user!, tujuan]),
              padding: const EdgeInsets.fromLTRB(48, 48, 48, 200),
            ),
          )
        : MapOptions(initialCenter: tujuan, initialZoom: 16);

    return FlutterMap(
      options: options,
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.sirkula',
        ),
        if (_garis.isNotEmpty)
          PolylineLayer(polylines: [
            Polyline(points: _garis, strokeWidth: 5, color: Colors.blue),
          ]),
        MarkerLayer(markers: [
          if (_user != null)
            Marker(
              point: _user!,
              width: 36,
              height: 36,
              child: const Icon(Icons.my_location, color: Colors.blue, size: 32),
            ),
          Marker(
            point: tujuan,
            width: 44,
            height: 44,
            alignment: Alignment.topCenter,
            child: const Icon(Icons.location_on, color: Colors.red, size: 44),
          ),
        ]),
      ],
    );
  }

  Widget _panel(Toko t) {
    return Positioned(
      left: 12,
      right: 12,
      bottom: 12,
      child: SafeArea(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.nama,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(t.alamat,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
                if (_jarakM != null) ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.straighten, size: 18, color: Color(0xFF319005)),
                    const SizedBox(width: 6),
                    Text('${(_jarakM! / 1000).toStringAsFixed(1)} km',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (_durasiS != null) ...[
                      const SizedBox(width: 16),
                      const Icon(Icons.timer_outlined, size: 18, color: Color(0xFF319005)),
                      const SizedBox(width: 6),
                      Text('±${(_durasiS! / 60).round()} menit berkendara',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ]),
                ],
                if (_info != null) ...[
                  const SizedBox(height: 6),
                  Text(_info!, style: const TextStyle(fontSize: 12, color: Colors.orange)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
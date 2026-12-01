String _dua(int n) => n.toString().padLeft(2, '0');

String fmtJam(DateTime d) => '${_dua(d.hour)}:${_dua(d.minute)}';

String fmtBatas(DateTime d) {
  final now = DateTime.now();
  final hariIni = d.year == now.year && d.month == now.month && d.day == now.day;
  return hariIni ? 'hari ini ${fmtJam(d)}' : '${_dua(d.day)}/${_dua(d.month)} ${fmtJam(d)}';
}

String sisaWaktu(DateTime d) {
  final s = d.difference(DateTime.now());
  if (s.isNegative) return 'sudah lewat';
  if (s.inMinutes < 60) return '${s.inMinutes} menit lagi';
  if (s.inHours < 24) return '${s.inHours} jam lagi';
  return '${s.inDays} hari lagi';
}
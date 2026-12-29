const _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember'
];

/// 1021010 -> Rp 1.021.010
String formatRupiah(int n) {
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    buf.write(s[i]);
    final pos = s.length - i - 1;
    if (pos > 0 && pos % 3 == 0) buf.write('.');
  }
  return '${n < 0 ? '- ' : ''}Rp ${buf.toString()}';
}

/// 500000 -> 500 rb, 69000 -> 69 rb
String formatSingkat(int n) {
  if (n < 1000) return '$n';
  if (n % 1000 == 0) return '${n ~/ 1000} rb';
  return '${(n / 1000).toStringAsFixed(1)} rb';
}

/// 2026-12-22 -> 22 Desember 2026
String formatTanggal(String ymd) {
  final p = ymd.split('-');
  if (p.length != 3) return ymd;
  final m = int.tryParse(p[1]) ?? 0;
  if (m < 1 || m > 12) return ymd;
  return '${int.tryParse(p[2]) ?? p[2]} ${_namaBulan[m - 1]} ${p[0]}';
}

/// DateTime -> 2026-12 (param API)
String bulanParam(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// DateTime -> Desember 2026 (label)
String bulanLabel(DateTime d) => '${_namaBulan[d.month - 1]} ${d.year}';

/// DateTime -> 2026-12-22 (body API)
String tanggalKirim(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

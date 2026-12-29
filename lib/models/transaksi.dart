class Transaksi {
  final int id;
  final String tipe; // masuk | keluar
  final int nominal;
  final String kategori;
  final String catatan;
  final String tanggal; // YYYY-MM-DD

  const Transaksi({
    required this.id,
    required this.tipe,
    required this.nominal,
    required this.kategori,
    required this.catatan,
    required this.tanggal,
  });

  factory Transaksi.fromJson(Map<String, dynamic> j) => Transaksi(
        id: (j['id'] as num?)?.toInt() ?? 0,
        tipe: j['tipe']?.toString() ?? 'keluar',
        nominal: (j['nominal'] as num?)?.toInt() ?? 0,
        kategori: j['kategori']?.toString() ?? 'lain-lain',
        catatan: j['catatan']?.toString() ?? '',
        tanggal: j['tanggal']?.toString() ?? '',
      );

  bool get isMasuk => tipe == 'masuk';

  Map<String, dynamic> toInput() => {
        'tipe': tipe,
        'nominal': nominal,
        'kategori': kategori,
        'catatan': catatan,
        'tanggal': tanggal,
      };
}

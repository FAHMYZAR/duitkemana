class KategoriTotal {
  final String kategori;
  final int total;
  final int jumlah;

  const KategoriTotal({
    required this.kategori,
    required this.total,
    required this.jumlah,
  });

  factory KategoriTotal.fromJson(Map<String, dynamic> j) => KategoriTotal(
        kategori: j['kategori']?.toString() ?? 'lain-lain',
        total: (j['total'] as num?)?.toInt() ?? 0,
        jumlah: (j['jumlah'] as num?)?.toInt() ?? 0,
      );
}

class Ringkasan {
  final String bulan;
  final int saldoTotal;
  final int totalMasuk;
  final int totalKeluar;
  final int jumlahTransaksi;
  final List<KategoriTotal> pengeluaranPerKategori;
  final List<KategoriTotal> pemasukanPerKategori;
  final String? kategoriTerboros;

  const Ringkasan({
    required this.bulan,
    required this.saldoTotal,
    required this.totalMasuk,
    required this.totalKeluar,
    required this.jumlahTransaksi,
    required this.pengeluaranPerKategori,
    required this.pemasukanPerKategori,
    required this.kategoriTerboros,
  });

  factory Ringkasan.fromJson(Map<String, dynamic> j) {
    List<KategoriTotal> list(String key) => ((j[key] as List?) ?? [])
        .whereType<Map>()
        .map((e) => KategoriTotal.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return Ringkasan(
      bulan: j['bulan']?.toString() ?? '',
      saldoTotal: (j['saldo_total'] as num?)?.toInt() ?? 0,
      totalMasuk: (j['total_masuk'] as num?)?.toInt() ?? 0,
      totalKeluar: (j['total_keluar'] as num?)?.toInt() ?? 0,
      jumlahTransaksi: (j['jumlah_transaksi'] as num?)?.toInt() ?? 0,
      pengeluaranPerKategori: list('pengeluaran_per_kategori'),
      pemasukanPerKategori: list('pemasukan_per_kategori'),
      kategoriTerboros: j['kategori_terboros']?.toString(),
    );
  }
}

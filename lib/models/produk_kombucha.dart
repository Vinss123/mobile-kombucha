enum KategoriProduk {
  readyJual('Ready Jual', 'botol'),
  fermentasi('Fermentasi', 'botol'),
  bahanKemasan('Bahan & Kemasan', 'pcs');

  const KategoriProduk(this.label, this.satuan);

  final String label;
  final String satuan;

  static KategoriProduk dariString(String? val) {
    for (final k in KategoriProduk.values) {
      if (k.name == val || k.label == val) return k;
    }
    return KategoriProduk.readyJual;
  }
}

const int batasStokMenipis = 5;

class ProdukKombucha {
  const ProdukKombucha({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.hargaModal,
    required this.hargaJual,
    required this.stok,
    this.terjual = 0,
    this.batch = '',
    this.keterangan = '',
  });

  final String id;
  final String nama;
  final KategoriProduk kategori;

  /// Untuk Ready Jual & Fermentasi: Total Modal 1 Batch (Rp).
  /// Untuk Bahan & Kemasan: Harga beli (Rp).
  final int hargaModal;

  /// Harga jual per botol (Rp).
  final int hargaJual;

  /// Sisa stok botol / pcs saat ini.
  final int stok;

  /// Jumlah botol yang sudah laku terjual dari batch ini.
  final int terjual;

  /// Contoh: "Batch 1", "Batch 2".
  final String batch;

  final String keterangan;

  /// Total botol yang dihasilkan dalam 1 batch ini.
  int get totalBotolBatch => stok + terjual;

  /// HPP per botol dihitung otomatis dari Modal Batch / Total Botol Batch.
  int get modalPerBotol =>
      totalBotolBatch > 0 ? (hargaModal / totalBotolBatch).round() : 0;

  /// Untung bersih per botol.
  int get profitPerBotol => hargaJual - modalPerBotol;

  /// Modal produksi permanen per batch (tidak berubah saat botol terjual).
  int get modalProduksi => hargaModal;

  /// Uang masuk kotor dari botol yang sudah terjual.
  int get omzetLaku => hargaJual * terjual;

  /// Profit bersih terealisasi dari botol yang sudah terjual.
  int get profitLaku => totalBotolBatch > 0
      ? (hargaJual * terjual) - ((hargaModal * terjual) / totalBotolBatch).round()
      : 0;

  /// Potensi profit bersih dari sisa stok yang belum terjual.
  int get potensiSisa => totalBotolBatch > 0
      ? (hargaJual * stok) - ((hargaModal * stok) / totalBotolBatch).round()
      : 0;

  bool get stokMenipis =>
      kategori == KategoriProduk.bahanKemasan && stok <= batasStokMenipis;

  bool get batchHabis => kategori == KategoriProduk.readyJual && stok == 0;

  factory ProdukKombucha.fromJson(Map<String, dynamic> json) {
    return ProdukKombucha(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      kategori: KategoriProduk.dariString(json['kategori']?.toString()),
      hargaModal: int.tryParse(json['hargaModal']?.toString() ?? '0') ?? 0,
      hargaJual: int.tryParse(json['hargaJual']?.toString() ?? '0') ?? 0,
      stok: int.tryParse(json['stok']?.toString() ?? '0') ?? 0,
      terjual: int.tryParse(json['terjual']?.toString() ?? '0') ?? 0,
      batch: json['batch']?.toString() ?? '',
      keterangan: json['keterangan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'kategori': kategori.label,
      'hargaModal': hargaModal,
      'hargaJual': hargaJual,
      'stok': stok,
      'terjual': terjual,
      'batch': batch,
      'keterangan': keterangan,
    };
  }

  ProdukKombucha copyWith({
    String? id,
    String? nama,
    KategoriProduk? kategori,
    int? hargaModal,
    int? hargaJual,
    int? stok,
    int? terjual,
    String? batch,
    String? keterangan,
  }) {
    return ProdukKombucha(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      hargaModal: hargaModal ?? this.hargaModal,
      hargaJual: hargaJual ?? this.hargaJual,
      stok: stok ?? this.stok,
      terjual: terjual ?? this.terjual,
      batch: batch ?? this.batch,
      keterangan: keterangan ?? this.keterangan,
    );
  }
}

class RingkasanKeuangan {
  const RingkasanKeuangan({
    required this.totalModal,
    required this.omzet,
    required this.profitLaku,
    required this.potensiSisa,
  });

  factory RingkasanKeuangan.dari(Iterable<ProdukKombucha> semua) {
    var modal = 0, omzet = 0, profit = 0, sisa = 0;
    for (final p in semua) {
      if (p.kategori != KategoriProduk.readyJual) continue;
      modal += p.modalProduksi;
      omzet += p.omzetLaku;
      profit += p.profitLaku;
      sisa += p.potensiSisa;
    }
    return RingkasanKeuangan(
      totalModal: modal,
      omzet: omzet,
      profitLaku: profit,
      potensiSisa: sisa,
    );
  }

  final int totalModal;
  final int omzet;
  final int profitLaku;
  final int potensiSisa;

  bool get sudahBep => omzet >= totalModal;
}

String kunciProduk(String nama) =>
    nama.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

int? nomorBatch(String batch) {
  final m = RegExp(r'\d+').firstMatch(batch);
  return m == null ? null : int.tryParse(m.group(0)!);
}

String batchBerikutnya(
  List<ProdukKombucha> semua,
  String nama,
  KategoriProduk kategori,
) {
  final kunci = kunciProduk(nama);
  if (kunci.isEmpty || kategori == KategoriProduk.bahanKemasan) return '';
  var tertinggi = 0;
  for (final p in semua) {
    if (p.kategori != kategori || kunciProduk(p.nama) != kunci) continue;
    final n = nomorBatch(p.batch);
    if (n != null && n > tertinggi) tertinggi = n;
  }
  return 'Batch ${tertinggi + 1}';
}

ProdukKombucha? cariBatchLama(List<ProdukKombucha> semua, ProdukKombucha p) {
  if (p.kategori != KategoriProduk.readyJual) return null;
  final nomor = nomorBatch(p.batch);
  if (nomor == null) return null;

  final kunci = kunciProduk(p.nama);
  ProdukKombucha? terlama;
  var nomorTerlama = nomor;
  for (final q in semua) {
    if (q.id == p.id || q.kategori != KategoriProduk.readyJual) continue;
    if (q.stok <= 0 || kunciProduk(q.nama) != kunci) continue;
    final n = nomorBatch(q.batch);
    if (n != null && n < nomorTerlama) {
      terlama = q;
      nomorTerlama = n;
    }
  }
  return terlama;
}

String formatRupiah(int nilai) {
  final digit = nilai.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digit.length; i++) {
    if (i > 0 && (digit.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digit[i]);
  }
  return '${nilai < 0 ? '-' : ''}Rp$buffer';
}

const List<String> _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String formatTanggal(DateTime tanggal) {
  return '${tanggal.day} ${_namaBulan[tanggal.month - 1]} ${tanggal.year}';
}
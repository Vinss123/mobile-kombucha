class ProdukKombucha {
  final String id;
  final String nama;
  final String kategori;
  final String batch;
  final int hargaModal;
  final int hargaJual;
  final int stok;
  final int terjual;
  final String keterangan;

  ProdukKombucha({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.batch,
    required this.hargaModal,
    required this.hargaJual,
    required this.stok,
    required this.terjual,
    required this.keterangan,
  });

  int get profitPerUnit => hargaJual - hargaModal;
  int get totalModalProduksi => hargaModal * (stok + terjual);
  int get omzetLaku => hargaJual * terjual;
  int get profitBersihLaku => (hargaJual - hargaModal) * terjual;
  int get potensiProfitSisa => (hargaJual - hargaModal) * stok;

  int get batchNumber {
    final match = RegExp(r'\d+').firstMatch(batch);
    return match != null ? int.parse(match.group(0)!) : 0;
  }

  factory ProdukKombucha.fromJson(Map<String, dynamic> json) {
    return ProdukKombucha(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? 'Ready Jual',
      batch: json['batch']?.toString() ?? 'Batch 1',
      hargaModal: int.tryParse(json['hargaModal']?.toString() ?? '0') ?? 0,
      hargaJual: int.tryParse(json['hargaJual']?.toString() ?? '0') ?? 0,
      stok: int.tryParse(json['stok']?.toString() ?? '0') ?? 0,
      terjual: int.tryParse(json['terjual']?.toString() ?? '0') ?? 0,
      keterangan: json['keterangan']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'kategori': kategori,
      'batch': batch,
      'hargaModal': hargaModal,
      'hargaJual': hargaJual,
      'stok': stok,
      'terjual': terjual,
      'keterangan': keterangan,
    };
  }

  ProdukKombucha copyWith({
    String? id,
    String? nama,
    String? kategori,
    String? batch,
    int? hargaModal,
    int? hargaJual,
    int? stok,
    int? terjual,
    String? keterangan,
  }) {
    return ProdukKombucha(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      batch: batch ?? this.batch,
      hargaModal: hargaModal ?? this.hargaModal,
      hargaJual: hargaJual ?? this.hargaJual,
      stok: stok ?? this.stok,
      terjual: terjual ?? this.terjual,
      keterangan: keterangan ?? this.keterangan,
    );
  }
}
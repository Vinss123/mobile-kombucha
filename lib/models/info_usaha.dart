// Data halaman Profil: profil usaha, varian rasa, pemasok botol, dan catatan seduhan.
// Semua bisa diedit user dan disimpan lewat `InfoStore` (shared_preferences).

class ProfilUsaha {
  const ProfilUsaha({
    required this.nama,
    required this.tagline,
    required this.tahunMulai,
    required this.batchPerMinggu,
    required this.kapasitasLiter,
    required this.alamat,
    required this.whatsapp,
    required this.instagram,
  });

  final String nama;
  final String tagline;
  final String tahunMulai;
  final String batchPerMinggu;
  final String kapasitasLiter;
  final String alamat;
  final String whatsapp;
  final String instagram;

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'tagline': tagline,
        'tahunMulai': tahunMulai,
        'batchPerMinggu': batchPerMinggu,
        'kapasitasLiter': kapasitasLiter,
        'alamat': alamat,
        'whatsapp': whatsapp,
        'instagram': instagram,
      };

  factory ProfilUsaha.fromJson(Map<String, dynamic> j) => ProfilUsaha(
        nama: j['nama'] as String? ?? '',
        tagline: j['tagline'] as String? ?? '',
        tahunMulai: j['tahunMulai'] as String? ?? '',
        batchPerMinggu: j['batchPerMinggu'] as String? ?? '',
        kapasitasLiter: j['kapasitasLiter'] as String? ?? '',
        alamat: j['alamat'] as String? ?? '',
        whatsapp: j['whatsapp'] as String? ?? '',
        instagram: j['instagram'] as String? ?? '',
      );
}

class Pemasok {
  const Pemasok({
    required this.id,
    required this.nama,
    this.produk = '',
    required this.telepon,
    this.catatan = '',
  });

  final String id;
  final String nama;
  final String produk;
  final String telepon;
  final String catatan;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'produk': produk,
        'telepon': telepon,
        'catatan': catatan,
      };

  factory Pemasok.fromJson(Map<String, dynamic> j) => Pemasok(
        id: j['id'] as String? ?? '',
        nama: j['nama'] as String? ?? '',
        produk: j['produk'] as String? ?? '',
        telepon: j['telepon'] as String? ?? '',
        catatan: j['catatan'] as String? ?? '',
      );
}

class BarisRasio {
  const BarisRasio(this.bahan, this.takaran);

  final String bahan;
  final String takaran;

  List<String> toJson() => [bahan, takaran];

  factory BarisRasio.fromJson(List<dynamic> j) =>
      BarisRasio(j[0] as String, j[1] as String);
}

const List<String> daftarVarianDefault = [
  'Kombucha Original 330ml',
  'Kombucha Lemon Jahe 330ml',
  'Kombucha Jahe Merah 330ml',
  'Kombucha Apel Kayu Manis 330ml',
  'Kombucha Raspberry 330ml',
];

class InfoUsaha {
  const InfoUsaha({
    required this.profil,
    required this.varianRasa,
    required this.pemasok,
    required this.rasioF1,
    required this.rasioF2,
    required this.tips,
  });

  final ProfilUsaha profil;
  final List<String> varianRasa;
  final List<Pemasok> pemasok;
  final List<BarisRasio> rasioF1;
  final List<BarisRasio> rasioF2;
  final String tips;

  InfoUsaha copyWith({
    ProfilUsaha? profil,
    List<String>? varianRasa,
    List<Pemasok>? pemasok,
    List<BarisRasio>? rasioF1,
    List<BarisRasio>? rasioF2,
    String? tips,
  }) {
    return InfoUsaha(
      profil: profil ?? this.profil,
      varianRasa: varianRasa ?? this.varianRasa,
      pemasok: pemasok ?? this.pemasok,
      rasioF1: rasioF1 ?? this.rasioF1,
      rasioF2: rasioF2 ?? this.rasioF2,
      tips: tips ?? this.tips,
    );
  }

  Map<String, dynamic> toJson() => {
        'profil': profil.toJson(),
        'varianRasa': varianRasa,
        'pemasok': pemasok.map((e) => e.toJson()).toList(),
        'rasioF1': rasioF1.map((e) => e.toJson()).toList(),
        'rasioF2': rasioF2.map((e) => e.toJson()).toList(),
        'tips': tips,
      };

  factory InfoUsaha.fromJson(Map<String, dynamic> j) {
    final rawVarian = j['varianRasa'] as List<dynamic>?;
    return InfoUsaha(
      profil: ProfilUsaha.fromJson(j['profil'] as Map<String, dynamic>),
      varianRasa: rawVarian == null
          ? List<String>.from(daftarVarianDefault)
          : rawVarian.map((e) => e.toString()).toList(),
      pemasok: (j['pemasok'] as List<dynamic>)
          .map((e) => Pemasok.fromJson(e as Map<String, dynamic>))
          .toList(),
      rasioF1: (j['rasioF1'] as List<dynamic>)
          .map((e) => BarisRasio.fromJson(e as List<dynamic>))
          .toList(),
      rasioF2: (j['rasioF2'] as List<dynamic>)
          .map((e) => BarisRasio.fromJson(e as List<dynamic>))
          .toList(),
      tips: j['tips'] as String? ?? '',
    );
  }

  factory InfoUsaha.bawaan() => InfoUsaha(
        profil: const ProfilUsaha(
          nama: 'KombuSen',
          tagline: 'Kombucha rumahan, fermentasi alami',
          tahunMulai: '2024',
          batchPerMinggu: '2',
          kapasitasLiter: '20',
          alamat: 'Serang, Banten',
          whatsapp: '0812-0000-1234',
          instagram: 'kombusen.id',
        ),
        varianRasa: List<String>.from(daftarVarianDefault),
        pemasok: const [
          Pemasok(
            id: 'sup1',
            nama: 'CV Kaca Nusantara',
            produk: 'Botol kaca amber 330 ml, flip-top',
            telepon: '0812-3456-7801',
            catatan: 'Minimal order 100 pcs, kirim 2 hari',
          ),
          Pemasok(
            id: 'sup2',
            nama: 'Toko Botol Jaya',
            produk: 'Botol amber 250 ml dan tutup crown cap',
            telepon: '0857-1234-5602',
            catatan: 'Stok ready, bisa ambil di toko',
          ),
        ],
        rasioF1: const [
          BarisRasio('Air matang atau filter', '1 liter'),
          BarisRasio('Teh hitam atau hijau', '5-8 gram'),
          BarisRasio('Gula pasir', '70-100 gram'),
          BarisRasio('Starter kombucha matang', '100-200 ml'),
          BarisRasio('SCOBY', '1 lembar sehat'),
          BarisRasio('Suhu dan lama', '24-28 °C, 7-10 hari'),
          BarisRasio('pH akhir', '2,5-3,5'),
        ],
        rasioF2: const [
          BarisRasio('Buah, jus, atau rempah', '5-10% dari volume'),
          BarisRasio('Ruang kosong botol', '2-3 cm dari leher'),
          BarisRasio('Lama di suhu ruang', '2-4 hari'),
          BarisRasio('Setelah itu', 'Simpan di kulkas'),
        ],
        tips:
            'Tulis tanggal mulai F1 dan F2 di kolom keterangan agar estimasi panen akurat. '
            'Buka tutup botol F2 pelan-pelan untuk melepas tekanan gas. '
            'Angka di atas hanya acuan awal, sesuaikan dengan selera dan suhu ruangan.',
      );
}
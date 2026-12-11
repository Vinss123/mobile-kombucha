import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/info_usaha.dart';
import '../services/info_store.dart';
import '../theme/app_theme.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  InfoUsaha? _info;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final info = await InfoStore.muat();
    if (!mounted) return;
    setState(() => _info = info);
  }

  Future<void> _perbarui(InfoUsaha baru, String pesan) async {
    setState(() => _info = baru);
    await InfoStore.simpan(baru);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<_HasilForm?> _bukaSheet({
    required String judul,
    required List<Object> isi,
    bool bisaHapus = false,
  }) {
    return showModalBottomSheet<_HasilForm>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (_) => _SheetForm(judul: judul, isi: isi, bisaHapus: bisaHapus),
    );
  }

  // ---------------------------------------------------------------- editor

  Future<void> _editProfil() async {
    final p = _info!.profil;
    final hasil = await _bukaSheet(
      judul: 'Edit profil usaha',
      isi: [
        [_Kolom('nama', 'Nama usaha', p.nama, wajib: true)],
        [_Kolom('tagline', 'Tagline', p.tagline)],
        [
          _Kolom('tahun', 'Sejak (tahun)', p.tahunMulai, angka: true),
          _Kolom('batch', 'Batch/minggu', p.batchPerMinggu, angka: true),
          _Kolom('kapasitas', 'Kapasitas (L)', p.kapasitasLiter, angka: true),
        ],
        [_Kolom('alamat', 'Alamat', p.alamat)],
        [_Kolom('wa', 'WhatsApp', p.whatsapp, telepon: true)],
        [_Kolom('ig', 'Instagram', p.instagram)],
      ],
    );
    if (hasil == null) return;
    final data = hasil.nilai;
    await _perbarui(
      _info!.copyWith(
        profil: ProfilUsaha(
          nama: data['nama']!,
          tagline: data['tagline']!,
          tahunMulai: data['tahun']!,
          batchPerMinggu: data['batch']!,
          kapasitasLiter: data['kapasitas']!,
          alamat: data['alamat']!,
          whatsapp: data['wa']!,
          instagram: data['ig']!,
        ),
      ),
      'Profil tersimpan',
    );
  }

  Future<void> _tambahVarian() async {
    final hasil = await _bukaSheet(
      judul: 'Tambah varian rasa',
      isi: [
        [
          _Kolom(
            'varian',
            'Nama varian kombucha',
            '',
            wajib: true,
            hint: 'mis. Kombucha Mangga Mint 330ml',
          ),
        ],
      ],
    );
    if (hasil == null) return;
    final namaBaru = hasil.nilai['varian']!;
    final info = _info!;
    if (info.varianRasa.any((v) => v.toLowerCase() == namaBaru.toLowerCase())) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Varian rasa sudah ada')));
      return;
    }
    await _perbarui(
      info.copyWith(varianRasa: [...info.varianRasa, namaBaru]),
      'Varian rasa ditambahkan',
    );
  }

  Future<void> _hapusVarian(String nama) async {
    final info = _info!;
    if (info.varianRasa.length <= 1) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Minimal harus ada 1 varian rasa')),
        );
      return;
    }
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus varian?'),
        content: Text('"$nama" akan dihapus dari daftar pilihan rasa.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    await _perbarui(
      info.copyWith(
        varianRasa: info.varianRasa.where((v) => v != nama).toList(),
      ),
      'Varian rasa dihapus',
    );
  }

  Future<void> _editPemasok([Pemasok? lama]) async {
    final hasil = await _bukaSheet(
      judul: lama == null ? 'Tambah pemasok' : 'Edit pemasok',
      bisaHapus: lama != null,
      isi: [
        [_Kolom('nama', 'Nama pemasok', lama?.nama ?? '', wajib: true)],
        [_Kolom('produk', 'Produk yang dijual', lama?.produk ?? '')],
        [
          _Kolom(
            'telepon',
            'Nomor telepon',
            lama?.telepon ?? '',
            wajib: true,
            telepon: true,
          ),
        ],
        [
          _Kolom(
            'catatan',
            'Catatan',
            lama?.catatan ?? '',
            hint: 'mis. minimal order, lama kirim',
          ),
        ],
      ],
    );
    if (hasil == null) return;

    final info = _info!;
    if (hasil.hapus) {
      await _perbarui(
        info.copyWith(
          pemasok: info.pemasok.where((p) => p.id != lama!.id).toList(),
        ),
        'Pemasok dihapus',
      );
      return;
    }

    final data = hasil.nilai;
    final baru = Pemasok(
      id: lama?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      nama: data['nama']!,
      produk: data['produk']!,
      telepon: data['telepon']!,
      catatan: data['catatan']!,
    );
    final daftar = lama == null
        ? [...info.pemasok, baru]
        : [for (final p in info.pemasok) p.id == lama.id ? baru : p];
    await _perbarui(
      info.copyWith(pemasok: daftar),
      lama == null ? 'Pemasok ditambahkan' : 'Pemasok diperbarui',
    );
  }

  Future<void> _editRasio() async {
    final info = _info!;
    final hasil = await _bukaSheet(
      judul: 'Edit catatan seduhan',
      isi: [
        'Fermentasi pertama (F1), per 1 liter',
        for (var i = 0; i < info.rasioF1.length; i++)
          [
            _Kolom('a$i', 'Bahan', info.rasioF1[i].bahan, wajib: true),
            _Kolom('b$i', 'Takaran', info.rasioF1[i].takaran, wajib: true),
          ],
        'Fermentasi kedua (F2), rasa dan soda',
        for (var i = 0; i < info.rasioF2.length; i++)
          [
            _Kolom('c$i', 'Bahan', info.rasioF2[i].bahan, wajib: true),
            _Kolom('d$i', 'Takaran', info.rasioF2[i].takaran, wajib: true),
          ],
        'Catatan tambahan',
        [_Kolom('tips', 'Tips seduh', info.tips, baris: 4)],
      ],
    );
    if (hasil == null) return;
    final data = hasil.nilai;
    await _perbarui(
      info.copyWith(
        rasioF1: [
          for (var i = 0; i < info.rasioF1.length; i++)
            BarisRasio(data['a$i']!, data['b$i']!),
        ],
        rasioF2: [
          for (var i = 0; i < info.rasioF2.length; i++)
            BarisRasio(data['c$i']!, data['d$i']!),
        ],
        tips: data['tips']!,
      ),
      'Catatan seduhan tersimpan',
    );
  }

  Future<void> _salinNomor(Pemasok p) async {
    await Clipboard.setData(ClipboardData(text: p.telepon));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Nomor ${p.telepon} disalin')));
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil UMKM')),
      body: info == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.sageDark),
            )
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProfilUsahaCard(profil: info.profil, onEdit: _editProfil),
                      _JudulSeksi(
                        judul: 'Varian rasa kombucha',
                        aksi: 'Tambah',
                        ikon: Icons.add,
                        onAksi: _tambahVarian,
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final v in info.varianRasa)
                            InputChip(
                              label: Text(
                                v,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.sageDark,
                                ),
                              ),
                              backgroundColor: AppColors.sageSoft,
                              deleteIconColor: AppColors.sageDark,
                              side: BorderSide.none,
                              onDeleted: () => _hapusVarian(v),
                            ),
                        ],
                      ),
                      _JudulSeksi(
                        judul: 'Kontak pemasok botol',
                        aksi: 'Tambah',
                        ikon: Icons.add,
                        onAksi: () => _editPemasok(),
                      ),
                      if (info.pemasok.isEmpty)
                        const _InfoKosong(
                          'Belum ada pemasok. Tambahkan kontak pertama Anda.',
                        )
                      else
                        for (final p in info.pemasok)
                          _PemasokTile(
                            pemasok: p,
                            onSalin: () => _salinNomor(p),
                            onEdit: () => _editPemasok(p),
                          ),
                      _JudulSeksi(
                        judul: 'Catatan rasio seduhan dasar',
                        aksi: 'Edit',
                        ikon: Icons.edit_outlined,
                        onAksi: _editRasio,
                      ),
                      _KartuRasio(
                        judul: 'Fermentasi pertama (F1), per 1 liter',
                        icon: Icons.science_outlined,
                        baris: info.rasioF1,
                      ),
                      const SizedBox(height: 12),
                      _KartuRasio(
                        judul: 'Fermentasi kedua (F2), rasa dan soda',
                        icon: Icons.bubble_chart_outlined,
                        baris: info.rasioF2,
                      ),
                      if (info.tips.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _CatatanTips(teks: info.tips),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

// ================================================================ bottom sheet

class _HasilForm {
  const _HasilForm({this.nilai = const {}, this.hapus = false});

  final Map<String, String> nilai;
  final bool hapus;
}

class _Kolom {
  const _Kolom(
    this.kunci,
    this.label,
    this.awal, {
    this.wajib = false,
    this.angka = false,
    this.telepon = false,
    this.baris = 1,
    this.hint,
  });

  final String kunci;
  final String label;
  final String awal;
  final bool wajib;
  final bool angka;
  final bool telepon;
  final int baris;
  final String? hint;
}

class _SheetForm extends StatefulWidget {
  const _SheetForm({
    required this.judul,
    required this.isi,
    required this.bisaHapus,
  });

  final String judul;
  final List<Object> isi;
  final bool bisaHapus;

  @override
  State<_SheetForm> createState() => _SheetFormState();
}

class _SheetFormState extends State<_SheetForm> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _ctrl = {};

  @override
  void initState() {
    super.initState();
    for (final item in widget.isi) {
      if (item is List) {
        for (final k in item.cast<_Kolom>()) {
          _ctrl[k.kunci] = TextEditingController(text: k.awal);
        }
      }
    }
  }

  @override
  void dispose() {
    for (final c in _ctrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _simpan() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final data = <String, String>{
      for (final e in _ctrl.entries) e.key: e.value.text.trim(),
    };
    Navigator.of(context).pop(_HasilForm(nilai: data));
  }

  Future<void> _hapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus pemasok?'),
        content: const Text('Kontak ini akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin == true && mounted) {
      Navigator.of(context).pop(const _HasilForm(hapus: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Text(
              widget.judul,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final item in widget.isi) _bangunBaris(item)],
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 20, 12),
            child: Row(
              children: [
                if (widget.bisaHapus)
                  TextButton(
                    onPressed: _hapus,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    child: const Text('Hapus'),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _simpan, child: const Text('Simpan')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bangunBaris(Object item) {
    if (item is String) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Text(
          item,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.sageDark,
          ),
        ),
      );
    }
    final kolom = (item as List).cast<_Kolom>();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < kolom.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: _buatField(kolom[i])),
          ],
        ],
      ),
    );
  }

  Widget _buatField(_Kolom k) {
    return TextFormField(
      controller: _ctrl[k.kunci],
      minLines: k.baris,
      maxLines: k.baris,
      keyboardType: k.angka
          ? TextInputType.number
          : k.telepon
              ? TextInputType.phone
              : (k.baris > 1 ? TextInputType.multiline : TextInputType.text),
      inputFormatters: k.angka
          ? [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ]
          : null,
      decoration: InputDecoration(
        labelText: k.label,
        hintText: k.hint,
        filled: true,
        fillColor: AppColors.surface,
        border: inputBorder(),
        enabledBorder: inputBorder(),
        focusedBorder: inputBorder(color: AppColors.sageDark, width: 2),
        errorBorder: inputBorder(color: AppColors.danger),
        focusedErrorBorder: inputBorder(color: AppColors.danger, width: 2),
      ),
      validator: k.wajib
          ? (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null
          : null,
    );
  }
}

// ============================================================ komponen kecil

class _JudulSeksi extends StatelessWidget {
  const _JudulSeksi({
    required this.judul,
    required this.aksi,
    required this.ikon,
    required this.onAksi,
  });

  final String judul;
  final String aksi;
  final IconData ikon;
  final VoidCallback onAksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              judul,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: onAksi,
            icon: Icon(ikon, size: 18),
            label: Text(aksi),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: AppColors.sageDark,
              side: const BorderSide(color: AppColors.outlineStrong),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoKosong extends StatelessWidget {
  const _InfoKosong(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        teks,
        style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
      ),
    );
  }
}

class _ProfilUsahaCard extends StatelessWidget {
  const _ProfilUsahaCard({required this.profil, required this.onEdit});

  final ProfilUsaha profil;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final chips = <String>[
      if (profil.tahunMulai.isNotEmpty) 'Sejak ${profil.tahunMulai}',
      if (profil.batchPerMinggu.isNotEmpty)
        '${profil.batchPerMinggu} batch per minggu',
      if (profil.kapasitasLiter.isNotEmpty)
        'Kapasitas ${profil.kapasitasLiter} liter',
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.sageDark, AppColors.sageMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Icon(Icons.eco_rounded, size: 32, color: AppColors.sageDark),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profil.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 21,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      if (profil.tagline.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          profil.tagline,
                          style: const TextStyle(fontSize: 14, color: Colors.white),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Edit profil usaha',
                color: Colors.white,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final c in chips) _ChipProfil(c)],
            ),
          ],
          const SizedBox(height: 16),
          if (profil.alamat.isNotEmpty)
            _BarisKontak(Icons.location_on_outlined, profil.alamat),
          if (profil.whatsapp.isNotEmpty) ...[
            const SizedBox(height: 8),
            _BarisKontak(Icons.phone_outlined, '${profil.whatsapp} (WhatsApp)'),
          ],
          if (profil.instagram.isNotEmpty) ...[
            const SizedBox(height: 8),
            _BarisKontak(Icons.alternate_email, profil.instagram),
          ],
        ],
      ),
    );
  }
}

class _ChipProfil extends StatelessWidget {
  const _ChipProfil(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(36),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withAlpha(90)),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _BarisKontak extends StatelessWidget {
  const _BarisKontak(this.icon, this.teks);

  final IconData icon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(fontSize: 14, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _PemasokTile extends StatelessWidget {
  const _PemasokTile({
    required this.pemasok,
    required this.onSalin,
    required this.onEdit,
  });

  final Pemasok pemasok;
  final VoidCallback onSalin;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.sand,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_shipping_outlined, color: AppColors.teaDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pemasok.nama,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                if (pemasok.produk.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    pemasok.produk,
                    style: const TextStyle(fontSize: 13, height: 1.3, color: AppColors.inkSoft),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  pemasok.telepon,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.sageDark,
                  ),
                ),
                if (pemasok.catatan.isNotEmpty)
                  Text(
                    pemasok.catatan,
                    style: const TextStyle(fontSize: 12.5, height: 1.3, color: AppColors.inkSoft),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Salin nomor',
            color: AppColors.sageDark,
            onPressed: onSalin,
            icon: const Icon(Icons.content_copy_outlined),
          ),
          IconButton(
            tooltip: 'Edit pemasok',
            color: AppColors.sageDark,
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}

class _KartuRasio extends StatelessWidget {
  const _KartuRasio({
    required this.judul,
    required this.icon,
    required this.baris,
  });

  final String judul;
  final IconData icon;
  final List<BarisRasio> baris;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.sageDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: AppColors.sageDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < baris.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      baris[i].bahan,
                      style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      baris[i].takaran,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CatatanTips extends StatelessWidget {
  const _CatatanTips({required this.teks});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.amberDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppColors.amberDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
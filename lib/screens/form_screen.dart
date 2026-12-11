import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/info_usaha.dart';
import '../models/produk_kombucha.dart';
import '../services/info_store.dart';
import '../theme/app_theme.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.produk, required this.daftarItem});

  final ProdukKombucha? produk;
  final List<ProdukKombucha> daftarItem;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaCtrl;
  late final TextEditingController _modalCtrl;
  late final TextEditingController _jualCtrl;
  late final TextEditingController _stokCtrl;
  late final TextEditingController _terjualCtrl;
  late final TextEditingController _ketCtrl;
  late final TextEditingController _batchCtrl;
  late KategoriProduk _kategori;

  InfoUsaha? _infoUsaha;
  List<String> _opsiRasa = List<String>.from(daftarVarianDefault);
  String? _rasaTerpilih;
  bool _batchManual = false;

  bool get _isEdit => widget.produk != null;
  bool get _pakaiDropdownRasa => _kategori != KategoriProduk.bahanKemasan;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _kategori = p?.kategori ?? KategoriProduk.readyJual;
    _namaCtrl = TextEditingController(text: p?.nama ?? '');
    _modalCtrl = TextEditingController(text: p == null ? '' : '${p.hargaModal}');
    _jualCtrl = TextEditingController(
      text: (p == null || p.hargaJual == 0) ? '' : '${p.hargaJual}',
    );
    _stokCtrl = TextEditingController(text: p == null ? '' : '${p.stok}');
    _terjualCtrl = TextEditingController(text: '${p?.terjual ?? 0}');
    _ketCtrl = TextEditingController(text: p?.keterangan ?? '');
    _batchCtrl = TextEditingController(text: p?.batch ?? '');
    _batchManual = p != null;

    if (_pakaiDropdownRasa) {
      if (p != null && p.nama.isNotEmpty) {
        if (!_opsiRasa.contains(p.nama)) {
          _opsiRasa = [p.nama, ..._opsiRasa];
        }
        _rasaTerpilih = p.nama;
      } else {
        _rasaTerpilih = _opsiRasa.first;
        _namaCtrl.text = _rasaTerpilih!;
      }
    }

    _isiBatchOtomatis();
    _muatDaftarRasa();
  }

  Future<void> _muatDaftarRasa() async {
    final info = await InfoStore.muat();
    if (!mounted) return;
    final daftar = List<String>.from(info.varianRasa);
    if (_rasaTerpilih != null &&
        _rasaTerpilih!.isNotEmpty &&
        !daftar.contains(_rasaTerpilih)) {
      daftar.insert(0, _rasaTerpilih!);
    }
    setState(() {
      _infoUsaha = info;
      _opsiRasa = daftar.isEmpty ? List<String>.from(daftarVarianDefault) : daftar;
      if (_pakaiDropdownRasa &&
          (_rasaTerpilih == null || !_opsiRasa.contains(_rasaTerpilih))) {
        _rasaTerpilih = _opsiRasa.first;
        _namaCtrl.text = _rasaTerpilih!;
        _isiBatchOtomatis();
      }
    });
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _modalCtrl.dispose();
    _jualCtrl.dispose();
    _stokCtrl.dispose();
    _terjualCtrl.dispose();
    _ketCtrl.dispose();
    _batchCtrl.dispose();
    super.dispose();
  }

  Future<void> _tambahRasaBaruDialog() async {
    final ctrl = TextEditingController();
    final hasil = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah varian rasa'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nama varian kombucha',
            hintText: 'mis. Kombucha Mangga Mint 330ml',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final teks = ctrl.text.trim();
              if (teks.isNotEmpty) Navigator.of(ctx).pop(teks);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (hasil == null || !mounted) return;

    final info = _infoUsaha ?? await InfoStore.muat();
    if (!info.varianRasa.contains(hasil)) {
      final baru = info.copyWith(varianRasa: [...info.varianRasa, hasil]);
      await InfoStore.simpan(baru);
      _infoUsaha = baru;
    }

    if (!mounted) return;
    setState(() {
      if (!_opsiRasa.contains(hasil)) {
        _opsiRasa = [..._opsiRasa, hasil];
      }
      _rasaTerpilih = hasil;
      _namaCtrl.text = hasil;
    });
    _isiBatchOtomatis();
  }

  String get _labelKeterangan => switch (_kategori) {
        KategoriProduk.readyJual => 'Catatan produk',
        KategoriProduk.fermentasi => 'Estimasi tanggal panen',
        KategoriProduk.bahanKemasan => 'Catatan kemasan atau pemasok',
      };

  String get _hintKeterangan => switch (_kategori) {
        KategoriProduk.readyJual => 'mis. lama fermentasi, tingkat asam',
        KategoriProduk.fermentasi => 'mis. Estimasi panen: 18 Des 2026',
        KategoriProduk.bahanKemasan => 'mis. Pemasok: CV Kaca Nusantara',
      };

  InputDecoration _dekorasi({
    required String label,
    String? hint,
    IconData? icon,
    String? prefixText,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      prefixText: prefixText,
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.surface,
      border: inputBorder(),
      enabledBorder: inputBorder(),
      focusedBorder: inputBorder(color: AppColors.sageDark, width: 2),
      errorBorder: inputBorder(color: AppColors.danger),
      focusedErrorBorder: inputBorder(color: AppColors.danger, width: 2),
    );
  }

  bool get _batchOtomatis =>
      !_isEdit && !_batchManual && _batchCtrl.text.isNotEmpty;

  String get _labelBatch {
    if (_kategori == KategoriProduk.bahanKemasan) return 'Batch (opsional)';
    return _batchOtomatis ? 'Batch (otomatis)' : 'Batch';
  }

  void _isiBatchOtomatis() {
    if (_isEdit || _batchManual) return;
    final namaAktif = _pakaiDropdownRasa ? (_rasaTerpilih ?? '') : _namaCtrl.text;
    final baru = batchBerikutnya(widget.daftarItem, namaAktif, _kategori);
    if (_batchCtrl.text != baru) setState(() => _batchCtrl.text = baru);
  }

  String? _validasiBatch(String? v) {
    if (_kategori != KategoriProduk.readyJual) return null;
    final teks = (v ?? '').trim();
    if (teks.isEmpty) return 'Batch wajib diisi';
    if (nomorBatch(teks) == null) return 'Sertakan nomor, mis. Batch 2';
    return null;
  }

  Future<void> _pilihTanggalPanen() async {
    final sekarang = DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: sekarang.add(const Duration(days: 7)),
      firstDate: sekarang,
      lastDate: sekarang.add(const Duration(days: 365)),
    );
    if (tanggal != null) {
      _ketCtrl.text = 'Estimasi panen: ${formatTanggal(tanggal)}';
    }
  }

  String? _validasiAngka(
    String? v, {
    required String nama,
    bool wajib = true,
    bool izinNol = false,
  }) {
    final teks = (v ?? '').trim();
    if (teks.isEmpty) return wajib ? '$nama wajib diisi' : null;
    final n = int.tryParse(teks);
    if (n == null) return 'Masukkan angka yang valid';
    if (!izinNol && n <= 0) return '$nama harus lebih dari 0';
    return null;
  }

  void _simpan() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final namaFinal = _pakaiDropdownRasa
        ? (_rasaTerpilih ?? '').trim()
        : _namaCtrl.text.trim();

    final hasil = ProdukKombucha(
      id: widget.produk?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      nama: namaFinal,
      kategori: _kategori,
      hargaModal: int.parse(_modalCtrl.text.trim()),
      hargaJual: int.tryParse(_jualCtrl.text.trim()) ?? 0,
      stok: int.parse(_stokCtrl.text.trim()),
      terjual: int.tryParse(_terjualCtrl.text.trim()) ?? 0,
      batch: _batchCtrl.text.trim(),
      keterangan: _ketCtrl.text.trim(),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
          backgroundColor: AppColors.sageDark,
          content: Text('"${hasil.nama}" tersimpan'),
        ),
      );
    Navigator.of(context).pop(hasil);
  }

  @override
  Widget build(BuildContext context) {
    const jarak = SizedBox(height: 14);
    final isBahan = _kategori == KategoriProduk.bahanKemasan;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit item' : 'Tambah item')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<KategoriProduk>(
                      initialValue: _kategori,
                      isExpanded: true,
                      decoration: _dekorasi(
                        label: 'Kategori',
                        icon: Icons.category_outlined,
                      ),
                      items: [
                        for (final k in KategoriProduk.values)
                          DropdownMenuItem(
                            value: k,
                            child: Text(k.label, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _kategori = v;
                          if (_pakaiDropdownRasa && _rasaTerpilih == null) {
                            _rasaTerpilih = _opsiRasa.first;
                          }
                        });
                        _isiBatchOtomatis();
                      },
                      validator: (v) => v == null ? 'Pilih kategori' : null,
                    ),
                    jarak,
                    if (_pakaiDropdownRasa)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _rasaTerpilih,
                              isExpanded: true,
                              decoration: _dekorasi(
                                label: 'Varian rasa kombucha',
                                icon: Icons.local_drink_outlined,
                              ),
                              items: [
                                for (final r in _opsiRasa)
                                  DropdownMenuItem(
                                    value: r,
                                    child: Text(r, overflow: TextOverflow.ellipsis),
                                  ),
                              ],
                              onChanged: (v) {
                                if (v == null) return;
                                setState(() {
                                  _rasaTerpilih = v;
                                  _namaCtrl.text = v;
                                });
                                _isiBatchOtomatis();
                              },
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Pilih varian rasa' : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 56,
                            child: FilledButton.tonal(
                              onPressed: _tambahRasaBaruDialog,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Icon(Icons.add),
                            ),
                          ),
                        ],
                      )
                    else
                      TextFormField(
                        controller: _namaCtrl,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: _dekorasi(
                          label: 'Nama bahan / kemasan',
                          hint: 'mis. Botol Kaca Amber 330ml',
                          icon: Icons.inventory_2_outlined,
                        ),
                        validator: (v) {
                          final teks = (v ?? '').trim();
                          if (teks.isEmpty) return 'Nama item wajib diisi';
                          if (teks.length < 3) return 'Minimal 3 karakter';
                          return null;
                        },
                      ),
                    jarak,
                    Text(
                      isBahan
                          ? 'Harga beli & jumlah stok'
                          : 'Modal 1 batch & harga jual per botol',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _modalCtrl,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(9),
                            ],
                            decoration: _dekorasi(
                              label: isBahan ? 'Harga beli' : 'Modal 1 batch',
                              prefixText: 'Rp ',
                            ),
                            validator: (v) => _validasiAngka(
                              v,
                              nama: isBahan ? 'Harga beli' : 'Modal batch',
                            ),
                          ),
                        ),
                        if (!isBahan) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _jualCtrl,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(9),
                              ],
                              decoration: _dekorasi(
                                label: 'Harga jual / btl',
                                prefixText: 'Rp ',
                              ),
                              validator: (v) {
                                final wajib =
                                    _kategori == KategoriProduk.readyJual;
                                return _validasiAngka(
                                  v,
                                  nama: 'Harga jual',
                                  wajib: wajib,
                                  izinNol: !wajib,
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                    jarak,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _stokCtrl,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: _dekorasi(
                              label: isBahan
                                  ? 'Sisa stok (pcs)'
                                  : (_isEdit
                                      ? 'Sisa stok (botol)'
                                      : 'Hasil batch (botol)'),
                            ),
                            validator: (v) =>
                                _validasiAngka(v, nama: 'Stok', izinNol: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _batchCtrl,
                            textInputAction: TextInputAction.next,
                            onChanged: (v) => setState(
                              () => _batchManual = v.trim().isNotEmpty,
                            ),
                            decoration: _dekorasi(
                              label: _labelBatch,
                              hint: 'mis. Batch 1',
                            ),
                            validator: _validasiBatch,
                          ),
                        ),
                      ],
                    ),
                    if (_isEdit && _kategori == KategoriProduk.readyJual) ...[
                      jarak,
                      TextFormField(
                        controller: _terjualCtrl,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        decoration: _dekorasi(
                          label: 'Sudah terjual dari batch ini (botol)',
                        ),
                        validator: (v) =>
                            _validasiAngka(v, nama: 'Terjual', izinNol: true),
                      ),
                    ],
                    jarak,
                    TextFormField(
                      controller: _ketCtrl,
                      minLines: 2,
                      maxLines: 3,
                      maxLength: 120,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _dekorasi(
                        label: _labelKeterangan,
                        hint: _hintKeterangan,
                        suffix: _kategori == KategoriProduk.fermentasi
                            ? IconButton(
                                tooltip: 'Pilih tanggal',
                                icon: const Icon(Icons.calendar_month_outlined),
                                onPressed: _pilihTanggalPanen,
                              )
                            : null,
                      ),
                      validator: (v) {
                        final teks = (v ?? '').trim();
                        if (_kategori == KategoriProduk.fermentasi &&
                            teks.isEmpty) {
                          return 'Estimasi tanggal panen wajib diisi';
                        }
                        return null;
                      },
                    ),
                    if (!isBahan) ...[
                      const SizedBox(height: 8),
                      _buildPreviewMargin(),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _simpan,
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(_isEdit ? 'Simpan perubahan' : 'Simpan item'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewMargin() {
    return ListenableBuilder(
      listenable:
          Listenable.merge([_modalCtrl, _jualCtrl, _stokCtrl, _terjualCtrl]),
      builder: (context, _) {
        final modalBatch = int.tryParse(_modalCtrl.text) ?? 0;
        final jual = int.tryParse(_jualCtrl.text) ?? 0;
        final stok = int.tryParse(_stokCtrl.text) ?? 0;
        final terjual = int.tryParse(_terjualCtrl.text) ?? 0;
        final totalBotol = stok + terjual;

        final siap = modalBatch > 0 && jual > 0 && totalBotol > 0;
        final hppPerBotol =
            totalBotol > 0 ? (modalBatch / totalBotol).round() : 0;
        final margin = jual - hppPerBotol;
        final rugi = siap && margin < 0;
        final persen = siap ? (margin / jual) * 100 : 0.0;
        final untungBatch = (jual * totalBotol) - modalBatch;

        final latar = !siap
            ? AppColors.sand
            : (rugi ? AppColors.dangerSoft : AppColors.sageSoft);
        final teks = !siap
            ? AppColors.teaDark
            : (rugi ? AppColors.dangerDark : AppColors.sageDark);

        final tanda = margin >= 0 ? '+' : '';
        final tandaBatch = untungBatch >= 0 ? '+' : '';
        final persenText = '${persen.toStringAsFixed(1).replaceAll('.', ',')}%';

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: latar,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.calculate_outlined, color: teks),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Preview margin & HPP batch',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: teks,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (!siap)
                Text(
                  'Isi modal batch, harga jual, dan jumlah botol untuk menghitung HPP & untung otomatis.',
                  style: TextStyle(fontSize: 14, height: 1.4, color: teks),
                )
              else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _MarginItem(
                        label: rugi ? 'Rugi per botol' : 'Untung per botol',
                        value: '$tanda${formatRupiah(margin)}',
                        teks: teks,
                        besar: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _MarginItem(
                        label: 'Margin',
                        value: persenText,
                        teks: teks,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'HPP ${formatRupiah(hppPerBotol)}/btl (${formatRupiah(modalBatch)} ÷ $totalBotol btl). '
                  'Total untung 1 batch: $tandaBatch${formatRupiah(untungBatch)}',
                  style: TextStyle(fontSize: 13, height: 1.35, color: teks),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MarginItem extends StatelessWidget {
  const _MarginItem({
    required this.label,
    required this.value,
    required this.teks,
    this.besar = false,
  });

  final String label;
  final String value;
  final Color teks;
  final bool besar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: teks),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: besar ? 26 : 20,
              fontWeight: FontWeight.w800,
              color: teks,
            ),
          ),
        ),
      ],
    );
  }
}
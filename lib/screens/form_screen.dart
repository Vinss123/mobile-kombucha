import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/produk_kombucha.dart';
import '../theme/app_theme.dart';

/// Form tambah & edit item.
/// - `produk == null`  -> mode tambah
/// - `produk != null`  -> mode edit (field terisi data lama)
/// Hasil disimpan dikembalikan lewat `Navigator.pop(context, produk)`.
class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.produk, required this.daftarItem});

  final ProdukKombucha? produk;

  /// Seluruh item (termasuk batch habis) untuk menghitung batch berikutnya.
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
  late final TextEditingController _ketCtrl;
  late final TextEditingController _batchCtrl;
  late KategoriProduk _kategori;

  /// true bila user mengetik / mengubah batch sendiri (auto-isi dimatikan).
  bool _batchManual = false;

  bool get _isEdit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    final p = widget.produk;
    _namaCtrl = TextEditingController(text: p?.nama ?? '');
    _modalCtrl = TextEditingController(text: p == null ? '' : '${p.hargaModal}');
    _jualCtrl = TextEditingController(
      text: (p == null || p.hargaJual == 0) ? '' : '${p.hargaJual}',
    );
    _stokCtrl = TextEditingController(text: p == null ? '' : '${p.stok}');
    _ketCtrl = TextEditingController(text: p?.keterangan ?? '');
    _batchCtrl = TextEditingController(text: p?.batch ?? '');
    _batchManual = p != null; // mode edit: jangan timpa batch yang sudah ada
    _kategori = p?.kategori ?? KategoriProduk.readyJual;
    _namaCtrl.addListener(_isiBatchOtomatis);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _modalCtrl.dispose();
    _jualCtrl.dispose();
    _stokCtrl.dispose();
    _ketCtrl.dispose();
    _batchCtrl.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ helper UI

  String get _labelKeterangan => switch (_kategori) {
        KategoriProduk.readyJual => 'Catatan produk',
        KategoriProduk.fermentasi => 'Estimasi tanggal panen',
        KategoriProduk.bahanKemasan => 'Catatan kemasan atau pemasok',
      };

  String get _hintKeterangan => switch (_kategori) {
        KategoriProduk.readyJual => 'mis. rasa, ukuran, lama fermentasi',
        KategoriProduk.fermentasi => 'mis. Estimasi panen: 15 Des 2026',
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

  /// Mode Tambah: batch terisi "Batch N+1" dari nomor tertinggi produk yang
  /// sama. Berhenti otomatis setelah user mengetik batch sendiri.
  void _isiBatchOtomatis() {
    if (_isEdit || _batchManual) return;
    final baru = batchBerikutnya(widget.daftarItem, _namaCtrl.text, _kategori);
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

  // ------------------------------------------------------------ validasi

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

  // -------------------------------------------------------------- simpan

  void _simpan() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final hasil = ProdukKombucha(
      id: widget.produk?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      nama: _namaCtrl.text.trim(),
      kategori: _kategori,
      hargaModal: int.parse(_modalCtrl.text.trim()),
      hargaJual: int.tryParse(_jualCtrl.text.trim()) ?? 0,
      stok: int.parse(_stokCtrl.text.trim()),
      terjual: widget.produk?.terjual ?? 0, // tetap dipertahankan saat edit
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

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    const jarak = SizedBox(height: 14);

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
                    TextFormField(
                      controller: _namaCtrl,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: _dekorasi(
                        label: 'Nama item',
                        hint: 'mis. Kombucha Original 330ml',
                        icon: Icons.local_drink_outlined,
                      ),
                      validator: (v) {
                        final teks = (v ?? '').trim();
                        if (teks.isEmpty) return 'Nama item wajib diisi';
                        if (teks.length < 3) return 'Minimal 3 karakter';
                        return null;
                      },
                    ),
                    jarak,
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
                        setState(() => _kategori = v);
                        _isiBatchOtomatis();
                      },
                      validator: (v) => v == null ? 'Pilih kategori' : null,
                    ),
                    jarak,
                    Text(
                      'Harga per ${_kategori.satuan}',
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
                              label: 'Harga modal',
                              prefixText: 'Rp ',
                            ),
                            validator: (v) =>
                                _validasiAngka(v, nama: 'Harga modal'),
                          ),
                        ),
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
                              label: 'Harga jual',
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
                              label: 'Stok (${_kategori.satuan})',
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
                    const SizedBox(height: 8),
                    _buildPreviewMargin(),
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

  /// Kotak "Preview Margin": ikut berubah setiap angka diketik.
  Widget _buildPreviewMargin() {
    return ListenableBuilder(
      listenable: Listenable.merge([_modalCtrl, _jualCtrl, _stokCtrl]),
      builder: (context, _) {
        final modal = int.tryParse(_modalCtrl.text) ?? 0;
        final jual = int.tryParse(_jualCtrl.text) ?? 0;
        final stok = int.tryParse(_stokCtrl.text) ?? 0;
        final satuan = _kategori.satuan;

        final siap = modal > 0 && jual > 0;
        final margin = jual - modal; // hargaJual - hargaModal
        final rugi = siap && margin < 0;
        final persen = siap ? margin / jual * 100 : 0.0;

        final latar = !siap
            ? AppColors.sand
            : (rugi ? AppColors.dangerSoft : AppColors.sageSoft);
        final teks = !siap
            ? AppColors.teaDark
            : (rugi ? AppColors.dangerDark : AppColors.sageDark);

        final tanda = margin >= 0 ? '+' : '';
        final persenText = '${persen.toStringAsFixed(1).replaceAll('.', ',')}%';
        final rincian = stok > 0
            ? '${formatRupiah(jual)} - ${formatRupiah(modal)} per $satuan. '
                'Untuk $stok $satuan: ${formatRupiah(margin * stok)}'
            : '${formatRupiah(jual)} - ${formatRupiah(modal)} per $satuan';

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
                      'Preview margin',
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
                  'Isi harga modal dan harga jual, selisihnya langsung muncul di sini.',
                  style: TextStyle(fontSize: 14, height: 1.4, color: teks),
                )
              else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _MarginItem(
                        label: rugi ? 'Rugi per $satuan' : 'Untung per $satuan',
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
                  rincian,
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

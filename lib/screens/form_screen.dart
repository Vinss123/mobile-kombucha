import 'package:flutter/material.dart';
import '../models/produk_kombucha.dart';
import '../theme/app_theme.dart';

class FormScreen extends StatefulWidget {
  final ProdukKombucha? itemEdit;
  final List<ProdukKombucha> existingItems;

  const FormScreen({
    super.key,
    this.itemEdit,
    required this.existingItems,
  });

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _kategoriOptions = ['Ready Jual', 'Fermentasi', 'Bahan & Kemasan'];

  late String _kategori;
  late TextEditingController _namaController;
  late TextEditingController _batchController;
  late TextEditingController _modalController;
  late TextEditingController _jualController;
  late TextEditingController _stokController;
  late TextEditingController _terjualController;
  late TextEditingController _keteranganController;

  @override
  void initState() {
    super.initState();
    final edit = widget.itemEdit;
    _kategori = edit?.kategori ?? 'Ready Jual';
    _namaController = TextEditingController(text: edit?.nama ?? '');
    _batchController = TextEditingController(text: edit?.batch ?? 'Batch 1');
    _modalController = TextEditingController(text: edit?.hargaModal.toString() ?? '');
    _jualController = TextEditingController(text: edit?.hargaJual.toString() ?? '0');
    _stokController = TextEditingController(text: edit?.stok.toString() ?? '');
    _terjualController = TextEditingController(text: edit?.terjual.toString() ?? '0');
    _keteranganController = TextEditingController(text: edit?.keterangan ?? '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _batchController.dispose();
    _modalController.dispose();
    _jualController.dispose();
    _stokController.dispose();
    _terjualController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  void _autoHitungBatch(String namaInput) {
    if (widget.itemEdit != null) return;
    if (_kategori == 'Bahan & Kemasan') {
      _batchController.text = '-';
      return;
    }
    final cleanName = namaInput.trim().toLowerCase();
    if (cleanName.isEmpty) {
      _batchController.text = 'Batch 1';
      return;
    }
    final sama = widget.existingItems.where(
      (e) => e.nama.trim().toLowerCase() == cleanName && e.kategori != 'Bahan & Kemasan',
    );
    if (sama.isEmpty) {
      _batchController.text = 'Batch 1';
    } else {
      final maxBatch = sama.map((e) => e.batchNumber).reduce((a, b) => a > b ? a : b);
      _batchController.text = 'Batch ${maxBatch + 1}';
    }
  }

  void _simpan() {
    if (_formKey.currentState!.validate()) {
      final hasil = ProdukKombucha(
        id: widget.itemEdit?.id ?? '',
        nama: _namaController.text.trim(),
        kategori: _kategori,
        batch: _kategori == 'Bahan & Kemasan' ? '-' : _batchController.text.trim(),
        hargaModal: int.tryParse(_modalController.text.trim()) ?? 0,
        hargaJual: _kategori == 'Ready Jual'
            ? (int.tryParse(_jualController.text.trim()) ?? 0)
            : 0,
        stok: int.tryParse(_stokController.text.trim()) ?? 0,
        terjual: _kategori == 'Ready Jual'
            ? (int.tryParse(_terjualController.text.trim()) ?? 0)
            : 0,
        keterangan: _keteranganController.text.trim(),
      );
      Navigator.pop(context, hasil);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.itemEdit != null;
    final modal = int.tryParse(_modalController.text) ?? 0;
    final jual = int.tryParse(_jualController.text) ?? 0;
    final stok = int.tryParse(_stokController.text) ?? 0;
    final untungPerBotol = jual - modal;
    final marginPersen = jual > 0 ? ((untungPerBotol / jual) * 100).toStringAsFixed(1) : '0.0';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          isEdit ? 'Edit Item' : 'Tambah Item Baru',
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                value: _kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(),
                ),
                items: _kategoriOptions
                    .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _kategori = val;
                      _autoHitungBatch(_namaController.text);
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaController,
                onChanged: (val) => setState(() => _autoHitungBatch(val)),
                decoration: const InputDecoration(
                  labelText: 'Nama Produk / Bahan',
                  hintText: 'Contoh: Kombucha Original 330ml',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              if (_kategori != 'Bahan & Kemasan') ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _batchController,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Batch (Otomatis / Bisa Edit)',
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Batch wajib diisi' : null,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _modalController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Harga Modal (Rp)',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || int.tryParse(val) == null
                          ? 'Angka tidak valid'
                          : null,
                    ),
                  ),
                  if (_kategori == 'Ready Jual') ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _jualController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Harga Jual (Rp)',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val == null || int.tryParse(val) == null
                            ? 'Angka tidak valid'
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stokController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: _kategori == 'Bahan & Kemasan'
                            ? 'Sisa Stok (pcs)'
                            : 'Jumlah Stok (botol)',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || int.tryParse(val) == null
                          ? 'Angka tidak valid'
                          : null,
                    ),
                  ),
                  if (_kategori == 'Ready Jual') ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _terjualController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Sudah Terjual (botol)',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val == null || int.tryParse(val) == null
                            ? 'Angka tidak valid'
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _keteranganController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan / Estimasi Tanggal Panen',
                  hintText: 'Contoh: Panen 15 Des 2026 / Rasa apel segar',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(),
                ),
              ),
              if (_kategori == 'Ready Jual') ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.sageSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Preview Margin',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.sage,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Untung per botol', style: TextStyle(fontSize: 12)),
                                Text(
                                  '+${formatRupiah(untungPerBotol)}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.sage,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Margin', style: TextStyle(fontSize: 12)),
                              Text(
                                '$marginPersen%',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.sage,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Untuk $stok botol sisa: ${formatRupiah(untungPerBotol * stok)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _simpan,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    isEdit ? 'Simpan Perubahan' : 'Simpan Data',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sage,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
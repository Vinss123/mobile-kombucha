import 'package:flutter/material.dart';

import '../models/produk_kombucha.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/produk_card.dart';
import 'form_screen.dart';

enum _FilterProduk {
  semua('Semua'),
  readyJual('Ready Jual'),
  fermentasi('Fermentasi'),
  bahanMenipis('Bahan Menipis'),
  riwayatHabis('Riwayat Habis');

  const _FilterProduk(this.label);

  final String label;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _cariCtrl = TextEditingController();

  List<ProdukKombucha> _items = [];
  bool _isLoading = true;
  String? _errorPesan;
  String _query = '';
  _FilterProduk _filter = _FilterProduk.semua;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  @override
  void dispose() {
    _cariCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _isLoading = true;
      _errorPesan = null;
    });
    try {
      final data = await _apiService.fetchProduk();
      if (!mounted) return;
      setState(() {
        _items = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorPesan =
            'Gagal terhubung ke server.\nPastikan koneksi internet aktif.';
        _isLoading = false;
      });
    }
  }

  // ------------------------------------------------------- data turunan

  RingkasanKeuangan get _ringkasan => RingkasanKeuangan.dari(_items);

  List<ProdukKombucha> get _terfilter {
    final q = _query.trim().toLowerCase();
    return _items.where((p) {
      if (q.isNotEmpty && !p.nama.toLowerCase().contains(q)) return false;
      return switch (_filter) {
        _FilterProduk.semua => !p.batchHabis,
        _FilterProduk.readyJual =>
          p.kategori == KategoriProduk.readyJual && p.stok > 0,
        _FilterProduk.fermentasi => p.kategori == KategoriProduk.fermentasi,
        _FilterProduk.bahanMenipis => p.stokMenipis,
        _FilterProduk.riwayatHabis => p.batchHabis,
      };
    }).toList();
  }

  // ------------------------------------------------------------- aksi

  Future<void> _bukaForm({ProdukKombucha? produk}) async {
    final hasil = await Navigator.of(context).push<ProdukKombucha>(
      MaterialPageRoute(
        builder: (_) => FormScreen(produk: produk, daftarItem: _items),
      ),
    );
    if (hasil == null || !mounted) return;

    setState(() => _isLoading = true);
    try {
      if (produk == null) {
        final tersimpan = await _apiService.createProduk(hasil);
        if (!mounted) return;
        setState(() {
          _items.insert(0, tersimpan);
          _isLoading = false;
        });
      } else {
        final diperbarui = await _apiService.updateProduk(hasil);
        if (!mounted) return;
        setState(() {
          final i = _items.indexWhere((p) => p.id == diperbarui.id);
          if (i >= 0) _items[i] = diperbarui;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal menyimpan ke server: $e')),
        );
    }
  }

  Future<void> _catatLaku(ProdukKombucha produk) async {
    if (produk.stok <= 0) return;
    final baru = produk.copyWith(
      stok: produk.stok - 1,
      terjual: produk.terjual + 1,
    );
    setState(() => _isLoading = true);
    try {
      final diperbarui = await _apiService.updateProduk(baru);
      if (!mounted) return;
      setState(() {
        final i = _items.indexWhere((p) => p.id == diperbarui.id);
        if (i >= 0) _items[i] = diperbarui;
        _isLoading = false;
      });
      final pesan = diperbarui.stok == 0
          ? 'Batch habis: "${produk.nama}" (${produk.batch}) pindah ke Riwayat Habis'
          : '+1 laku: "${produk.nama}", sisa ${diperbarui.stok} btl';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
            content: Text(pesan),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal memperbarui stok: $e')),
        );
    }
  }

  Future<void> _hapus(ProdukKombucha produk) async {
    setState(() => _isLoading = true);
    try {
      await _apiService.deleteProduk(produk.id);
      if (!mounted) return;
      setState(() {
        _items.removeWhere((p) => p.id == produk.id);
        _isLoading = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
            content: Text('"${produk.nama}" dihapus'),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal menghapus data: $e')),
        );
    }
  }

  void _resetFilter() {
    _cariCtrl.clear();
    setState(() {
      _query = '';
      _filter = _FilterProduk.semua;
    });
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final daftar = _terfilter;
    final tampilStatus = _isLoading || _errorPesan != null || daftar.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok & Profit'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            onPressed: _muatData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: 1 + (tampilStatus ? 1 : daftar.length),
            itemBuilder: (context, index) {
              if (index == 0) return _buildHeader(daftar.length);
              if (_isLoading) return const _LoadingView();
              if (_errorPesan != null) {
                return _ErrorView(pesan: _errorPesan!, onUlang: _muatData);
              }
              if (daftar.isEmpty) {
                return _EmptyView(
                  adaFilter: _items.isNotEmpty,
                  onAksi: _items.isEmpty ? () => _bukaForm() : _resetFilter,
                );
              }
              final produk = daftar[index - 1];
              return ProdukCard(
                key: ValueKey(produk.id),
                produk: produk,
                onEdit: () => _bukaForm(produk: produk),
                onDelete: () => _hapus(produk),
                onLaku: () => _catatLaku(produk),
                batchLama: cariBatchLama(_items, produk),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(int jumlahTampil) {
    final muat = _isLoading;
    final r = _ringkasan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ringkasan keuangan Ready Jual',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSoft,
          ),
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _KpiCard(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Total Modal Produksi',
                  value: muat ? '-' : formatRupiah(r.totalModal),
                  latar: AppColors.amberSoft,
                  teks: AppColors.amberDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiCard(
                  icon: Icons.payments_outlined,
                  label: 'Omzet Masuk (Laku)',
                  value: muat ? '-' : formatRupiah(r.omzet),
                  latar: AppColors.sageSoft,
                  teks: AppColors.sageDark,
                  extra: (muat || r.totalModal <= 0)
                      ? null
                      : _BepBadge(sudah: r.sudahBep),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiCard(
                  icon: Icons.trending_up_rounded,
                  label: 'Profit Bersih Laku',
                  value: muat ? '-' : formatRupiah(r.profitLaku),
                  latar: AppColors.sageDark,
                  teks: Colors.white,
                  extra: muat
                      ? null
                      : _SubTeks(
                          label: 'Potensi sisa:',
                          nilai: formatRupiah(r.potensiSisa),
                          warna: Colors.white,
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _cariCtrl,
          onChanged: (v) => setState(() => _query = v),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari nama item',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Bersihkan',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _cariCtrl.clear();
                      setState(() => _query = '');
                    },
                  ),
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: inputBorder(),
            enabledBorder: inputBorder(),
            focusedBorder: inputBorder(color: AppColors.sageDark, width: 2),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in _FilterProduk.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(f.label),
                    selected: _filter == f,
                    checkmarkColor: Colors.white,
                    backgroundColor: AppColors.surface,
                    selectedColor: AppColors.sageDark,
                    side: BorderSide(
                      color: _filter == f
                          ? AppColors.sageDark
                          : AppColors.outlineStrong,
                    ),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _filter == f ? Colors.white : AppColors.ink,
                    ),
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!_isLoading)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Daftar item ($jumlahTampil)',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
      ],
    );
  }
}

// ============================================================ komponen kecil

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.latar,
    required this.teks,
    this.extra,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color latar;
  final Color teks;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: teks),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: teks,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: teks,
            ),
          ),
          if (extra != null) ...[
            const SizedBox(height: 6),
            extra!,
          ],
        ],
      ),
    );
  }
}

class _BepBadge extends StatelessWidget {
  const _BepBadge({required this.sudah});

  final bool sudah;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: sudah ? AppColors.sageDark : AppColors.amberSoft,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          sudah ? 'Sudah BEP' : 'Belum BEP',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: sudah ? Colors.white : AppColors.amberDark,
          ),
        ),
      ),
    );
  }
}

class _SubTeks extends StatelessWidget {
  const _SubTeks({
    required this.label,
    required this.nilai,
    required this.warna,
  });

  final String label;
  final String nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: warna),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            nilai,
            maxLines: 1,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: warna),
          ),
        ),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          CircularProgressIndicator(color: AppColors.sageDark),
          SizedBox(height: 16),
          Text(
            'Memuat data stok...',
            style: TextStyle(color: AppColors.inkSoft, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.pesan, required this.onUlang});

  final String pesan;
  final VoidCallback onUlang;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.danger),
          const SizedBox(height: 12),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onUlang,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.adaFilter, required this.onAksi});

  final bool adaFilter;
  final VoidCallback onAksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: AppColors.sageSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              adaFilter ? Icons.search_off_rounded : Icons.inventory_2_outlined,
              size: 40,
              color: AppColors.sageDark,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            adaFilter ? 'Item tidak ditemukan' : 'Belum ada item',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            adaFilter
                ? 'Ubah kata kunci atau pilih filter lain.'
                : 'Catat stok siap jual, batch fermentasi, atau bahan kemasan pertama Anda.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 20),
          if (adaFilter)
            OutlinedButton.icon(
              onPressed: onAksi,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Reset filter'),
            )
          else
            FilledButton.icon(
              onPressed: onAksi,
              icon: const Icon(Icons.add),
              label: const Text('Tambah item'),
            ),
        ],
      ),
    );
  }
}
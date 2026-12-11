import 'package:flutter/material.dart';
import '../models/produk_kombucha.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/produk_card.dart';
import 'form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final List<String> _filters = [
    'Semua',
    'Ready Jual',
    'Fermentasi',
    'Bahan Menipis',
    'Riwayat Habis',
  ];

  List<ProdukKombucha> _allItems = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _apiService.fetchProduk();
      setState(() {
        _allItems = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  ProdukKombucha? _cariBatchLebihLama(ProdukKombucha current) {
    if (current.kategori != 'Ready Jual' || current.stok <= 0) return null;
    final older = _allItems.where((e) {
      return e.kategori == 'Ready Jual' &&
          e.stok > 0 &&
          e.nama.trim().toLowerCase() == current.nama.trim().toLowerCase() &&
          e.batchNumber < current.batchNumber;
    }).toList();

    if (older.isEmpty) return null;
    older.sort((a, b) => a.batchNumber.compareTo(b.batchNumber));
    return older.first;
  }

  Future<void> _tambahData() async {
    final baru = await Navigator.push<ProdukKombucha>(
      context,
      MaterialPageRoute(
        builder: (_) => FormScreen(existingItems: _allItems),
      ),
    );
    if (baru != null) {
      setState(() => _isLoading = true);
      try {
        await _apiService.createProduk(baru);
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item baru berhasil ditambahkan')),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _editData(ProdukKombucha item) async {
    final updated = await Navigator.push<ProdukKombucha>(
      context,
      MaterialPageRoute(
        builder: (_) => FormScreen(itemEdit: item, existingItems: _allItems),
      ),
    );
    if (updated != null) {
      setState(() => _isLoading = true);
      try {
        await _apiService.updateProduk(updated);
        await _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perubahan berhasil disimpan')),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _lakuSatu(ProdukKombucha item) async {
    if (item.stok <= 0) return;
    final updated = item.copyWith(
      stok: item.stok - 1,
      terjual: item.terjual + 1,
    );
    setState(() => _isLoading = true);
    try {
      await _apiService.updateProduk(updated);
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('+1 Laku untuk ${item.nama} (${item.batch})')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal update stok: $e')),
        );
      }
    }
  }

  void _konfirmasiHapus(ProdukKombucha item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus item?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          '"${item.nama}" (${item.batch}) akan dihapus permanen dari database.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoading = true);
              try {
                await _apiService.deleteProduk(item.id);
                await _loadData();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Item berhasil dihapus')),
                  );
                }
              } catch (e) {
                setState(() => _isLoading = false);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal hapus: $e')),
                  );
                }
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final readyItems = _allItems.where((e) => e.kategori == 'Ready Jual');
    final totalModal = readyItems.fold<int>(0, (sum, e) => sum + e.totalModalProduksi);
    final totalOmzet = readyItems.fold<int>(0, (sum, e) => sum + e.omzetLaku);
    final totalProfitBersih = readyItems.fold<int>(0, (sum, e) => sum + e.profitBersihLaku);
    final totalPotensiSisa = readyItems.fold<int>(0, (sum, e) => sum + e.potensiProfitSisa);
    final sudahBep = totalOmzet >= totalModal && totalModal > 0;

    final filteredItems = _allItems.where((item) {
      final cocokCari = item.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.keterangan.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!cocokCari) return false;

      switch (_selectedFilter) {
        case 'Ready Jual':
          return item.kategori == 'Ready Jual' && item.stok > 0;
        case 'Fermentasi':
          return item.kategori == 'Fermentasi';
        case 'Bahan Menipis':
          return item.kategori == 'Bahan & Kemasan' && item.stok <= 5;
        case 'Riwayat Habis':
          return item.kategori == 'Ready Jual' && item.stok == 0;
        default:
          return !(item.kategori == 'Ready Jual' && item.stok == 0);
      }
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Stok & Profit',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.ink),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan keuangan Ready Jual',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _kpiCard(
                      icon: Icons.account_balance_wallet_outlined,
                      bg: AppColors.teaSoft,
                      fg: AppColors.tea,
                      value: formatRupiah(totalModal),
                      title: 'Total Modal\nProduksi',
                    ),
                    const SizedBox(width: 8),
                    _kpiCard(
                      icon: Icons.payments_outlined,
                      bg: AppColors.sageSoft,
                      fg: AppColors.sage,
                      value: formatRupiah(totalOmzet),
                      title: 'Omzet Laku',
                      badge: sudahBep ? 'Sudah BEP' : 'Belum BEP',
                    ),
                    const SizedBox(width: 8),
                    _kpiCard(
                      icon: Icons.trending_up,
                      bg: AppColors.sage,
                      fg: Colors.white,
                      value: formatRupiah(totalProfitBersih),
                      title: 'Profit Bersih',
                      sub: 'Sisa: +${formatRupiah(totalPotensiSisa)}',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Cari nama item atau tanggal panen...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.inkSoft),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, idx) {
                      final f = _filters[idx];
                      final selected = _selectedFilter == f;
                      return ChoiceChip(
                        label: Text(f),
                        selected: selected,
                        selectedColor: AppColors.sage,
                        backgroundColor: AppColors.surface,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.ink,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                        onSelected: (_) => setState(() => _selectedFilter = f),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Daftar item (${filteredItems.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.sage))
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_errorMessage!, textAlign: TextAlign.center),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: _loadData,
                                child: const Text('Muat Ulang'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : filteredItems.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada data pada kategori ini.',
                              style: TextStyle(color: AppColors.inkSoft),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(14, 2, 14, 88),
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              return ProdukCard(
                                item: item,
                                olderBatchItem: _cariBatchLebihLama(item),
                                onEdit: () => _editData(item),
                                onDelete: () => _konfirmasiHapus(item),
                                onLakuSatu: () => _lakuSatu(item),
                              );
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahData,
        backgroundColor: AppColors.tea,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required Color bg,
    required Color fg,
    required String value,
    required String title,
    String? badge,
    String? sub,
  }) {
    return Expanded(
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: fg),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: fg),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 2,
              style: TextStyle(fontSize: 11, color: fg, height: 1.15),
            ),
            if (badge != null)
              Text(
                badge,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: fg),
              ),
            if (sub != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(sub, style: TextStyle(fontSize: 10, color: fg)),
              ),
          ],
        ),
      ),
    );
  }
}
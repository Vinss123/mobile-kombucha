import 'package:flutter/material.dart';

import '../models/produk_kombucha.dart';
import '../theme/app_theme.dart';

/// Kartu satu item. Tampilannya menyesuaikan kategori:
/// - Ready Jual   : badge hijau, harga jual, modal, dan untung per botol
/// - Fermentasi   : badge amber, estimasi panen (dari `keterangan`) menonjol
/// - Bahan        : sisa stok; merah peringatan bila stok <= [batasStokMenipis]
class ProdukCard extends StatelessWidget {
  const ProdukCard({
    super.key,
    required this.produk,
    required this.onEdit,
    required this.onDelete,
    required this.onLaku,
    this.batchLama,
  });

  final ProdukKombucha produk;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Tombol cepat "+1 Laku" (hanya tampil di kartu Ready Jual).
  final VoidCallback onLaku;

  /// Batch lebih lama dari produk yang sama yang masih punya stok (FIFO).
  /// Bila tidak null, kartu menampilkan peringatan "Jual Batch X dulu".
  final ProdukKombucha? batchLama;

  @override
  Widget build(BuildContext context) {
    final tema = _TemaKartu.dari(produk);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: produk.stokMenipis ? AppColors.danger : AppColors.border,
          width: produk.stokMenipis ? 1.5 : 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: tema.aksen),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 10, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, tema),
                    Text(
                      produk.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._buildIsi(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- header

  Widget _buildHeader(BuildContext context, _TemaKartu tema) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _Badge(tema: tema),
                if (produk.batch.isNotEmpty &&
                    produk.kategori != KategoriProduk.bahanKemasan)
                  _BatchBadge(label: produk.batch),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Edit',
          visualDensity: VisualDensity.compact,
          color: AppColors.sageDark,
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Hapus',
          visualDensity: VisualDensity.compact,
          color: AppColors.danger,
          onPressed: () => _konfirmasiHapus(context),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus item?'),
        content: Text(
          '"${produk.nama}" akan dihapus dari daftar dan tidak bisa dikembalikan.',
        ),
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
    if (yakin == true) onDelete();
  }

  // ------------------------------------------------------------------ isi

  List<Widget> _buildIsi() {
    switch (produk.kategori) {
      case KategoriProduk.readyJual:
        return _isiReady();
      case KategoriProduk.fermentasi:
        return _isiFermentasi();
      case KategoriProduk.bahanKemasan:
        return _isiBahan();
    }
  }

  List<Widget> _isiReady() {
    final profit = produk.profitPerBotol;
    final untung = profit >= 0;
    final lama = batchLama;
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _InfoTile(
              label: 'Harga jual',
              value: formatRupiah(produk.hargaJual),
            ),
          ),
          Expanded(
            child: _InfoTile(
              label: 'Modal',
              value: formatRupiah(produk.hargaModal),
            ),
          ),
          Expanded(
            child: _InfoTile(label: 'Stok', value: '${produk.stok} btl'),
          ),
          Expanded(
            child: _InfoTile(label: 'Terjual', value: '${produk.terjual} btl'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _Sorotan(
                icon: untung
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                latar: untung ? AppColors.sageSoft : AppColors.dangerSoft,
                teks: untung ? AppColors.sageDark : AppColors.dangerDark,
                judul: untung
                    ? '+Untung ${formatRupiah(profit)}/btl'
                    : '-Rugi ${formatRupiah(-profit)}/btl',
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              // Nonaktif otomatis saat stok habis.
              onPressed: produk.stok > 0 ? onLaku : null,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('+1 Laku'),
            ),
          ],
        ),
      ),
      if (lama != null) ...[
        const SizedBox(height: 10),
        _PeringatanFifo(batchLama: lama),
      ],
      ..._catatan(),
    ];
  }

  List<Widget> _isiFermentasi() {
    return [
      _Sorotan(
        icon: Icons.event_available_rounded,
        latar: AppColors.amberSoft,
        teks: AppColors.amberDark,
        label: 'Estimasi panen',
        judul: produk.keterangan.isEmpty
            ? 'Tanggal panen belum diisi'
            : produk.keterangan,
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _InfoTile(label: 'Jumlah', value: '${produk.stok} botol'),
          ),
          Expanded(
            child: _InfoTile(
              label: 'Modal / btl',
              value: formatRupiah(produk.hargaModal),
            ),
          ),
          Expanded(
            child: _InfoTile(
              label: 'Target jual',
              value: produk.hargaJual > 0 ? formatRupiah(produk.hargaJual) : '-',
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _isiBahan() {
    final menipis = produk.stokMenipis;
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _InfoTile(
              label: 'Sisa stok',
              value: '${produk.stok} ${produk.kategori.satuan}',
              warna: menipis ? AppColors.danger : null,
            ),
          ),
          Expanded(
            child: _InfoTile(
              label: 'Harga beli',
              value: formatRupiah(produk.hargaModal),
            ),
          ),
        ],
      ),
      if (menipis) ...[
        const SizedBox(height: 12),
        const _Sorotan(
          icon: Icons.warning_amber_rounded,
          latar: AppColors.dangerSoft,
          teks: AppColors.dangerDark,
          judul: 'Stok menipis, segera restok',
        ),
      ],
      ..._catatan(),
    ];
  }

  List<Widget> _catatan() {
    if (produk.keterangan.isEmpty) return const [];
    return [
      const SizedBox(height: 10),
      Text(
        produk.keterangan,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, height: 1.3, color: AppColors.inkSoft),
      ),
    ];
  }
}

// ============================================================ komponen kecil

/// Warna & label per kategori (termasuk kondisi stok menipis).
class _TemaKartu {
  const _TemaKartu({
    required this.label,
    required this.icon,
    required this.aksen,
    required this.latar,
    required this.teks,
  });

  final String label;
  final IconData icon;
  final Color aksen;
  final Color latar;
  final Color teks;

  factory _TemaKartu.dari(ProdukKombucha p) {
    switch (p.kategori) {
      case KategoriProduk.readyJual:
        return const _TemaKartu(
          label: 'Ready Jual',
          icon: Icons.check_circle_outline,
          aksen: AppColors.sage,
          latar: AppColors.sageSoft,
          teks: AppColors.sageDark,
        );
      case KategoriProduk.fermentasi:
        return const _TemaKartu(
          label: 'Fermentasi',
          icon: Icons.hourglass_top_rounded,
          aksen: AppColors.amber,
          latar: AppColors.amberSoft,
          teks: AppColors.amberDark,
        );
      case KategoriProduk.bahanKemasan:
        if (p.stokMenipis) {
          return const _TemaKartu(
            label: 'Stok menipis',
            icon: Icons.warning_amber_rounded,
            aksen: AppColors.danger,
            latar: AppColors.dangerSoft,
            teks: AppColors.dangerDark,
          );
        }
        return const _TemaKartu(
          label: 'Bahan & Kemasan',
          icon: Icons.inventory_2_outlined,
          aksen: AppColors.tea,
          latar: AppColors.sand,
          teks: AppColors.teaDark,
        );
    }
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.tema});

  final _TemaKartu tema;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tema.latar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(tema.icon, size: 15, color: tema.teks),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              tema.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: tema.teks,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label kecil + nilai. Nilai di-scale turun otomatis agar tidak overflow.
class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.warna});

  final String label;
  final String value;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: warna ?? AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Panel sorotan berwarna (untung per botol, estimasi panen, peringatan stok).
class _Sorotan extends StatelessWidget {
  const _Sorotan({
    required this.icon,
    required this.latar,
    required this.teks,
    required this.judul,
    this.label,
  });

  final IconData icon;
  final Color latar;
  final Color teks;
  final String judul;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: teks),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null)
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: teks,
                    ),
                  ),
                Text(
                  judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: teks,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge kecil berisi nomor batch, mis. "Batch 2".
class _BatchBadge extends StatelessWidget {
  const _BatchBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.teaDark,
        ),
      ),
    );
  }
}

/// Peringatan FIFO: ada batch lebih lama yang sebaiknya dijual duluan.
class _PeringatanFifo extends StatelessWidget {
  const _PeringatanFifo({required this.batchLama});

  final ProdukKombucha batchLama;

  @override
  Widget build(BuildContext context) {
    final nomor = nomorBatch(batchLama.batch) ?? batchLama.batch;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '⚠️ Jual Batch $nomor dulu (sisa ${batchLama.stok} btl)',
        style: const TextStyle(
          fontSize: 13,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: AppColors.amberDark,
        ),
      ),
    );
  }
}

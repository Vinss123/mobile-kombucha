import 'package:flutter/material.dart';
import '../models/produk_kombucha.dart';
import '../theme/app_theme.dart';

class ProdukCard extends StatelessWidget {
  final ProdukKombucha item;
  final ProdukKombucha? olderBatchItem;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onLakuSatu;

  const ProdukCard({
    super.key,
    required this.item,
    this.olderBatchItem,
    required this.onEdit,
    required this.onDelete,
    this.onLakuSatu,
  });

  @override
  Widget build(BuildContext context) {
    final isReady = item.kategori == 'Ready Jual';
    final isFermentasi = item.kategori == 'Fermentasi';
    final isBahanMenipis = item.kategori == 'Bahan & Kemasan' && item.stok <= 5;
    final isHabis = isReady && item.stok == 0;

    Color accentColor = AppColors.sage;
    Color badgeBg = AppColors.sageSoft;
    Color badgeText = AppColors.sage;

    if (isFermentasi) {
      accentColor = AppColors.tea;
      badgeBg = AppColors.teaSoft;
      badgeText = AppColors.tea;
    } else if (isBahanMenipis) {
      accentColor = AppColors.danger;
      badgeBg = AppColors.dangerSoft;
      badgeText = AppColors.danger;
    } else if (isHabis) {
      accentColor = AppColors.inkSoft;
      badgeBg = AppColors.border;
      badgeText = AppColors.inkSoft;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accentColor, width: 5)),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isHabis ? 'Riwayat Habis' : item.kategori,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: badgeText,
                      ),
                    ),
                  ),
                  if (item.batch != '-' && item.batch.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.teaSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.batch,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.tea,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.sage),
                    onPressed: onEdit,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
                    onPressed: onDelete,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                ],
              ),
              if (olderBatchItem != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.teaSoft,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.tea),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.tea),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Jual ${olderBatchItem!.batch} dulu (sisa ${olderBatchItem!.stok} btl)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.tea,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                item.nama,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              if (isReady)
                Row(
                  children: [
                    _metricColumn('Harga jual', formatRupiah(item.hargaJual)),
                    _metricColumn('Modal', formatRupiah(item.hargaModal)),
                    _metricColumn('Stok', '${item.stok} btl'),
                    _metricColumn('Terjual', '${item.terjual} btl'),
                  ],
                )
              else
                Row(
                  children: [
                    _metricColumn('Modal/Satuan', formatRupiah(item.hargaModal)),
                    _metricColumn(
                      isFermentasi ? 'Estimasi Hasil' : 'Sisa Stok',
                      '${item.stok} ${isFermentasi ? 'btl' : 'pcs'}',
                    ),
                  ],
                ),
              if (isReady && item.stok > 0) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.sageSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.trending_up, size: 18, color: AppColors.sage),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '+Untung ${formatRupiah(item.profitPerUnit)}/btl',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: AppColors.sage,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onLakuSatu,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sage,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('+1 Laku', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
              if (isBahanMenipis) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.error_outline, size: 16, color: AppColors.danger),
                      SizedBox(width: 6),
                      Text(
                        'Stok menipis, segera restok',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (item.keterangan.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  item.keterangan,
                  style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricColumn(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
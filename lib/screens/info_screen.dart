import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  String _namaUmkm = 'Rumah Seduh Kombucha';
  String _pemilik = 'Ibu Susi (Mitra UMKM)';
  String _alamat = 'Serang, Banten';
  String _whatsapp = '0812-0000-1234';
  String _pemasok = 'CV Kaca Nusantara (0812-3456-7801) • Botol amber 330ml';
  String _rasioF1 = 'Air 1L, Teh 7g, Gula 85g, Starter 150ml, 1 SCOBY (7-10 hari)';
  String _rasioF2 = 'Buah/Jus 5-10%, Ruang kosong 2-3 cm, Suhu ruang 2-4 hari';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _namaUmkm = prefs.getString('umkm_nama') ?? _namaUmkm;
      _pemilik = prefs.getString('umkm_pemilik') ?? _pemilik;
      _alamat = prefs.getString('umkm_alamat') ?? _alamat;
      _whatsapp = prefs.getString('umkm_wa') ?? _whatsapp;
      _pemasok = prefs.getString('umkm_pemasok') ?? _pemasok;
      _rasioF1 = prefs.getString('umkm_f1') ?? _rasioF1;
      _rasioF2 = prefs.getString('umkm_f2') ?? _rasioF2;
    });
  }

  void _bukaFormEdit() {
    final namaCtrl = TextEditingController(text: _namaUmkm);
    final pemilikCtrl = TextEditingController(text: _pemilik);
    final alamatCtrl = TextEditingController(text: _alamat);
    final waCtrl = TextEditingController(text: _whatsapp);
    final pemasokCtrl = TextEditingController(text: _pemasok);
    final f1Ctrl = TextEditingController(text: _rasioF1);
    final f2Ctrl = TextEditingController(text: _rasioF2);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Profil & Catatan Seduh',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _field(namaCtrl, 'Nama UMKM'),
              _field(pemilikCtrl, 'Nama Pemilik / Mitra'),
              _field(alamatCtrl, 'Alamat'),
              _field(waCtrl, 'Nomor WhatsApp'),
              _field(pemasokCtrl, 'Kontak Pemasok Botol'),
              _field(f1Ctrl, 'Catatan Fermentasi 1 (F1)'),
              _field(f2Ctrl, 'Catatan Fermentasi 2 (F2)'),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sage,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('umkm_nama', namaCtrl.text.trim());
                    await prefs.setString('umkm_pemilik', pemilikCtrl.text.trim());
                    await prefs.setString('umkm_alamat', alamatCtrl.text.trim());
                    await prefs.setString('umkm_wa', waCtrl.text.trim());
                    await prefs.setString('umkm_pemasok', pemasokCtrl.text.trim());
                    await prefs.setString('umkm_f1', f1Ctrl.text.trim());
                    await prefs.setString('umkm_f2', f2Ctrl.text.trim());
                    await _loadPrefs();
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profil & catatan tersimpan lokal')),
                      );
                    }
                  },
                  child: const Text('Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.surface,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          'Profil UMKM',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note, color: AppColors.sage, size: 28),
            onPressed: _bukaFormEdit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.sage,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(Icons.eco, color: AppColors.sage),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _namaUmkm,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _pemilik,
                              style: const TextStyle(color: AppColors.sageSoft),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('Alamat: $_alamat', style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('WhatsApp: $_whatsapp', style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Kontak pemasok botol',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(_pemasok),
            ),
            const SizedBox(height: 18),
            const Text(
              'Catatan rasio seduhan dasar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _infoBox('Fermentasi Pertama (F1)', _rasioF1, Icons.eco_outlined),
            const SizedBox(height: 10),
            _infoBox('Fermentasi Kedua (F2)', _rasioF2, Icons.local_drink_outlined),
          ],
        ),
      ),
    );
  }

  Widget _infoBox(String title, String content, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.sage),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Text(content, style: const TextStyle(color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}
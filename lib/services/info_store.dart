import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/info_usaha.dart';

/// Simpan & muat data halaman Profil secara lokal (shared_preferences).
/// Seluruh `InfoUsaha` disimpan sebagai satu string JSON.
class InfoStore {
  InfoStore._();

  static const String _kunci = 'info_usaha_v1';

  /// Mengembalikan data tersimpan, atau data bawaan bila belum ada / rusak.
  static Future<InfoUsaha> muat() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kunci);
      if (raw == null) return InfoUsaha.bawaan();
      return InfoUsaha.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return InfoUsaha.bawaan();
    }
  }

  static Future<void> simpan(InfoUsaha info) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunci, jsonEncode(info.toJson()));
  }

  /// Hapus data tersimpan (kembali ke data bawaan pada `muat()` berikutnya).
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunci);
  }
}

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFAF6EE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE6DFCC);

  static const Color ink = Color(0xFF26261F);
  static const Color inkSoft = Color(0xFF626055);

  static const Color sage = Color(0xFF3B5E44);
  static const Color sageSoft = Color(0xFFE2EDDF);

  static const Color tea = Color(0xFF9A5B14);
  static const Color teaSoft = Color(0xFFFFF3D6);

  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEE2E2);
}

String formatRupiah(int angka) {
  final isNegatif = angka < 0;
  final str = angka.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    final posisiDariBelakang = str.length - i;
    buffer.write(str[i]);
    if (posisiDariBelakang > 1 && posisiDariBelakang % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${isNegatif ? '-' : ''}Rp${buffer.toString()}';
}
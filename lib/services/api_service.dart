import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/produk_kombucha.dart';

class ApiService {
  static const String baseUrl =
      'https://6b198843024dcaf4a4c25d43.mockapi.io/produk';

  Future<List<ProdukKombucha>> fetchProduk() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data
          .map((e) => ProdukKombucha.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal memuat data (${response.statusCode})');
    }
  }

  Future<ProdukKombucha> createProduk(ProdukKombucha produk) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(produk.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return ProdukKombucha.fromJson(
          json.decode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Gagal menambah data (${response.statusCode})');
    }
  }

  Future<ProdukKombucha> updateProduk(ProdukKombucha produk) async {
    final response = await http.put(
      Uri.parse('$baseUrl/${produk.id}'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(produk.toJson()),
    );
    if (response.statusCode == 200) {
      return ProdukKombucha.fromJson(
          json.decode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Gagal memperbarui data (${response.statusCode})');
    }
  }

  Future<void> deleteProduk(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data (${response.statusCode})');
    }
  }
}
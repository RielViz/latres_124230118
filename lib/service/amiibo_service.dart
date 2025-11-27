import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/amiibo_model.dart';

class AmiiboService {
  static const String _baseUrl = 'https://www.amiiboapi.com/api/amiibo';

  // 1. Ambil data dari API
  Future<List<Amiibo>> fetchAmiiboList() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      final List<dynamic> data = jsonResponse['amiibo'];
      return data.map((json) => Amiibo.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load amiibo data');
    }
  }

  // 2. Ambil List Favorit dari Local Storage
  Future<List<Amiibo>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList('favorites') ?? [];
    return saved.map((item) => Amiibo.fromJson(jsonDecode(item))).toList();
  }

  // 3. Tambah ke Favorit (Return true jika berhasil, false jika sudah ada)
  Future<bool> addFavorite(Amiibo amiibo) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList('favorites') ?? [];

    // Cek apakah item sudah ada berdasarkan ID
    bool isExist = saved.any((item) {
      final Map<String, dynamic> decoded = jsonDecode(item);
      return (decoded['head'] + decoded['tail']) == amiibo.id;
    });

    if (!isExist) {
      saved.add(jsonEncode(amiibo.toJson()));
      await prefs.setStringList('favorites', saved);
      return true; // Berhasil disimpan
    }
    return false; // Gagal karena duplikat
  }

  // 4. Hapus dari Favorit
  Future<void> removeFavorite(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> saved = prefs.getStringList('favorites') ?? [];
    
    saved.removeWhere((item) {
      final Map<String, dynamic> decoded = jsonDecode(item);
      return (decoded['head'] + decoded['tail']) == id;
    });

    await prefs.setStringList('favorites', saved);
  }
}
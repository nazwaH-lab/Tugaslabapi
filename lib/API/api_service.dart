import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tugas4/models/meal_model.dart'; 

class ApiService {
  static const _apiKey = 'fe774bda1ce246d5a0743b125c3c6209';
  final String _baseUrl =
    'https://newsapi.org/v2/everything?q=apple&from=2025-10-27&to=2025-10-27&sortBy=popularity&apiKey=$_apiKey';

  Future<List<Meal>> fetchMeals() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        final List<dynamic> articles = json['articles'];

        return articles.map((article) => Meal.fromJson(article)).toList();
      } else {
        throw Exception('Gagal Memuat Berita (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Gagal Menghubungkan ke API: $e');
    }
  }
}

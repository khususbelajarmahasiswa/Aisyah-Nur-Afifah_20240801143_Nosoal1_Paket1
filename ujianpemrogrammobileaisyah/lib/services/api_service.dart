import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  static final Map<int, Map<String, String>> _mappedTitles = {
    1: {'title': 'Laskar Pelangi', 'author': 'Andrea Hirata'},
    2: {'title': 'Bumi Manusia', 'author': 'Pramoedya Ananta Toer'},
    3: {'title': 'Filosofi Teras', 'author': 'Henry Manampiring'},
    4: {'title': 'Laut Bercerita', 'author': 'Leila S. Chudori'},
    5: {'title': 'Negeri 5 Menara', 'author': 'A. Fuadi'},
  };

  /// GET 5 initial books from API
  static Future<List<Book>> fetchInitialBooks() async {
    final response = await http
        .get(Uri.parse('$baseUrl/posts?_limit=5'))
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((json) {
        final map = Map<String, dynamic>.from(json);
        int id = map['id'] is int ? map['id'] : int.tryParse(map['id'].toString()) ?? 0;

        if (_mappedTitles.containsKey(id)) {
          map['title'] = _mappedTitles[id]!['title'];
          map['author'] = _mappedTitles[id]!['author'];
        }
        map['userId'] = map['userId'] ?? 345;
        return Book.fromJson(map);
      }).toList();
    } else {
      throw Exception('Gagal memuat data dari API (${response.statusCode})');
    }
  }

  /// POST new book to API with NIM (userId: 345)
  static Future<Book> postBook(Book book) async {
    final String authorWithNim = book.author.contains('NIM 345')
        ? book.author
        : '${book.author} (NIM 345)';

    final bodyData = {
      'title': book.title,
      'author': authorWithNim,
      'latitude': book.latitude,
      'longitude': book.longitude,
      'userId': book.userId,
    };

    final response = await http
        .post(
          Uri.parse('$baseUrl/posts'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode(bodyData),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 201 || response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      int generatedId = responseData['id'] is int
          ? responseData['id']
          : int.tryParse(responseData['id']?.toString() ?? '') ??
              DateTime.now().millisecondsSinceEpoch;

      return book.copyWith(id: generatedId);
    } else {
      throw Exception('Gagal mengirim data ke API (${response.statusCode})');
    }
  }

  /// DELETE book from API by ID
  static Future<bool> deleteBook(int id) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/posts/$id'))
          .timeout(const Duration(seconds: 8));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}

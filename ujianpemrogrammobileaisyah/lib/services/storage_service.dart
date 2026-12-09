import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/book.dart';
import 'api_service.dart';

class StorageService {
  static const String _fileName = 'books.json';

  static Future<File?> _getLocalFile() async {
    if (kIsWeb) return null;
    try {
      final directory = await getApplicationDocumentsDirectory();
      return File('${directory.path}/$_fileName');
    } catch (e) {
      return null;
    }
  }

  /// Reads stored books from local JSON file
  static Future<List<Book>> readBooks() async {
    try {
      final file = await _getLocalFile();
      if (file != null && await file.exists()) {
        final contents = await file.readAsString();
        if (contents.isNotEmpty) {
          final List<dynamic> jsonList = jsonDecode(contents);
          return jsonList
              .map((item) => Book.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Error reading local JSON: $e');
    }
    return [];
  }

  /// Writes books list to local JSON file
  static Future<void> writeBooks(List<Book> books) async {
    try {
      final file = await _getLocalFile();
      if (file != null) {
        final jsonList = books.map((b) => b.toJson()).toList();
        await file.writeAsString(jsonEncode(jsonList));
      }
    } catch (e) {
      debugPrint('Error writing local JSON: $e');
    }
  }

  /// Initial sync: Load local first; if empty or contains Latin dummy text, fetch mapped initial books.
  static Future<List<Book>> initSync() async {
    List<Book> books = await readBooks();
    
    // Check if books empty or contains old dummy latin titles
    bool hasLatin = books.any((b) => b.title.toLowerCase().contains('qui est') || b.title.toLowerCase().contains('sunt aut'));
    
    if (books.isEmpty || hasLatin) {
      try {
        books = await ApiService.fetchInitialBooks();
        await writeBooks(books);
      } catch (e) {
        debugPrint('Fallback initial books due to error: $e');
        books = [
          Book(
            id: 1,
            title: 'Laskar Pelangi',
            author: 'Andrea Hirata',
            isRead: false,
            latitude: -6.1754,
            longitude: 106.8272,
            userId: 345,
          ),
          Book(
            id: 2,
            title: 'Bumi Manusia',
            author: 'Pramoedya Ananta Toer',
            isRead: true,
            latitude: -6.1754,
            longitude: 106.8272,
            userId: 345,
          ),
          Book(
            id: 3,
            title: 'Filosofi Teras',
            author: 'Henry Manampiring',
            isRead: false,
            latitude: -6.1754,
            longitude: 106.8272,
            userId: 345,
          ),
          Book(
            id: 4,
            title: 'Laut Bercerita',
            author: 'Leila S. Chudori',
            isRead: true,
            latitude: -6.1754,
            longitude: 106.8272,
            userId: 345,
          ),
          Book(
            id: 5,
            title: 'Negeri 5 Menara',
            author: 'A. Fuadi',
            isRead: false,
            latitude: -6.1754,
            longitude: 106.8272,
            userId: 345,
          ),
        ];
        await writeBooks(books);
      }
    }
    return books;
  }
}

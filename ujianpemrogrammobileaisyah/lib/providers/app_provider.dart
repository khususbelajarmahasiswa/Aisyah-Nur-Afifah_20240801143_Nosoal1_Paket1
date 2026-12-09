import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  List<Book> _books = [];
  bool _isLoading = false;
  bool _isDarkMode = false;
  Locale _locale = const Locale('en');

  // Student details
  final String studentName = 'Aisyah';
  final String studentNim = '345';
  final String studentClass = 'Pemrograman Mobile';

  List<Book> get books => List.unmodifiable(_books);
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  Locale get locale => _locale;

  int get totalBooks => _books.length;
  int get readBooksCount => _books.where((b) => b.isRead).length;
  int get unreadBooksCount => _books.where((b) => !b.isRead).length;

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    _books = await StorageService.initSync();

    _isLoading = false;
    notifyListeners();
  }

  /// Add a new book (POST REST API + local sync)
  Future<bool> addBook({
    required String title,
    required String author,
    required double latitude,
    required double longitude,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newBook = Book(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title,
        author: author,
        isRead: false,
        latitude: latitude,
        longitude: longitude,
        userId: 345,
      );

      // Perform POST REST API
      final createdBook = await ApiService.postBook(newBook);

      _books.insert(0, createdBook);
      await StorageService.writeBooks(_books);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding book: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Toggle read status for a book
  Future<void> toggleIsRead(int bookId) async {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1) {
      _books[index] = _books[index].copyWith(isRead: !_books[index].isRead);
      await StorageService.writeBooks(_books);
      notifyListeners();
    }
  }

  /// Delete a book by ID (DELETE REST API + local sync)
  Future<bool> deleteBook(int bookId) async {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index == -1) return false;

    _isLoading = true;
    notifyListeners();

    await ApiService.deleteBook(bookId);

    _books.removeAt(index);
    await StorageService.writeBooks(_books);

    _isLoading = false;
    notifyListeners();
    return true;
  }

  /// Toggle light / dark mode
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  /// Toggle or switch locale language (id / en)
  void setLocale(Locale newLocale) {
    if (_locale != newLocale) {
      _locale = newLocale;
      notifyListeners();
    }
  }

  void toggleLanguage() {
    if (_locale.languageCode == 'id') {
      setLocale(const Locale('en'));
    } else {
      setLocale(const Locale('id'));
    }
  }
}

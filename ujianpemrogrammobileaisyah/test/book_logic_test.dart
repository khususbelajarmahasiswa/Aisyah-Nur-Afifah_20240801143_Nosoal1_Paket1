import 'package:flutter_test/flutter_test.dart';
import 'package:ujianpemrogrammobileaisyah/models/book.dart';

void main() {
  group('Book Logic Unit Test', () {
    test('Toggle reading status changes isRead from false to true', () {
      final book = Book(
        id: 1,
        title: 'Bumi Manusia',
        author: 'Pramoedya',
        isRead: false,
      );

      final updatedBook = book.copyWith(isRead: !book.isRead);

      expect(updatedBook.isRead, isTrue);
    });

    test('Calculate total read books correctly', () {
      final books = [
        Book(id: 1, title: 'Book A', author: 'Author A', isRead: true),
        Book(id: 2, title: 'Book B', author: 'Author B', isRead: false),
        Book(id: 3, title: 'Book C', author: 'Author C', isRead: true),
      ];

      final readCount = books.where((b) => b.isRead).length;
      final unreadCount = books.where((b) => !b.isRead).length;

      expect(readCount, 2);
      expect(unreadCount, 1);
    });
  });
}

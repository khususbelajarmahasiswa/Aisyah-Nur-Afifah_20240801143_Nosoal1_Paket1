import 'package:flutter_test/flutter_test.dart';
import 'package:ujianpemrogrammobileaisyah/models/book.dart';

void main() {
  group('Book Model Unit Test', () {
    test('Book.fromJson parses valid json correctly', () {
      final json = {
        'id': 101,
        'title': 'Laskar Pelangi',
        'author': 'Andrea Hirata',
        'isRead': true,
        'latitude': -6.1754,
        'longitude': 106.8272,
        'userId': 345,
      };

      final book = Book.fromJson(json);

      expect(book.id, 101);
      expect(book.title, 'Laskar Pelangi');
      expect(book.author, 'Andrea Hirata');
      expect(book.isRead, isTrue);
      expect(book.latitude, -6.1754);
      expect(book.longitude, 106.8272);
      expect(book.userId, 345);
    });

    test('Book.fromJson assigns default author and coordinates when missing', () {
      final json = {
        'id': 1,
        'title': 'Demo Book',
        'userId': 345,
      };

      final book = Book.fromJson(json);

      expect(book.id, 1);
      expect(book.title, 'Demo Book');
      expect(book.author, 'Penulis Demo 345');
      expect(book.isRead, isFalse);
      expect(book.latitude, 0.0);
      expect(book.longitude, 0.0);
    });
  });
}

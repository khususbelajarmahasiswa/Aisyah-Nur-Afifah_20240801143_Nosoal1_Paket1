import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ujianpemrogrammobileaisyah/providers/app_provider.dart';
import 'package:ujianpemrogrammobileaisyah/screens/book_list_screen.dart';

void main() {
  testWidgets('BookListScreen displays AppBar title with NIM 345 and Add Book FAB',
      (WidgetTester tester) async {
    final provider = AppProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: BookListScreen(),
        ),
      ),
    );

    // Verify AppBar contains NIM 345
    expect(find.textContaining('345'), findsOneWidget);

    // Verify Add Book FAB exists
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Tambah Buku'), findsOneWidget);
  });
}

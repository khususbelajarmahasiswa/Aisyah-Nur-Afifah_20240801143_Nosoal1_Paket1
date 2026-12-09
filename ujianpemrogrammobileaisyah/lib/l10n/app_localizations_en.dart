// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get bookCatalog => 'Book Catalog';

  @override
  String get addBook => 'Add Book';

  @override
  String get delete => 'Delete';

  @override
  String get title => 'Title';

  @override
  String get author => 'Author';

  @override
  String get readingStatus => 'Reading Status';

  @override
  String get notRead => 'Not Read';

  @override
  String get read => 'Read';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterBookTitle => 'Enter book title';

  @override
  String get enterAuthorName => 'Enter author name';

  @override
  String get fetchLocation => 'Fetch Location Coordinates (LBS)';

  @override
  String get saveBook => 'Save Book';

  @override
  String get summary => 'Summary & Statistics';

  @override
  String get language => 'Language';

  @override
  String get studentProfile => 'Student Profile';

  @override
  String get splashWelcome => 'Welcome to Book Catalog';

  @override
  String get enterApp => 'Enter Application';

  @override
  String get totalBooks => 'Total Books';

  @override
  String get locationAcquired => 'Coordinates acquired';

  @override
  String get confirmDelete => 'Are you sure you want to delete this book?';

  @override
  String get cancel => 'Cancel';
}

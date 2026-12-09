import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @bookCatalog.
  ///
  /// In id, this message translates to:
  /// **'Katalog Buku'**
  String get bookCatalog;

  /// No description provided for @addBook.
  ///
  /// In id, this message translates to:
  /// **'Tambah Buku'**
  String get addBook;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @title.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get title;

  /// No description provided for @author.
  ///
  /// In id, this message translates to:
  /// **'Penulis'**
  String get author;

  /// No description provided for @readingStatus.
  ///
  /// In id, this message translates to:
  /// **'Status Baca'**
  String get readingStatus;

  /// No description provided for @notRead.
  ///
  /// In id, this message translates to:
  /// **'Belum Dibaca'**
  String get notRead;

  /// No description provided for @read.
  ///
  /// In id, this message translates to:
  /// **'Sudah Dibaca'**
  String get read;

  /// No description provided for @location.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get location;

  /// No description provided for @darkMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Gelap'**
  String get darkMode;

  /// No description provided for @enterBookTitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan judul buku'**
  String get enterBookTitle;

  /// No description provided for @enterAuthorName.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama penulis'**
  String get enterAuthorName;

  /// No description provided for @fetchLocation.
  ///
  /// In id, this message translates to:
  /// **'Ambil Titik Koordinat (LBS)'**
  String get fetchLocation;

  /// No description provided for @saveBook.
  ///
  /// In id, this message translates to:
  /// **'Simpan Buku'**
  String get saveBook;

  /// No description provided for @summary.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan & Statistik'**
  String get summary;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @studentProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil Mahasiswa'**
  String get studentProfile;

  /// No description provided for @splashWelcome.
  ///
  /// In id, this message translates to:
  /// **'Selamat Datang di Katalog Buku'**
  String get splashWelcome;

  /// No description provided for @enterApp.
  ///
  /// In id, this message translates to:
  /// **'Masuk Aplikasi'**
  String get enterApp;

  /// No description provided for @totalBooks.
  ///
  /// In id, this message translates to:
  /// **'Total Buku'**
  String get totalBooks;

  /// No description provided for @locationAcquired.
  ///
  /// In id, this message translates to:
  /// **'Koordinat diperoleh'**
  String get locationAcquired;

  /// No description provided for @confirmDelete.
  ///
  /// In id, this message translates to:
  /// **'Apakah Anda yakin ingin menghapus buku ini?'**
  String get confirmDelete;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

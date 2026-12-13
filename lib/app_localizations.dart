import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static final Set<Locale> _supportedLocales = {
    Locale('id', ''),
    Locale('en', ''),
  };

  static bool isSupported(Locale locale) => _supportedLocales.contains(locale);

  static List<Locale> getSupportedLocales() => _supportedLocales.toList();

  String _translate(String key) {
    final Map<String, Map<String, String>> strings = {
      'appTitle': {
        'id': 'Orbite',
        'en': 'Orbite',
      },
      'home': {
        'id': 'Beranda',
        'en': 'Home',
      },
      'explore': {
        'id': 'Jelajahi',
        'en': 'Explore',
      },
      'learn': {
        'id': 'Belajar',
        'en': 'Learn',
      },
      'trivia': {
        'id': 'Trivia',
        'en': 'Trivia',
      },
      'settings': {
        'id': 'Pengaturan',
        'en': 'Settings',
      },
      'language': {
        'id': 'Bahasa',
        'en': 'Language',
      },
      'editProfile': {
        'id': 'Edit Profil',
        'en': 'Edit Profile',
      },
      'changeEmail': {
        'id': 'Ganti Email',
        'en': 'Change Email',
      },
      'changePassword': {
        'id': 'Ganti Password',
        'en': 'Change Password',
      },
      'logout': {
        'id': 'Logout',
        'en': 'Logout',
      },
      'save': {
        'id': 'Simpan',
        'en': 'Save',
      },
      'cancel': {
        'id': 'Batal',
        'en': 'Cancel',
      },
    };

    final langMap = strings[key];
    if (langMap != null) {
      final value = langMap[locale.languageCode];
      if (value != null) {
        return value;
      }
    }
    return key;
  }

  String get appTitle => _translate('appTitle');
  String get home => _translate('home');
  String get explore => _translate('explore');
  String get learn => _translate('learn');
  String get trivia => _translate('trivia');
  String get settings => _translate('settings');
  String get language => _translate('language');
  String get editProfile => _translate('editProfile');
  String get changeEmail => _translate('changeEmail');
  String get changePassword => _translate('changePassword');
  String get logout => _translate('logout');
  String get save => _translate('save');
  String get cancel => _translate('cancel');
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant AppLocalizationsDelegate old) => false;
}

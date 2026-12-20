import 'dart:ui';

/// Languages offered in You → Language. [code] is a BCP-47 language tag.
class AppLanguage {
  const AppLanguage(this.code, this.native, this.english);
  final String code; // '' = follow the phone
  final String native;
  final String english;
  Locale? get locale => code.isEmpty ? null : Locale(code);
}

const kLanguages = <AppLanguage>[
  AppLanguage('', 'Phone language', 'Follow your phone'),
  AppLanguage('en', 'English', 'English'),
  AppLanguage('es', 'Español', 'Spanish'),
  AppLanguage('fr', 'Français', 'French'),
  AppLanguage('de', 'Deutsch', 'German'),
  AppLanguage('pt', 'Português', 'Portuguese'),
  AppLanguage('it', 'Italiano', 'Italian'),
  AppLanguage('tr', 'Türkçe', 'Turkish'),
  AppLanguage('ru', 'Русский', 'Russian'),
  AppLanguage('id', 'Bahasa Indonesia', 'Indonesian'),
  AppLanguage('hi', 'हिन्दी', 'Hindi'),
  AppLanguage('bn', 'বাংলা', 'Bengali'),
  AppLanguage('ta', 'தமிழ்', 'Tamil'),
  AppLanguage('si', 'සිංහල', 'Sinhala'),
  AppLanguage('ja', '日本語', 'Japanese'),
  AppLanguage('ko', '한국어', 'Korean'),
  AppLanguage('zh', '中文', 'Chinese'),
];

AppLanguage languageByCode(String code) =>
    kLanguages.firstWhere((l) => l.code == code, orElse: () => kLanguages[1]);

/// Languages whose app text is fully translated. Others still show English
/// text, while dates, time pickers and system dialogs follow the language.
const kTranslated = <String>{'en'};

import 'package:flutter_pecha/core/brand/brand.dart';

class AppConfig {
  AppConfig._();

  static const String appName = 'WeBuddhist';
  static const String appPackageName = 'org.pecha.app';
  
  /// The link people share to get the app; empty until there is one.
  /// WeBuddhist's is an Airbridge tracking link that handles attribution and
  /// opens the right app store.
  static const String airbridgeTrackingLink = Brand.shareUrl;

  // Direct store URLs, empty until the app is listed there.
  static const String appStoreUrl = Brand.appStoreUrl;
  static const String playStoreUrl = Brand.playStoreUrl;

  // Font configuration
  static const String englishSystemFont = Brand.fontUi;
  static const String englishContentFont = Brand.fontContent;
  static const String chineseSystemFont = 'Noto Sans Traditional Chinese';
  static const String chineseContentFont = 'Noto Serif Traditional Chinese';
  static const String simplifiedChineseSystemFont =
      'Noto Sans Simplified Chinese';
  static const String simplifiedChineseContentFont =
      'Noto Serif Simplified Chinese';
  // Bundled builds of Noto Serif Tibetan / BabelStone Tibetan with vertical
  // metrics fitted to Tibetan ink (assets/fonts/README.md).
  static const String tibetanSystemFont = 'NotoSerifTibetanWB';
  static const String tibetanContentFont = 'WBTibetanContent';

  // Language configuration
  static const String tibetanLanguageCode = 'bo';
  static const String englishLanguageCode = 'en';
  static const String chineseLanguageCode = 'zh';
  static const String simplifiedChineseLanguageCode = 'zh-Hans';
  static const String hindiLanguageCode = 'hi';
  static const String marathiLanguageCode = 'mr';
  static const String sinhalaLanguageCode = 'si';
  static const String italianLanguageCode = 'it';
  static const String mongolianLanguageCode = 'mn';
  static const String nepaliLanguageCode = 'ne';
  static const String thaiLanguageCode = 'th';
  static const String burmeseLanguageCode = 'my';
  static const String vietnameseLanguageCode = 'vi';
  static const String tibetanAdaptationLanguageCode = 'tib';
  static const String tibetanTransliterationLanguageCode = 'tibphono';
  static final List<String> supportedLanguages = Brand.filterLanguages(const [
    'en',
    'zh',
    simplifiedChineseLanguageCode,
    'bo',
    'hi',
    'mr',
    'mn',
    'ne',
    'th',
    'my',
    'vi',
    'si',
    'it',
  ], (code) => code);

  /// Maps a language [localeCode] onto a bundled UI locale.
  ///
  /// Returns [localeCode] when the app ships an ARB for it; otherwise English.
  /// Used by `applyUiLocaleForContent` so chrome can fall back when the user
  /// picks a content language the UI cannot render.
  static String resolveContentLanguage(String localeCode) {
    final code = localeCode.replaceAll('_', '-').toLowerCase();
    for (final supported in supportedLanguages) {
      if (supported.toLowerCase() == code) return supported;
    }
    return englishLanguageCode;
  }

  // Theme configuration
  static const String defaultLanguage = 'en';
  static const String defaultThemeMode = 'system';
}

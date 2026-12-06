import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Supported UI languages — mirrors `SUPPORTED_LANGUAGES` in
/// `client/src/i18n/index.ts`.
const List<String> supportedLanguages = ['en', 'ar'];

/// Loads `assets/i18n/en.json` and `assets/i18n/ar.json` (identical files to
/// the web client's `src/i18n/locales/*.json`) and exposes the same `t(key)`
/// lookup with `{{token}}` interpolation that `react-i18next` provides there.
class AppLocalizations {
  AppLocalizations._(this.languageCode, this._strings);

  final String languageCode;
  final Map<String, dynamic> _strings;

  bool get isRtl => languageCode == 'ar';

  static final Map<String, Map<String, dynamic>> _cache = {};

  static Future<AppLocalizations> load(String languageCode) async {
    final code = supportedLanguages.contains(languageCode) ? languageCode : 'en';
    if (!_cache.containsKey(code)) {
      final raw = await rootBundle.loadString('assets/i18n/$code.json');
      _cache[code] = json.decode(raw) as Map<String, dynamic>;
    }
    return AppLocalizations._(code, _cache[code]!);
  }

  /// Looks up a dotted key, e.g. `t('upload.title')`, and interpolates any
  /// `{{placeholder}}` tokens found in [params] — same semantics as
  /// i18next's default interpolation used throughout the React pages.
  String t(String key, [Map<String, Object?>? params]) {
    dynamic node = _strings;
    for (final part in key.split('.')) {
      if (node is Map<String, dynamic> && node.containsKey(part)) {
        node = node[part];
      } else {
        return key; // Fallback: same as i18next returning the key when missing.
      }
    }
    var value = node?.toString() ?? key;
    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{{$k}}', '$v');
      });
    }
    return value;
  }
}

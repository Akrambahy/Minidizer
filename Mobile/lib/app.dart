import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';
import 'pages/upload_page.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

/// Mirrors `client/src/App.tsx`. The web app's `<Routes>` (`/upload`,
/// `/assessment/:id`, `/analysis/:id`) become Flutter `Navigator` pushes
/// starting from [UploadPage]; `AppProvider` becomes the [AppState]
/// `ChangeNotifierProvider` set up in `main.dart`.
class MinidizerApp extends StatefulWidget {
  const MinidizerApp({super.key});

  @override
  State<MinidizerApp> createState() => _MinidizerAppState();
}

class _MinidizerAppState extends State<MinidizerApp> {
  AppLocalizations? _t;
  String? _loadedLanguage;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (!appState.isRestored) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    if (_loadedLanguage != appState.language) {
      _loadedLanguage = appState.language;
      _t = null;
      AppLocalizations.load(appState.language).then((loaded) {
        if (mounted) setState(() => _t = loaded);
      });
    }

    final t = _t;
    if (t == null) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MINIDIZER',
      theme: AppTheme.forLanguage(t.languageCode),
      // Mirrors `applyDocumentDirection` in `client/src/i18n/index.ts`
      // (`document.documentElement.dir = language === 'ar' ? 'rtl' : 'ltr'`).
      builder: (context, child) => Directionality(
        textDirection: t.isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: UploadPage(t: t),
    );
  }
}

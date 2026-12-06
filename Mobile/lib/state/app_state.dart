import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Mirrors `client/src/context/AppContext.tsx`: holds the in-progress
/// assessment, the student's answers, and the resulting analysis, and
/// persists them so the flow survives the app being backgrounded — the
/// mobile equivalent of the web client's `sessionStorage` persistence.
class AppState extends ChangeNotifier {
  static const _storageKey = 'eduanalyzer:state:v1';
  static const _languageKey = 'eduanalyzer:language';

  Assessment? _assessment;
  List<StudentAnswer> _answers = [];
  AnalysisResult? _analysis;
  String? _sourceFileName;
  String _language = 'en';
  bool _restored = false;

  Assessment? get assessment => _assessment;
  List<StudentAnswer> get answers => List.unmodifiable(_answers);
  AnalysisResult? get analysis => _analysis;
  String? get sourceFileName => _sourceFileName;
  String get language => _language;
  bool get isRestored => _restored;

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString(_languageKey) ?? 'en';

    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final parsed = json.decode(raw) as Map<String, dynamic>;
        if (parsed['assessment'] != null) {
          _assessment = Assessment.fromJson(parsed['assessment'] as Map<String, dynamic>);
        }
        _answers = (parsed['answers'] as List<dynamic>? ?? [])
            .map((a) => StudentAnswer.fromJson(a as Map<String, dynamic>))
            .toList();
        if (parsed['analysis'] != null) {
          _analysis = AnalysisResult.fromJson(parsed['analysis'] as Map<String, dynamic>);
        }
        _sourceFileName = parsed['sourceFileName'] as String?;
      } catch (_) {
        // Ignore corrupt/incompatible persisted state — same tolerance as
        // the web client's try/catch around sessionStorage parsing.
      }
    }
    _restored = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'assessment': _assessment?.toJson(),
      'answers': _answers.map((a) => a.toJson()).toList(),
      'analysis': _analysis?.toJson(),
      'sourceFileName': _sourceFileName,
    };
    try {
      await prefs.setString(_storageKey, json.encode(data));
    } catch (_) {
      // Ignore quota/storage failures — in-memory state still works, same
      // as the web client's try/catch around sessionStorage.setItem.
    }
  }

  void setAssessment(Assessment a) {
    _assessment = a;
    _answers = [];
    _analysis = null;
    notifyListeners();
    _persist();
  }

  void setAnswers(List<StudentAnswer> a) {
    _answers = a;
    notifyListeners();
    _persist();
  }

  void setAnalysis(AnalysisResult a) {
    _analysis = a;
    notifyListeners();
    _persist();
  }

  void setSourceFileName(String n) {
    _sourceFileName = n;
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    _language = languageCode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  Future<void> reset() async {
    _assessment = null;
    _answers = [];
    _analysis = null;
    _sourceFileName = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import '../services/file_text_extractor.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_header.dart';
import '../widgets/file_upload_zone.dart';
import '../widgets/state_placeholders.dart';
import 'assessment_page.dart';

/// Mirrors `client/src/pages/UploadPage.tsx`: pick a PDF/DOCX/TXT file,
/// extract its text on-device, preview it, then call
/// `POST /api/assessments/generate` on the same backend the web client uses.
class UploadPage extends StatefulWidget {
  const UploadPage({super.key, required this.t});

  final AppLocalizations t;

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  String? _fileName;
  int? _fileSize;
  String _extractedContent = '';
  bool _isExtracting = false;
  bool _isGenerating = false;
  String? _error;

  final _apiService = ApiService();

  Future<void> _onFilePicked(PlatformFile platformFile) async {
    setState(() {
      _fileName = platformFile.name;
      _fileSize = platformFile.size;
      _isExtracting = true;
      _error = null;
      _extractedContent = '';
    });
    try {
      final bytes = platformFile.bytes;
      if (bytes == null) {
        throw FileTextExtractorException('Could not read the selected file.');
      }
      final content = await extractTextFromFile(fileName: _fileName!, bytes: bytes);
      if (content.length < 80) {
        throw FileTextExtractorException(
          'Not enough readable text was found. The file may be scanned or image-only.',
        );
      }
      setState(() => _extractedContent = content);
    } catch (e) {
      setState(() {
        _fileName = null;
        _fileSize = null;
        _error = e is FileTextExtractorException ? e.message : 'Could not read the uploaded file.';
      });
    } finally {
      setState(() => _isExtracting = false);
    }
  }

  void _handleClear() {
    setState(() {
      _fileName = null;
      _fileSize = null;
      _extractedContent = '';
      _error = null;
    });
  }

  Future<void> _handleGenerate() async {
    if (_fileName == null || _extractedContent.trim().isEmpty) return;
    setState(() {
      _isGenerating = true;
      _error = null;
    });
    final appState = context.read<AppState>();
    try {
      final language = appState.language == 'ar' ? 'ar' : 'en';
      final assessment = await _apiService.generateAssessment(
        content: _extractedContent,
        fileName: _fileName!,
        language: language,
      );
      appState.setAssessment(assessment);
      appState.setSourceFileName(_fileName!);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AssessmentPage(t: widget.t, assessmentId: assessment.id)),
      );
    } catch (e) {
      setState(() {
        _error = e is ApiException ? e.message : widget.t.t('upload.errorGeneric');
      });
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Scaffold(
      appBar: AppHeader(t: t, currentStep: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.bgPaper,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.beigeBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.brandOrange, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('MINIDIZER · ${t.t('upload.stepLabel')}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.navy, letterSpacing: 0.6)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(t.t('upload.title'),
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.oliveDeep, height: 1.2)),
              const SizedBox(height: 8),
              Text(t.t('upload.subtitle'), style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.slate600)),
              const SizedBox(height: 20),
              if (_isGenerating)
                LoadingState(title: t.t('upload.generating'), subtitle: t.t('upload.generatingSubtitle'))
              else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.beigeBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(t.t('upload.dropzoneTitle'),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.oliveDeep)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(6)),
                            child: const Text('PDF · DOCX · TXT',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.navy)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(t.t('upload.dropzoneSubtitle'), style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                      const SizedBox(height: 14),
                      FileUploadZone(
                        pickedFileName: _fileName,
                        pickedFileSize: _fileSize,
                        onFilePicked: _onFilePicked,
                        onClear: _handleClear,
                        t: t,
                      ),
                      if (_isExtracting) ...[
                        const SizedBox(height: 12),
                        Text(
                          t.isRtl ? 'جارٍ استخراج النص من الملف…' : 'Extracting text from your file…',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.warning),
                        ),
                      ],
                      if (_fileName != null && _extractedContent.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.bgPaper,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.beigeBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.manage_search, size: 15, color: AppColors.navy),
                                  const SizedBox(width: 6),
                                  Text(t.t('upload.contentPreview'),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy)),
                                  const Spacer(),
                                  Text(
                                    '${_extractedContent.length} ${t.isRtl ? 'حرف' : 'characters'}',
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.slate400),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxHeight: 140),
                                child: SingleChildScrollView(
                                  child: Text(
                                    _extractedContent.length > 1200
                                        ? _extractedContent.substring(0, 1200)
                                        : _extractedContent,
                                    style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.slate600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.danger.withOpacity(0.2)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline, size: 16, color: AppColors.danger),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_error!, style: const TextStyle(fontSize: 12, color: Color(0xFF9B4035))),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      const Divider(height: 1, color: Color(0xFFEEE7DB)),
                      const SizedBox(height: 14),
                      Text(
                        t.isRtl
                            ? 'سيتم إنشاء الأسئلة اعتمادًا على النص المستخرج من ملفك.'
                            : 'Questions are generated from the text extracted from your file.',
                        style: const TextStyle(fontSize: 11, height: 1.4, color: AppColors.slate400),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: (_fileName != null && !_isExtracting && _extractedContent.isNotEmpty)
                              ? _handleGenerate
                              : null,
                          icon: const Icon(Icons.auto_awesome, size: 16),
                          label: Text(t.t('upload.generateButton')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _HowItWorksCard(t: t),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorksCard extends StatelessWidget {
  const _HowItWorksCard({required this.t});
  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    final isRtl = t.isRtl;
    final items = [
      (
        '01',
        isRtl ? 'ارفع المحتوى' : 'Upload material',
        isRtl ? 'استخرج النص من ملفك التعليمي.' : 'We extract readable text from your document.'
      ),
      (
        '02',
        isRtl ? 'أنشئ التقييم' : 'Generate assessment',
        isRtl ? 'حوّل المفاهيم إلى أسئلة مرتبطة بالمصدر.' : "Turn its concepts into source-based questions."
      ),
      (
        '03',
        isRtl ? 'افهم مستوى التعلّم' : 'Understand learning',
        isRtl ? 'اكتشف نقاط القوة والفجوات المعرفية.' : 'Reveal strengths and knowledge gaps.'
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.beigeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isRtl ? 'كيف تعمل المنصة' : 'How it works',
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFFFB477), letterSpacing: 1.2)),
          const SizedBox(height: 6),
          const Text('Analyze. Understand. Evolve.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3)),
          const SizedBox(height: 18),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(item.$1, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFFFB477))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(item.$3, style: TextStyle(fontSize: 11, height: 1.4, color: Colors.white.withOpacity(0.65))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x26FFFFFF)))),
            child: Text('MINIDIZER · AI-POWERED EDUCATIONAL ANALYZER',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500, color: Colors.white.withOpacity(0.55), letterSpacing: 0.6)),
          ),
        ],
      ),
    );
  }
}

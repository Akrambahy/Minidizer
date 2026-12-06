import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/app_header.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/state_placeholders.dart';
import 'analysis_page.dart';
import 'upload_page.dart';

/// Mirrors `client/src/pages/AssessmentPage.tsx`: step through each MCQ,
/// capture the chosen option plus a written explanation, then call
/// `POST /api/assessments/analyze` on submit.
class AssessmentPage extends StatefulWidget {
  const AssessmentPage({super.key, required this.t, required this.assessmentId});

  final AppLocalizations t;
  final String assessmentId;

  @override
  State<AssessmentPage> createState() => _AssessmentPageState();
}

class _AssessmentPageState extends State<AssessmentPage> {
  int _currentIndex = 0;
  bool _isSubmitting = false;
  String? _submitError;
  final _apiService = ApiService();
  final _explanationController = TextEditingController();

  @override
  void dispose() {
    _explanationController.dispose();
    super.dispose();
  }

  StudentAnswer? _answerFor(AppState appState, String questionId) {
    for (final a in appState.answers) {
      if (a.questionId == questionId) return a;
    }
    return null;
  }

  void _updateAnswer(AppState appState, String questionId, {String? selectedOptionId, String? explanation}) {
    final existing = _answerFor(appState, questionId) ?? StudentAnswer(questionId: questionId);
    final updated = existing.copyWith(selectedOptionId: selectedOptionId, explanation: explanation);
    final next = appState.answers.where((a) => a.questionId != questionId).toList()..add(updated);
    appState.setAnswers(next);
  }

  Future<void> _handleSubmit(Assessment assessment, AppState appState) async {
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      final result = await _apiService.analyzeAssessment(assessment: assessment, answers: appState.answers);
      appState.setAnalysis(result);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => AnalysisPage(t: widget.t, assessmentId: assessment.id)),
      );
    } catch (e) {
      setState(() {
        _submitError = widget.t.isRtl
            ? widget.t.t('assessment.analysisError')
            : (e is ApiException ? e.message : widget.t.t('assessment.analysisError'));
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final appState = context.watch<AppState>();
    final assessment = appState.assessment;

    if (assessment == null || assessment.id != widget.assessmentId) {
      return Scaffold(
        appBar: AppHeader(t: t, currentStep: 1),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: EmptyState(
              icon: Icons.quiz_outlined,
              title: t.t('assessment.noAssessmentTitle'),
              description: t.t('assessment.noAssessmentDesc'),
              actionLabel: t.t('assessment.goToUpload'),
              onAction: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => UploadPage(t: t)),
                (route) => false,
              ),
            ),
          ),
        ),
      );
    }

    if (_isSubmitting) {
      return Scaffold(
        appBar: AppHeader(t: t, currentStep: 1),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: LoadingState(title: t.t('assessment.analyzing'), subtitle: t.t('assessment.analyzingSubtitle')),
          ),
        ),
      );
    }

    final total = assessment.questions.length;
    final question = assessment.questions[_currentIndex];
    final currentAnswer = _answerFor(appState, question.id);
    final answeredCount = appState.answers.where((a) => a.selectedOptionId != null).length;
    final progressPct = total == 0 ? 0 : ((answeredCount / total) * 100).round();

    if (_explanationController.text != (currentAnswer?.explanation ?? '')) {
      _explanationController.value = TextEditingValue(
        text: currentAnswer?.explanation ?? '',
        selection: TextSelection.collapsed(offset: (currentAnswer?.explanation ?? '').length),
      );
    }

    return Scaffold(
      appBar: AppHeader(t: t, currentStep: 1),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.t('assessment.stepLabel'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.warning)),
              const SizedBox(height: 2),
              Text(assessment.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.navy)),
              const SizedBox(height: 2),
              Text(t.t('assessment.topicLabel', {'topic': question.topic}), style: const TextStyle(fontSize: 13, color: AppColors.slate400)),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(t.t('assessment.questionOf', {'current': _currentIndex + 1, 'total': total}),
                      style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                  Text(t.t('assessment.percentAnswered', {'percent': progressPct}),
                      style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressPct / 100,
                  minHeight: 8,
                  backgroundColor: AppColors.slate100,
                  valueColor: const AlwaysStoppedAnimation(AppColors.brandOrange),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DifficultyBadge(difficulty: question.difficulty, t: t),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(999)),
                          child: Text(question.topic, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.slate500)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(question.prompt, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.navy, height: 1.3)),
                    const SizedBox(height: 14),
                    for (final opt in question.options) ...[
                      _OptionButton(
                        text: opt.text,
                        selected: currentAnswer?.selectedOptionId == opt.id,
                        onTap: () => _updateAnswer(appState, question.id, selectedOptionId: opt.id),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 10),
                    Text(t.t('assessment.explainReasoning'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.slate500)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _explanationController,
                      onChanged: (value) => _updateAnswer(appState, question.id, explanation: value),
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13, color: AppColors.slate700),
                      decoration: InputDecoration(
                        hintText: t.t('assessment.explainPlaceholder'),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.slate200)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.brandOrange)),
                      ),
                    ),
                  ],
                ),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 14),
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
                      Expanded(child: Text(_submitError!, style: const TextStyle(fontSize: 13, color: AppColors.danger))),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _currentIndex == 0 ? null : () => setState(() => _currentIndex--),
                    icon: Icon(t.isRtl ? Icons.chevron_right : Icons.chevron_left, size: 18),
                    label: Text(t.t('assessment.previous')),
                    style: TextButton.styleFrom(foregroundColor: AppColors.slate500),
                  ),
                  if (_currentIndex < total - 1)
                    ElevatedButton(
                      onPressed: () => setState(() => _currentIndex++),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t.t('assessment.next')),
                          const SizedBox(width: 6),
                          Icon(t.isRtl ? Icons.chevron_left : Icons.chevron_right, size: 18),
                        ],
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: answeredCount < total ? null : () => _handleSubmit(assessment, appState),
                      child: Text(t.t('assessment.submit')),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({required this.text, required this.selected, required this.onTap});
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandOrange.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColors.brandOrange : AppColors.slate200),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.brandOrange : Colors.transparent,
                border: Border.all(color: selected ? AppColors.brandOrange : AppColors.slate300, width: 2),
              ),
              child: selected ? const Icon(Icons.check, size: 13, color: Colors.white) : null,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: AppColors.slate600))),
          ],
        ),
      ),
    );
  }
}

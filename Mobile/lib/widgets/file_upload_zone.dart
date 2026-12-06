import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Mirrors `client/src/components/FileUploadZone.tsx`. Mobile has no drag
/// target, so tapping opens the native file picker — the same browse
/// behavior the web dropzone falls back to on click.
class FileUploadZone extends StatelessWidget {
  const FileUploadZone({
    super.key,
    required this.pickedFileName,
    required this.pickedFileSize,
    required this.onFilePicked,
    required this.onClear,
    required this.t,
  });

  final String? pickedFileName;
  final int? pickedFileSize;
  final void Function(PlatformFile file) onFilePicked;
  final VoidCallback onClear;
  final AppLocalizations t;

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'txt'],
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      onFilePicked(result.files.single);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (pickedFileName != null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.brandOrange.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.description_outlined, size: 18, color: AppColors.brandOrange),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pickedFileName!,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.navy)),
                  Text(_formatSize(pickedFileSize ?? 0), style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                ],
              ),
            ),
            IconButton(
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 18, color: AppColors.slate400),
              tooltip: t.t('upload.removeFile'),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: _pick,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slate300, width: 2, style: BorderStyle.solid),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: AppColors.navy.withOpacity(0.05), shape: BoxShape.circle),
              child: const Icon(Icons.upload_rounded, size: 22, color: AppColors.navy),
            ),
            const SizedBox(height: 14),
            Text(t.t('upload.dropzoneTitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.navy)),
            const SizedBox(height: 4),
            Text(t.t('upload.dropzoneSubtitle'),
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.slate400)),
          ],
        ),
      ),
    );
  }
}

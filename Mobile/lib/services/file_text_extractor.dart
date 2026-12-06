import 'dart:convert';
import 'dart:typed_data';
import 'package:docx_to_text/docx_to_text.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

/// Extracts the actual text from supported files before calling the existing
/// API — a direct port of `client/src/services/fileTextExtractor.ts`. Only
/// embedded text is read (no OCR), exactly like the web client: a scanned,
/// image-only PDF will not yield usable text here either.
class FileTextExtractorException implements Exception {
  FileTextExtractorException(this.message);
  final String message;
  @override
  String toString() => message;
}

Future<String> extractTextFromFile({
  required String fileName,
  required Uint8List bytes,
}) async {
  final lowerName = fileName.toLowerCase();

  if (lowerName.endsWith('.txt')) {
    try {
      return utf8.decode(bytes).trim();
    } catch (_) {
      return latin1.decode(bytes).trim();
    }
  }

  if (lowerName.endsWith('.pdf')) {
    PdfDocument? document;
    try {
      document = PdfDocument(inputBytes: bytes);
      final text = PdfTextExtractor(document).extractText();
      return text.trim();
    } catch (e) {
      throw FileTextExtractorException('Could not read this PDF file.');
    } finally {
      document?.dispose();
    }
  }

  if (lowerName.endsWith('.docx')) {
    try {
      final text = docxToText(bytes, handleNumbering: true);
      return text.trim();
    } catch (e) {
      throw FileTextExtractorException('Could not read this DOCX file.');
    }
  }

  throw FileTextExtractorException('Unsupported file type. Please upload PDF, DOCX, or TXT.');
}

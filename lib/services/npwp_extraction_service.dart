import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';
import '../models/npwp_data_model.dart';

/// Service untuk OCR dan extraction data dari foto NPWP
class NpwpExtractionService {
  static final NpwpExtractionService _instance =
      NpwpExtractionService._internal();

  factory NpwpExtractionService() {
    return _instance;
  }

  NpwpExtractionService._internal();

  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Fast realtime detection from camera stream frame
  /// Returns true only if valid NPWP number (15 digits) is detected
  Future<bool> detectNpwpFromInputImage(InputImage inputImage) async {
    try {
      final recognizedText =
          await _textRecognizer.processImage(inputImage).timeout(
                const Duration(milliseconds: 1200),
                onTimeout: () => RecognizedText(blocks: [], text: ''),
              );

      if (recognizedText.blocks.isEmpty) {
        return false;
      }

      final allText = recognizedText.text;

      // Pattern untuk mendeteksi 15 digit (dengan atau tanpa separator)
      final RegExp npwpPattern = RegExp(
          r'\d{15}|\d{2}[.\s]?\d{3}[.\s]?\d{3}[.\s]?\d[\-.\s]?\d{3}[.\s]?\d{3}');

      // Cek apakah ada NPWP pattern di text
      if (npwpPattern.hasMatch(allText)) {
        return true;
      }

      // Cek setiap line untuk sequence 15 digit
      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          final digitsOnly = line.text.replaceAll(RegExp(r'[^\d]'), '');
          if (digitsOnly.length == 15) {
            return true;
          }
        }
      }

      return false;
    } catch (e) {
      debugPrint('Error detecting NPWP: $e');
      return false;
    }
  }

  /// Extract data dari foto NPWP
  Future<NpwpData> extractDataFromImage(File imageFile,
      {bool isRealtime = false, bool skipPreprocessing = false}) async {
    try {
      // Preprocess image untuk improve OCR accuracy (skip jika sudah diproses)
      final processedFile = skipPreprocessing
          ? imageFile
          : await _preprocessImageForOcr(imageFile, lightweight: isRealtime);

      // Perform OCR
      final inputImage = InputImage.fromFilePath(processedFile.path);
      final recognizedText =
          await _textRecognizer.processImage(inputImage).timeout(
                Duration(milliseconds: isRealtime ? 2500 : 8000),
                onTimeout: () => RecognizedText(blocks: [], text: ''),
              );

      // Clean up temporary file jika ada preprocessing
      if (!skipPreprocessing && processedFile.path != imageFile.path) {
        try {
          await processedFile.delete();
        } catch (_) {}
      }

      if (recognizedText.blocks.isEmpty) {
        return NpwpData();
      }

      // Extract NPWP number
      final npwp = _extractNpwp(recognizedText);

      return NpwpData(npwp: npwp);
    } catch (e) {
      debugPrint('Error extracting NPWP data: $e');
      return NpwpData();
    }
  }

  /// Preprocess image untuk improve OCR accuracy
  /// [lightweight] = true untuk real-time detection (fast), false untuk final capture (quality)
  Future<File> _preprocessImageForOcr(File imageFile,
      {bool lightweight = false}) async {
    try {
      final bytes = await imageFile.readAsBytes();
      var image = img.decodeImage(bytes);
      if (image == null) return imageFile;

      if (!lightweight) {
        // Resize untuk menghemat memori
        if (image.width > 1500) {
          image = img.copyResize(image,
              width: 1500, interpolation: img.Interpolation.cubic);
        }
      } else {
        if (image.width > 1000) {
          image = img.copyResize(image,
              width: 1000, interpolation: img.Interpolation.linear);
        }
      }

      final processedBytes = Uint8List.fromList(
        img.encodeJpg(image, quality: 95),
      );
      final tempDir = Directory.systemTemp;
      final tempFile = File(
        '${tempDir.path}/npwp_${lightweight ? "quick" : "hq"}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(processedBytes);
      return tempFile;
    } catch (e) {
      debugPrint('Error preprocessing image: $e');
      return imageFile;
    }
  }

  /// Extract NPWP number dari recognized text
  /// NPWP format: 15 digit, bisa dengan atau tanpa separator (XX.XXX.XXX.X-XXX.XXX atau XXXXXXXXXXXXXXX)
  String? _extractNpwp(RecognizedText recognizedText) {
    final allText = recognizedText.text;

    // Pattern 1: NPWP dengan format lengkap (XX.XXX.XXX.X-XXX.XXX)
    final RegExp npwpWithSeparatorPattern = RegExp(
      r'\d{2}[.\s]?\d{3}[.\s]?\d{3}[.\s]?\d[\-.\s]?\d{3}[.\s]?\d{3}',
    );

    // Pattern 2: NPWP 15 digit berurutan
    final RegExp npwpPlainPattern = RegExp(r'\d{15}');

    // Cari dengan pattern lengkap dulu
    final matchWithSeparator = npwpWithSeparatorPattern.firstMatch(allText);
    if (matchWithSeparator != null) {
      String npwpRaw = matchWithSeparator.group(0)!;
      // Bersihkan dan format ulang
      String cleanedNpwp = npwpRaw.replaceAll(RegExp(r'[^\d]'), '');
      if (cleanedNpwp.length == 15) {
        // Format: XX.XXX.XXX.X-XXX.XXX
        return '${cleanedNpwp.substring(0, 2)}.${cleanedNpwp.substring(2, 5)}.${cleanedNpwp.substring(5, 8)}.${cleanedNpwp.substring(8, 9)}-${cleanedNpwp.substring(9, 12)}.${cleanedNpwp.substring(12, 15)}';
      }
    }

    // Cari 15 digit berurutan
    final matchPlain = npwpPlainPattern.firstMatch(allText);
    if (matchPlain != null) {
      String cleanedNpwp = matchPlain.group(0)!;
      // Format: XX.XXX.XXX.X-XXX.XXX
      return '${cleanedNpwp.substring(0, 2)}.${cleanedNpwp.substring(2, 5)}.${cleanedNpwp.substring(5, 8)}.${cleanedNpwp.substring(8, 9)}-${cleanedNpwp.substring(9, 12)}.${cleanedNpwp.substring(12, 15)}';
    }

    // Jika tidak ditemukan pattern lengkap, coba cari di tiap line
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final lineText = line.text;

        // Cek apakah ada sequence angka yang panjang (minimal 15 digit setelah dibersihkan)
        final digitsOnly = lineText.replaceAll(RegExp(r'[^\d]'), '');
        if (digitsOnly.length == 15) {
          // Format: XX.XXX.XXX.X-XXX.XXX
          return '${digitsOnly.substring(0, 2)}.${digitsOnly.substring(2, 5)}.${digitsOnly.substring(5, 8)}.${digitsOnly.substring(8, 9)}-${digitsOnly.substring(9, 12)}.${digitsOnly.substring(12, 15)}';
        }
      }
    }

    return null;
  }

  /// Cleanup resources
  void dispose() {
    _textRecognizer.close();
  }
}

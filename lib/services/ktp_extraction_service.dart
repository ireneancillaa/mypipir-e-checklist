import 'dart:io';
import 'dart:ui';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';
import '../models/ktp_data_model.dart';

/// Service untuk OCR dan extraction data dari foto KTP
class KtpExtractionService {
  static final KtpExtractionService _instance =
      KtpExtractionService._internal();

  factory KtpExtractionService() {
    return _instance;
  }

  KtpExtractionService._internal();

  final TextRecognizer _textRecognizer = TextRecognizer();

  // Common KTP field labels
  static const List<String> _commonKtpLabels = [
    'NIK',
    'NAMA',
    'TEMPAT',
    'TANGGAL',
    'LAHIR',
    'JENIS',
    'KELAMIN',
    'ALAMAT',
    'RT/RW',
    'RTRW',
    'KEL',
    'DESA',
    'KEC',
    'KECAMATAN',
  ];

  static const List<String> _genderValues = ['LAKI', 'PEREMPUAN'];
  static const List<String> _nikLabelAliases = ['NIK', 'N1K', 'MIK', 'HIK'];
  static const List<String> _namaLabelAliases = [
    'NAMA',
    'NAMA LENGKAP',
    'N4MA',
    'AAMA',
    'HAMA'
  ];
  static const List<String> _birthLabelAliases = [
    'TEMPAT/TGL LAHIR',
    'TEMPAT TGL LAHIR',
    'TEMPAT LAHIR',
    'TGL LAHIR',
    'TEMPAT/TANGGAL LAHIR',
    'GLAHIR',
    'LAHIR'
  ];
  static const List<String> _alamatLabelAliases = ['ALAMAT', 'ALAM4T'];

  bool _isRightLabel(Rect labelCoordinate, Rect valueCoordinate) {
    return labelCoordinate.center.dy <= valueCoordinate.bottom &&
        labelCoordinate.center.dy >= valueCoordinate.top &&
        labelCoordinate.center.dx <= valueCoordinate.right &&
        labelCoordinate.center.dx <= valueCoordinate.left;
  }

  /// Mengekstraksi seluruh `TextElement` ke dalam list datar agar mudah diiterasi
  List<TextElement> _extractAllElements(RecognizedText recognizedText) {
    final elements = <TextElement>[];
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        elements.addAll(line.elements);
      }
    }
    return elements;
  }

  /// Fast realtime detection from camera stream frame
  /// Returns true only if both "NIK" label AND valid NIK number are detected
  Future<bool> detectNikFromInputImage(InputImage inputImage) async {
    try {
      final recognizedText =
          await _textRecognizer.processImage(inputImage).timeout(
                const Duration(milliseconds: 1200),
                onTimeout: () => RecognizedText(blocks: [], text: ''),
              );

      if (recognizedText.blocks.isEmpty) {
        return false;
      }

      // Check if "NIK" label exists in recognized text (required for valid KTP)
      final textUpperCase = recognizedText.text.toUpperCase();
      bool hasNikLabel = _nikLabelAliases
          .any((alias) => textUpperCase.contains(alias.toUpperCase()));

      if (!hasNikLabel) {
        return false; // No "NIK" label found - not a real KTP
      }

      final elements = _extractAllElements(recognizedText);
      final lines = _extractLines(recognizedText);
      final nik = _extractNik(lines, elements);
      return nik?.isNotEmpty ?? false;
    } catch (e) {
      debugPrint('Error detecting NIK from stream frame: $e');
      return false;
    }
  }

  /// Check if "NIK" label is present in image (used for gallery upload validation)
  Future<bool> hasNikLabelInImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFilePath(imageFile.path);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      if (recognizedText.blocks.isEmpty) {
        return false;
      }

      final textUpperCase = recognizedText.text.toUpperCase();
      bool hasNikLabel = _nikLabelAliases
          .any((alias) => textUpperCase.contains(alias.toUpperCase()));

      return hasNikLabel;
    } catch (e) {
      debugPrint('Error checking NIK label: $e');
      return false;
    }
  }

  /// Extract data dari foto KTP
  Future<KtpData> extractDataFromImage(File imageFile,
      {bool isRealtime = false,
      bool skipPreprocessing = false,
      bool fastDetection = false}) async {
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
        return KtpData();
      }

      // Extract geometric elements map for new extraction method
      final elements = _extractAllElements(recognizedText);

      // Extract lines -> Disable includeFullText so we don't get duplicate unmerged text blocks at the bottom
      final lines = _extractLines(recognizedText, includeFullText: false);

      debugPrint('DEBUG: Extracted ${lines.length} lines from OCR');
      debugPrint('DEBUG: Extracted ${elements.length} layout elements from OCR');

      // FAST mode untuk frame detection: cukup cari NIK saja
      if (fastDetection) {
        final nik = _extractNik(lines, elements);
        return KtpData(nik: nik);
      }

      // Strict line-by-line extraction (sesuai permintaan)
      final birthInfo = _extractBirthInfo(lines, elements);
      final jenisKelamin = _extractJenisKelamin(lines, elements);
      final nik = _extractNik(
        lines,
        elements,
        tanggalLahir: birthInfo['tanggalLahir'],
        jenisKelamin: jenisKelamin,
      );
      final nama = _extractNama(lines, elements);
      final alamat = _extractAlamat(lines, elements);
      final tempatLahir = birthInfo['tempatLahir'] ?? '';
      final tanggalLahir = birthInfo['tanggalLahir'] ?? '';

      return KtpData(
        nik: nik,
        nama: nama,
        tempatLahir: tempatLahir,
        tanggalLahir: tanggalLahir,
        jenisKelamin: jenisKelamin,
        alamat: alamat,
      );
    } catch (e) {
      debugPrint('Error extracting KTP data: $e');
      return KtpData();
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
        // Hanya melakukan resizing untuk menghemat memori.
        // Google ML Kit Text Recognition v2 lebih akurat menggunakan raw colored pixel
        // daripada image yang dimanipulasi contrast/grayscale manual.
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
        '${tempDir.path}/ktp_${lightweight ? "quick" : "hq"}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(processedBytes);
      return tempFile;
    } catch (e) {
      debugPrint('Error preprocessing image: $e');
      return imageFile;
    }
  }

  /// Cluster blocks visually by Y coordinate to handle skewed KTPs, then merge horizontal text
  List<String> _extractLines(
    RecognizedText recognizedText, {
    bool includeFullText = false,
  }) {
    final items = <({String text, int x, int y, int height})>[];

    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final cleanedText = _normalizeLineForParsing(_cleanText(line.text));
        if (cleanedText.isEmpty) continue;
        final box = line.boundingBox;
        items.add((
          text: cleanedText,
          x: box.left.toInt(),
          y: box.top.toInt(),
          height: box.height.toInt()
        ));
      }
    }

    if (items.isEmpty) return [];

    final heights = items.map((e) => e.height).toList()..sort();
    final medianHeight = heights[heights.length ~/ 2];
    // Dynamic tolerance based on font size to align horizontal texts together
    final yTolerance = (medianHeight * 0.6).clamp(10, 30).toInt();

    items.sort((a, b) => a.y.compareTo(b.y));

    final clusteredLines = <List<({String text, int x, int y, int height})>>[];
    for (final item in items) {
      bool addedToCluster = false;
      for (final cluster in clusteredLines) {
        final clusterY =
            cluster.map((e) => e.y).reduce((a, b) => a + b) / cluster.length;
        if ((item.y - clusterY).abs() <= yTolerance) {
          cluster.add(item);
          addedToCluster = true;
          break;
        }
      }
      if (!addedToCluster) {
        clusteredLines.add([item]);
      }
    }

    final lines = <String>[];
    for (final cluster in clusteredLines) {
      cluster.sort((a, b) => a.x.compareTo(b.x));
      lines.add(cluster.map((e) => e.text).join(' '));
    }

    if (includeFullText && recognizedText.text.isNotEmpty) {
      final textLines = recognizedText.text
          .split(RegExp(r'\r?\n'))
          .map((line) => _normalizeLineForParsing(_cleanText(line)))
          .where((line) => line.isNotEmpty);
      for (final line in textLines) {
        if (!lines.contains(line)) {
          // Hanya tambahkan jika tidak ada substring match untuk mencegah duplikasi sebagian
          if (!lines.any((l) => l.contains(line) || line.contains(l))) {
            lines.add(line);
          }
        }
      }
    }

    return lines;
  }

  /// Clean text (remove extra spaces)
  String _cleanText(String text) {
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Extract NIK with rule: 6 depan + (tanggal lahir 6 digit) + 4 belakang
  String? _extractNik(
    List<String> lines,
    List<TextElement> elements, {
    String? tanggalLahir,
    String? jenisKelamin,
  }) {
    final candidate = _extractNikCandidate(lines, elements);
    if (candidate == null || candidate.length < 10) {
      return null;
    }

    // Clean the candidate aggressively - handle any remaining non-digits
    String cleaned = candidate.replaceAll(RegExp(r'[^0-9]'), '');

    // Validate first 6 digits (area code) - should not have all zeros or invalid patterns
    if (cleaned.length >= 6) {
      final first6 = cleaned.substring(0, 6);
      // Check if first 6 digits look valid (not all zeros, not all same digit)
      if (first6 == '000000' || RegExp(r'^(\d)\1{5}$').hasMatch(first6)) {
        // Try to find alternative NIK in the text if the current one seems invalid
        debugPrint(
            'DEBUG: First 6 digits of NIK look invalid: $first6, searching for alternative');
      }
    }

    // Selalu usahakan merangkai ulang bagian tengah dengan info tanggal lahir yang valid.
    // Jika digit kurang dari 16, kita asumsikan 6 digit pertama adalah KODE WILAYAH,
    // dan 4 digit terakhir adalah KODE URUT.
    // Ini jauh menebantu user daripada membiarkan NIK terpotong 12 digit.
    final prefix =
        cleaned.substring(0, 6 < cleaned.length ? 6 : cleaned.length);
    final suffix =
        cleaned.length >= 10 ? cleaned.substring(cleaned.length - 4) : '';

    final middle = _buildNikMiddleFromBirthData(tanggalLahir, jenisKelamin);
    final canReconstructFromCandidate = cleaned.length >= 15;
    if (middle != null &&
        prefix.length == 6 &&
        suffix.length == 4 &&
        canReconstructFromCandidate) {
      final reconstructed = '$prefix$middle$suffix';
      debugPrint(
          'DEBUG: Reconstructed NIK: $reconstructed (prefix: $prefix, middle: $middle, suffix: $suffix)');
      return reconstructed;
    }

    final result =
        cleaned.substring(0, cleaned.length > 16 ? 16 : cleaned.length);
    debugPrint('DEBUG: Extracted NIK candidate: $result (length: ${result.length})');
    return result;
  }

  String? _extractNikCandidate(List<String> lines, List<TextElement> elements) {
    // PRIORITY 1: Cari digit asli dulu (seperti strategi extract date)
    // Ini mencegah false positive dari konversi huruf ke angka yang terlalu agresif

    // 1a. Coba cari menggunakan koordinat element dengan digit asli
    String? nikVal = _extractValueFromElements(elements, _nikLabelAliases);
    if (nikVal != null && nikVal.isNotEmpty) {
      debugPrint('DEBUG NIK: Found NIK value from elements: "$nikVal"');

      // First try: extract pure digits only (no letter conversion)
      String pureDigits = nikVal.replaceAll(RegExp(r'[^0-9]'), '');
      if (pureDigits.length >= 15 && pureDigits.length <= 17) {
        debugPrint('DEBUG NIK: ✓ Strategy 1A-Pure Digits succeeded: $pureDigits');
        return pureDigits.substring(
            0, pureDigits.length > 16 ? 16 : pureDigits.length);
      }

      // Second try: minimal OCR correction (only common mistakes: O→0, I/l→1)
      String minimalCorrected = _toDigitTextMinimal(nikVal);
      String digits = minimalCorrected.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length >= 15 && digits.length <= 17) {
        return digits.substring(0, digits.length > 16 ? 16 : digits.length);
      }

      // Third try: handle spaces (e.g., "3201 0123 456789 0001")
      String withSpaces = minimalCorrected.replaceAll(RegExp(r'[^0-9\s]'), '');
      String spaceRemoved = withSpaces.replaceAll(RegExp(r'\s+'), '');
      if (spaceRemoved.length >= 15 && spaceRemoved.length <= 17) {
        return spaceRemoved.substring(
            0, spaceRemoved.length > 16 ? 16 : spaceRemoved.length);
      }

      // Last resort for this section: aggressive conversion
      String aggressiveDigits =
          _toDigitText(nikVal).replaceAll(RegExp(r'[^0-9]'), '');
      if (aggressiveDigits.length >= 15) {
        return aggressiveDigits;
      }
    }

    // 1b. Line-by-line extraction with same priority strategy
    int? nikLineIndex;
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (!_lineContainsAnyAlias(line, _nikLabelAliases)) continue;
      nikLineIndex = i;

      final sameLine = _extractValueAfterLabel([line], _nikLabelAliases);
      if (sameLine != null && sameLine.isNotEmpty) {
        debugPrint('DEBUG NIK: Found NIK on same line: "$sameLine"');

        // Priority 1: Pure digits
        String pureDigits = sameLine.replaceAll(RegExp(r'[^0-9]'), '');
        debugPrint('DEBUG NIK: ✓ Strategy 2A-Same Line Pure Digits: $pureDigits');
        if (pureDigits.length >= 15 && pureDigits.length <= 17) {
          return pureDigits.substring(
              0, pureDigits.length > 16 ? 16 : pureDigits.length);
        }

        // Priority 2: Minimal correction
        String minimalDigits =
            _toDigitTextMinimal(sameLine).replaceAll(RegExp(r'[^0-9]'), '');
        if (minimalDigits.length >= 15 && minimalDigits.length <= 17) {
          return minimalDigits.substring(
              0, minimalDigits.length > 16 ? 16 : minimalDigits.length);
        }

        // Priority 3: Aggressive conversion
        String processed = _toDigitText(sameLine);
        String withSpaces = processed.replaceAll(RegExp(r'[^0-9\s]'), '');
        String digits = withSpaces.replaceAll(RegExp(r'\s+'), '');
        if (digits.length >= 15) {
          return digits;
        }
      }

      if (i + 1 < lines.length) {
        final nextLine = lines[i + 1];

        // Priority 1: Pure digits from next line
        String pureDigits = nextLine.replaceAll(RegExp(r'[^0-9]'), '');
        if (pureDigits.length >= 15 && pureDigits.length <= 17) {
          return pureDigits.substring(
              0, pureDigits.length > 16 ? 16 : pureDigits.length);
        }

        // Priority 2: Minimal correction
        String minimalDigits =
            _toDigitTextMinimal(nextLine).replaceAll(RegExp(r'[^0-9]'), '');
        if (minimalDigits.length >= 15 && minimalDigits.length <= 17) {
          return minimalDigits.substring(
              0, minimalDigits.length > 16 ? 16 : minimalDigits.length);
        }

        // Priority 3: Aggressive
        String processed = _toDigitText(nextLine);
        String withSpaces = processed.replaceAll(RegExp(r'[^0-9\s]'), '');
        String digits = withSpaces.replaceAll(RegExp(r'\s+'), '');
        if (digits.length >= 15) {
          return digits;
        }

        // Try concatenating current line remainder + next line for split NIKs
        if (sameLine != null && sameLine.isNotEmpty) {
          String combined = '$sameLine $nextLine';
          // Try pure digits first
          String pureDigits = combined.replaceAll(RegExp(r'[^0-9]'), '');
          if (pureDigits.length >= 15 && pureDigits.length <= 17) {
            return pureDigits.substring(
                0, pureDigits.length > 16 ? 16 : pureDigits.length);
          }
          // Then minimal correction
          String minimalDigits =
              _toDigitTextMinimal(combined).replaceAll(RegExp(r'[^0-9]'), '');
          if (minimalDigits.length >= 15 && minimalDigits.length <= 17) {
            return minimalDigits.substring(
                0, minimalDigits.length > 16 ? 16 : minimalDigits.length);
          }
          // Last resort: aggressive
          String combinedDigits =
              _toDigitText(combined).replaceAll(RegExp(r'[^0-9]'), '');
          if (combinedDigits.length >= 15) {
            return combinedDigits;
          }
        }
      }
    }

    // Advanced Fallback: Sequence of 15-16 digits anywhere
    final fullText = lines.join(' ');

    // Try pure digits first
    String pureDigits = fullText.replaceAll(RegExp(r'[^0-9\s]'), '');
    for (final word in pureDigits.split(RegExp(r'\s+'))) {
      if (word.length >= 15 && word.length <= 17) {
        return word.substring(0, word.length > 16 ? 16 : word.length);
      }
    }

    // Then minimal correction
    String minimalText =
        _toDigitTextMinimal(fullText).replaceAll(RegExp(r'[^0-9\s]'), '');
    for (final word in minimalText.split(RegExp(r'\s+'))) {
      if (word.length >= 15 && word.length <= 17) {
        return word.substring(0, word.length > 16 ? 16 : word.length);
      }
    }

    // Finally aggressive conversion
    final cleanDigits =
        _toDigitText(fullText).replaceAll(RegExp(r'[^0-9\s]'), '');
    for (final word in cleanDigits.split(RegExp(r'\s+'))) {
      if (word.length >= 15 && word.length <= 17) {
        String digits = word.substring(0, word.length > 16 ? 16 : word.length);
        return digits;
      }
    }

    // Fallback: search loosely for ~16 digits within lines near NIK
    final searchLimit = nikLineIndex != null ? (nikLineIndex + 3) : 10;
    for (var i = 0; i < lines.length && i < searchLimit; i++) {
      // Pure digits first
      String pureDigits = lines[i].replaceAll(RegExp(r'[^0-9]'), '');
      if (pureDigits.length >= 15 && pureDigits.length <= 17) {
        return pureDigits.substring(
            0, pureDigits.length > 16 ? 16 : pureDigits.length);
      }

      // Minimal correction
      String minimalDigits =
          _toDigitTextMinimal(lines[i]).replaceAll(RegExp(r'[^0-9]'), '');
      if (minimalDigits.length >= 15 && minimalDigits.length <= 17) {
        return minimalDigits.substring(
            0, minimalDigits.length > 16 ? 16 : minimalDigits.length);
      }

      // Aggressive conversion
      String processed = _toDigitText(lines[i]);
      String digits = processed.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length >= 15) {
        digits = digits.length > 16 ? digits.substring(0, 16) : digits;
        return digits;
      }

      // Also try merging adjacent short sequences (e.g., "3201 234567890123")
      String withSpaces = processed.replaceAll(RegExp(r'[^0-9\s]'), '');
      List<String> parts = withSpaces.split(RegExp(r'\s+'));
      for (int j = 0; j < parts.length - 1; j++) {
        String merged = parts.sublist(j).join('');
        if (merged.length >= 15 && merged.length <= 18) {
          return merged.substring(0, merged.length > 16 ? 16 : merged.length);
        }
      }
    }
    return null;
  }

  String? _buildNikMiddleFromBirthData(
      String? tanggalLahir, String? jenisKelamin) {
    if (tanggalLahir == null || tanggalLahir.isEmpty) return null;

    final match = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(tanggalLahir);
    if (match == null) return null;

    var day = int.tryParse(match.group(1)!);
    final month = match.group(2)!;
    final year = match.group(3)!.substring(2);
    if (day == null) return null;

    if ((jenisKelamin ?? '').toUpperCase().contains('PEREMPUAN')) {
      day += 40;
    }

    final dayStr = day.toString().padLeft(2, '0');
    return '$dayStr$month$year';
  }

  /// Extract Nama Lengkap
  String? _extractNama(List<String> lines, List<TextElement> elements) {
    // 1. Coba cari nama menggunakan koordinat (paling akurat untuk KTP dengan layout berantakan)
    final elementValue = _extractValueFromElements(elements, _namaLabelAliases);
    if (elementValue != null && elementValue.isNotEmpty) {
      final cleaned = _cleanNameText(elementValue);
      if (cleaned.isNotEmpty) return cleaned;
    }

    // 2. Strict line-by-line: hanya ambil dari line berlabel NAMA
    int? namaLine;
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (!_lineContainsAnyAlias(line, _namaLabelAliases)) continue;
      namaLine = i;

      final sameLine = _extractValueAfterLabel([line], _namaLabelAliases);
      if (sameLine != null && sameLine.isNotEmpty) {
        final cleaned = _cleanNameText(sameLine);
        if (cleaned.isNotEmpty) return cleaned;
      }

      if (i + 1 < lines.length) {
        final nextLine = _cleanNameText(lines[i + 1]);
        if (nextLine.isNotEmpty && !_containsAnyLabel(nextLine)) {
          return nextLine;
        }
      }
    }

    // 3. Fallback terbatas: jika label NAMA miss, ambil line setelah NIK
    if (namaLine == null) {
      for (var i = 0; i < lines.length - 1; i++) {
        if (_lineContainsAnyAlias(lines[i], _nikLabelAliases)) {
          final candidate = _cleanNameText(lines[i + 1]);
          if (candidate.isNotEmpty && !_containsAnyLabel(candidate)) {
            return candidate;
          }
        }
      }
    }
    return null;
  }

  /// Extract Tempat dan Tanggal Lahir
  Map<String, String> _extractBirthInfo(
      List<String> lines, List<TextElement> elements) {
    String? tempatLahir;
    String? tanggalLahir;

    // 1. Coba cari menggunakan koordinat element terlebih dahulu
    String? source = _extractValueFromElements(elements, _birthLabelAliases);

    // 2. Jika gagal, gunakan strict line-by-line regex
    if (source == null || source.isEmpty) {
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final isBirthLineLabel =
            _lineContainsAnyAlias(line, _birthLabelAliases);
        if (!isBirthLineLabel && !line.toUpperCase().contains('AHIR')) continue;

        source = _extractValueAfterLabel(
          [line],
          _birthLabelAliases,
        );

        // Khusus untuk Tempat/Tgl Lahir, jika gagal pakai strict regex, ambil dari string aslinya dengan membuang label
        if (source == null || source.isEmpty) {
          final upperLine = line.toUpperCase();
          final idx = upperLine.indexOf('AHIR');
          if (idx != -1) {
            source = line
                .substring(idx + 4)
                .replaceFirst(RegExp(r'^[^A-Za-z0-9]+'), '')
                .trim();
          }
        }
        if (source != null && source.isNotEmpty) break;
      }
    }

    if (source == null || source.isEmpty) {
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final isBirthLineLabel =
            _lineContainsAnyAlias(line, _birthLabelAliases);
        if (isBirthLineLabel || line.toUpperCase().contains('AHIR')) {
          if (i + 1 < lines.length) {
            source = lines[i + 1];
            break;
          }
        }
      }
    }

    if (source != null && source.isNotEmpty) {
      tanggalLahir = _extractDate(source) ?? '';
      tempatLahir = _extractPlaceName(source);
    }

    // Fallback terbatas: cari line yang punya format tanggal + teks tempat
    if ((tempatLahir == null || tempatLahir.isEmpty) &&
        (tanggalLahir == null || tanggalLahir.isEmpty)) {
      for (final line in lines.take(20)) {
        final date = _extractDate(line);
        if (date == null) continue;
        final place = _extractPlaceName(line);
        if (place.isNotEmpty) {
          tanggalLahir = date;
          tempatLahir = place;
          break;
        }
      }
    }

    return {
      'tempatLahir': tempatLahir ?? '',
      'tanggalLahir': tanggalLahir ?? '',
    };
  }

  /// Extract date dalam format DD-MM-YYYY
  String? _extractDate(String text) {
    final stdRegex = RegExp(r'(\d{1,2})[-/.\s](\d{1,2})[-/.\s](\d{4})');
    final stdMatch = stdRegex.firstMatch(text);

    if (stdMatch != null) {
      final day = stdMatch.group(1)!.padLeft(2, '0');
      final month = stdMatch.group(2)!.padLeft(2, '0');
      final year = stdMatch.group(3)!;
      return '$day-$month-$year';
    }

    // Aggressive date extraction from messy OCR ("18 012006" -> "18-01-2006")
    // DON'T use _toDigitText here as it converts letters to numbers which breaks date parsing
    final cleanStr = text
        .replaceAll(RegExp(r'[^0-9]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Coba extract sequence angka 8 digit (DDMMYYYY) berurutan
    final continuousRegex = RegExp(r'\b(\d{2})(\d{2})(\d{4})\b');
    final contMatch =
        continuousRegex.firstMatch(text.replaceAll(RegExp(r'[^0-9]'), ''));
    if (contMatch != null) {
      return '${contMatch.group(1)}-${contMatch.group(2)}-${contMatch.group(3)}';
    }

    final fuzzyRegex = RegExp(r'\b(\d{1,2})\s*(\d{1,2})\s*(\d{4})\b');
    final fuzzyMatch = fuzzyRegex.firstMatch(cleanStr);

    if (fuzzyMatch != null) {
      final d = fuzzyMatch.group(1)!.padLeft(2, '0');
      final m = fuzzyMatch.group(2)!.padLeft(2, '0');
      return '$d-$m-${fuzzyMatch.group(3)}';
    }

    return null;
  }

  /// Extract place name dari line
  String _extractPlaceName(String line) {
    final dateMatch =
        RegExp(r'(\d{1,2})[-/.\s](\d{1,2})[-/.\s](\d{4})').firstMatch(line);
    var text = line;

    // Remove all label variations (dengan atau tanpa colon, titik, spasi)
    text = text.replaceAll(
      RegExp(r'TEMPAT\s*/?\s*T[6G]?L\s*LAHIR\s*[:.]?\s*', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'TEMPAT\s*LAHIR\s*[:.]?\s*', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'T[6G]?L\s*LAHIR\s*[:.]?\s*', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'LAHIR\s*[:.]?\s*', caseSensitive: false),
      '',
    );
    text = text.replaceAll(
      RegExp(r'TEMPAT\s*[:.]?\s*', caseSensitive: false),
      '',
    );

    // Remove tanggal
    if (dateMatch != null) {
      text = text.replaceFirst(dateMatch.group(0)!, '');
    }

    // Jika ada koma, ambil bagian sebelum koma (biasanya nama tempat)
    if (text.contains(',')) {
      final left = text.split(',').first.trim();
      if (left.isNotEmpty) {
        return _cleanPlaceName(left);
      }
    }

    return _cleanPlaceName(text);
  }

  /// Extract Jenis Kelamin
  String? _extractJenisKelamin(List<String> lines, List<TextElement> elements) {
    // 1. Koordinat Element
    String? source = _extractValueFromElements(elements, ['JENIS', 'KELAMIN']);
    if (source != null && source.isNotEmpty) {
      final normalized = _normalizeForLabel(source);
      for (final gender in _genderValues) {
        if (normalized.contains(gender)) {
          return gender == 'LAKI' ? 'LAKI-LAKI' : 'PEREMPUAN';
        }
      }
    }

    // 2. Fallback line regex
    for (final line in lines) {
      final normalized = _normalizeForLabel(line);
      for (final gender in _genderValues) {
        if (normalized.contains(gender)) {
          return gender == 'LAKI' ? 'LAKI-LAKI' : 'PEREMPUAN';
        }
      }
    }
    return null;
  }

  /// Extract Alamat
  String? _extractAlamat(List<String> lines, List<TextElement> elements) {
    // 1. Coba cari menggunakan koordinat element terlebih dahulu
    String? alamatVal =
        _extractValueFromElements(elements, _alamatLabelAliases);
    if (alamatVal != null && alamatVal.isNotEmpty) {
      final cleaned = _normalizeAddressText(alamatVal);
      if (cleaned.isNotEmpty) return cleaned;
    }

    // 2. Strict line-by-line: hanya ambil dari label ALAMAT (line sama / next line)
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (!_lineContainsAnyAlias(line, _alamatLabelAliases)) continue;

      final sameLine = _extractValueAfterLabel([line], _alamatLabelAliases);
      if (sameLine != null && sameLine.isNotEmpty) {
        final cleaned = _normalizeAddressText(sameLine);
        if (cleaned.isNotEmpty) return cleaned;
      }

      if (i + 1 < lines.length) {
        final nextLine = _normalizeAddressText(lines[i + 1]);
        if (nextLine.isNotEmpty && !_containsAnyLabel(nextLine)) {
          return nextLine;
        }
      }
      break;
    }

    // Fallback terbatas: cari line alamat yang mengandung JL/JALAN/NO/RT-RW
    for (var i = 0; i < lines.length; i++) {
      final line = _normalizeAddressText(lines[i]);
      final upper = line.toUpperCase();
      final looksAddress = upper.contains('JL') ||
          upper.contains('JALAN') ||
          upper.contains(' NO ') ||
          RegExp(r'\b\d{1,3}/\d{1,3}\b').hasMatch(line);
      if (looksAddress && !_containsAnyLabel(line)) {
        return line;
      }
    }

    return null;
  }

  bool _lineContainsAnyAlias(String line, List<String> aliases) {
    for (final alias in aliases) {
      if (_lineStartsWithAlias(line, alias)) {
        return true;
      }
    }
    return false;
  }

  bool _lineStartsWithAlias(String line, String alias) {
    final trimmed = line.trimLeft();
    final escapedAlias = RegExp.escape(alias);
    final startPattern = RegExp(
      '^$escapedAlias' r'(?:\s*[:;=\-]|\s|$)',
      caseSensitive: false,
    );
    if (startPattern.hasMatch(trimmed)) return true;

    final lineNorm = _normalizeForLabel(trimmed);
    final aliasNorm = _normalizeForLabel(alias);
    return lineNorm.startsWith(aliasNorm);
  }

  /// Mengekstraksi nilai teks yang terletak di sebelah KANAN label secara koordinat
  String? _extractValueFromElements(
    List<TextElement> elements,
    List<String> labels,
  ) {
    if (elements.isEmpty) return null;

    // 1. Cari kotak label terlebih dahulu
    TextElement? labelElement;
    for (final element in elements) {
      final upperText = element.text.toUpperCase();
      final normalizedText = _normalizeForLabel(element.text);

      for (final label in labels) {
        final upperLabel = label.toUpperCase();
        final normalizedLabel = _normalizeForLabel(label);

        if (upperText.contains(upperLabel) ||
            normalizedText.contains(normalizedLabel)) {
          labelElement = element;
          break;
        }
      }
      if (labelElement != null) break;
    }

    if (labelElement == null) return null;

    // 2. Kumpulkan semua kotak teks yang berada di barisan horizontal yang sama dan di sebelah kanan label
    final valueElements = <TextElement>[];
    for (final element in elements) {
      if (element == labelElement) continue;

      if (_isRightLabel(labelElement.boundingBox, element.boundingBox)) {
        valueElements.add(element);
      }
    }

    if (valueElements.isEmpty) return null;

    // 3. Urutkan berdasarkan koordinat X dari terkecil (paling kiri) ke terbesar (kanan)
    valueElements
        .sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));

    // 4. Gabungkan tulisan dari kotak-kotak tersebut
    // Special handling for NIK: preserve spaces to handle split digits better
    final isNikLabel =
        labels.any((l) => l.toUpperCase() == 'NIK' || l.toUpperCase() == 'N1K');
    String combinedText;
    if (isNikLabel) {
      // For NIK, join with single space to help identify digit groups
      combinedText = valueElements.map((e) => e.text.trim()).join(' ');
    } else {
      combinedText = valueElements.map((e) => e.text).join(' ');
    }

    // Terapkan regex pembersihan label biasa jika kebetulan kotak label terbaca terpisah tapi masuk range
    final cleaned = _trimAtNextLabel(
      _cleanText(combinedText.replaceAll(RegExp(r'^[:;=\\-\\s]+'), '')),
    );

    return cleaned.isNotEmpty ? cleaned : null;
  }

  String? _extractValueAfterLabel(
    List<String> lines,
    List<String> labels, {
    bool allowNextLine = false,
  }) {
    for (var index = 0; index < lines.length; index++) {
      final originalLine = lines[index];
      final upperLine = originalLine.toUpperCase();
      final normalizedLine = _normalizeForLabel(originalLine);

      for (final label in labels) {
        final upperLabel = label.toUpperCase();
        final normalizedLabel = _normalizeForLabel(label);
        final startsWithLabel = _lineStartsWithAlias(originalLine, label);

        if (!startsWithLabel &&
            !upperLine.contains(upperLabel) &&
            !normalizedLine.contains(normalizedLabel)) {
          continue;
        }

        // IMPLEMENTASI STRICT: Cocokkan Label -> delimiter -> Value
        // Tanda spasi / colon tidak diwajibkan mutlak karena OCR sering kali menggabung "NAMA:BUDI" tanpa spasi
        // atau bahkan "NAMABUDI", tapi kita prioritaskan yang ada delimiter terlebih dahulu.
        final escapedLabel = RegExp.escape(upperLabel);

        // Coba Match ke-1: Ada colon/samadengan/titikkoma
        final strictRegex =
            RegExp('$escapedLabel\\s*[:;=]\\s*(.*)', caseSensitive: false);
        final strictMatch = strictRegex.firstMatch(upperLine);

        if (strictMatch != null &&
            strictMatch.group(1) != null &&
            strictMatch.group(1)!.trim().isNotEmpty) {
          final rawVal = strictMatch.group(1)?.trim() ?? '';
          final originalIndex = originalLine.length - rawVal.length;
          if (originalIndex >= 0 && originalIndex <= originalLine.length) {
            final rawValueOriginal = originalLine.substring(originalIndex);
            final cleaned = _trimAtNextLabel(_cleanText(rawValueOriginal));
            if (cleaned.isNotEmpty) return cleaned;
          }
        }

        // Coba Match ke-2: Spasi kosong bertindak sebagai delimiter (Misal "ALAMAT JL MAWAR")
        final spaceRegex =
            RegExp('$escapedLabel\\s+(.+)', caseSensitive: false);
        final spaceMatch = spaceRegex.firstMatch(upperLine);

        if (spaceMatch != null &&
            spaceMatch.group(1) != null &&
            spaceMatch.group(1)!.trim().isNotEmpty) {
          // Mencegah label terpotong match (e.g label "NAMA" nge-match "NAMA LENGKAP BUDI")
          // Khusus untuk regex spasi, pastikan kita benar-benar di akhir label
          if (!spaceMatch.group(1)!.toUpperCase().startsWith('LENGKAP')) {
            final rawVal = spaceMatch.group(1)?.trim() ?? '';
            final originalIndex = originalLine.length - rawVal.length;
            if (originalIndex >= 0 && originalIndex <= originalLine.length) {
              final rawValueOriginal = originalLine.substring(originalIndex);
              final cleaned = _trimAtNextLabel(_cleanText(rawValueOriginal));
              if (cleaned.isNotEmpty) return cleaned;
            }
          }
        }

        // Priority 1: Ambil nilai setelah label OCR dengan cara fallback jika colon (:) luput terbaca
        int labelIndex = upperLine.indexOf(upperLabel);
        if (labelIndex < 0) {
          // Fallback posisi label dari normalized text
          final compactOriginal = _normalizeForLabel(originalLine);
          final idxCompact = compactOriginal.indexOf(normalizedLabel);
          if (idxCompact >= 0) {
            labelIndex = upperLine.indexOf(upperLabel.split(' ').first);
          }
        }

        if (labelIndex >= 0) {
          final afterLabelStart = labelIndex + upperLabel.length;
          if (afterLabelStart < originalLine.length) {
            final rawValue = originalLine.substring(afterLabelStart);
            final cleaned = _trimAtNextLabel(
              _cleanText(rawValue.replaceAll(RegExp(r'^[:;=\\-\\s]+'), '')),
            );
            if (cleaned.isNotEmpty) return cleaned;
          }
        }

        // Fallback if label exists but value is on next line
        if (allowNextLine && index + 1 < lines.length) {
          final nextLine = _trimAtNextLabel(_cleanText(lines[index + 1]));
          if (nextLine.isNotEmpty && !_containsAnyLabel(nextLine)) {
            return nextLine;
          }
        }
      }
    }
    return null;
  }

  String _trimAtNextLabel(String value) {
    var result = value;
    for (final label in _commonKtpLabels) {
      final idx = result.toUpperCase().indexOf(label);
      if (idx > 0) {
        result = result.substring(0, idx).trim();
      }
    }
    return result.trim();
  }

  bool _containsAnyLabel(String value) {
    final upper = value.toUpperCase();
    return _commonKtpLabels.any((label) => upper.contains(label));
  }

  String _normalizeForLabel(String text) {
    return text
        .toUpperCase()
        .replaceAll('0', 'O')
        .replaceAll('1', 'I')
        .replaceAll('5', 'S')
        .replaceAll('8', 'B')
        .replaceAll(RegExp(r'[^A-Z0-9/]'), '');
  }

  /// Minimal OCR correction - only fix the most common and obvious mistakes
  /// Used as Priority 2 in NIK extraction (after pure digits, before aggressive conversion)
  String _toDigitTextMinimal(String text) {
    return text
        .toUpperCase()
        // Only convert the most obvious OCR mistakes:
        .replaceAll('O', '0') // O to zero
        .replaceAll('Q', '0') // Q to zero
        .replaceAll('I', '1') // I to one
        .replaceAll('L', '1') // lowercase l to one
        .replaceAll('|', '1') // pipe to one
        .replaceAll('S', '5') // S to five (common in NIK)
        .replaceAll('B', '8'); // B to eight (common)
  }

  String _toDigitText(String text) {
    return text
        .toUpperCase()
        // Most common OCR misreads for 0
        .replaceAll('O', '0')
        .replaceAll('Q', '0')
        .replaceAll('D', '0')
        .replaceAll('U', '0')
        // Most common OCR misreads for 1
        .replaceAll('I', '1')
        .replaceAll('L', '1')
        .replaceAll('|', '1')
        .replaceAll('!', '1')
        .replaceAll('J', '1')
        // Most common OCR misreads for 2
        .replaceAll('Z', '2')
        // Most common OCR misreads for 3
        .replaceAll('E', '3')
        // Most common OCR misreads for 4
        .replaceAll('A', '4')
        // Most common OCR misreads for 5
        .replaceAll('S', '5')
        // Most common OCR misreads for 6
        .replaceAll('G', '6')
        .replaceAll('C', '6')
        // Most common OCR misreads for 7
        .replaceAll('T', '7')
        .replaceAll('?', '7')
        // Most common OCR misreads for 8
        .replaceAll('B', '8')
        .replaceAll('R', '8')
        // Most common OCR misreads for 9
        .replaceAll('P', '9')
        .replaceAll('Y', '9');
  }

  String _cleanNameText(String text) {
    var result = _cleanText(text);
    result = result.replaceFirst(RegExp(r'^\d+'), '').trim();

    // Generic OCR typo fixes for names (names usually don't contain numbers)
    // Mencegah contoh AND1KA terpisah menjadi AND KA
    result = result
        .replaceAll('0', 'O')
        .replaceAll('1', 'I')
        .replaceAll('2', 'Z')
        .replaceAll('3', 'E')
        .replaceAll('4', 'A')
        .replaceAll('5', 'S')
        .replaceAll('6', 'G')
        .replaceAll('7', 'T')
        .replaceAll('8', 'B')
        .replaceAll('9', 'P');

    result = result.replaceAll(RegExp(r"[^A-Za-z\s\.\,']"), ' ').trim();
    result = result.replaceAll(RegExp(r'\s+'), ' ');
    return result;
  }

  String _cleanPlaceName(String raw) {
    var result = _cleanText(raw.replaceAll(',', ''));

    // Buang semua label prefix (tidak hanya di awal)
    result = result.replaceAll(
        RegExp(r'TEMPAT\s*/?\s*T[6G]?L\s*LAHIR\s*[:.]?\s*',
            caseSensitive: false),
        '');
    result = result.replaceAll(
        RegExp(r'TEMPAT\s*LAHIR\s*[:.]?\s*', caseSensitive: false), '');
    result = result.replaceAll(
        RegExp(r'T[6G]?L\s*LAHIR\s*[:.]?\s*', caseSensitive: false), '');
    result = result.replaceAll(
        RegExp(r'TEMPAT\s*[:.]?\s*', caseSensitive: false), '');
    result = result.replaceAll(
        RegExp(r'LAHIR\s*[:.]?\s*', caseSensitive: false), '');
    result =
        result.replaceAll(RegExp(r'TGL\s*[:.]?\s*', caseSensitive: false), '');
    result = result.replaceAll(
        RegExp(r'HG\s*L?\s*[:.]?\s*', caseSensitive: false), '');
    result = result.replaceAll(
        RegExp(r'^G[LI]?\s*[:.]?\s*', caseSensitive: false), '');

    // Hapus karakter non-alphabet selain spasi
    result = result.replaceAll(RegExp(r'[^A-Za-z\s]'), ' ');
    result = _cleanText(result);
    return result;
  }

  String _normalizeAddressText(String address) {
    var result = address;
    result = result.replaceAll(RegExp(r'^L\b', caseSensitive: false), 'JL');
    result = result.replaceAll(RegExp(r'^LS\b', caseSensitive: false), 'JL S');
    result = result.replaceAll(RegExp(r'\bJLN\b', caseSensitive: false), 'JL');
    result =
        result.replaceAll(RegExp(r'\bJALAN\b', caseSensitive: false), 'JL');
    result = _cleanText(result);
    return result;
  }

  String _normalizeLineForParsing(String line) {
    var result = line;
    result = result.replaceAll(
      RegExp(r'^\s*N\s*[1I]\s*K\b', caseSensitive: false),
      'NIK',
    );
    result = result.replaceAll(
      RegExp(r'^\s*N\s*[4A]\s*M\s*[4A]\b', caseSensitive: false),
      'NAMA',
    );
    result = result.replaceAll(
      RegExp(r'^\s*ALAM\s*[4A]\s*T\b', caseSensitive: false),
      'ALAMAT',
    );
    result = result.replaceAll(
      RegExp(r'^\s*TEMPAT\s*/?\s*T[6G]\s*L\b', caseSensitive: false),
      'TEMPAT/TGL',
    );
    return result;
  }

  /// Dispose resources
  void dispose() {
    _textRecognizer.close();
  }
}

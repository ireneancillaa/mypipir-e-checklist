import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../models/otp_validation_state.dart';
import '../models/ktp_data_model.dart';
import '../models/npwp_data_model.dart';
import '../pages/ktp_camera_screen.dart';
import '../pages/npwp_camera_screen.dart';
import '../services/contact_verification_service.dart';
import '../services/kandang_type_service.dart';
import '../services/ktp_extraction_service.dart';
import '../services/npwp_extraction_service.dart';

class RegisterContactVerificationController extends GetxController {
  RegisterContactVerificationController({
    required this.service,
    KandangTypeService? kandangTypeService,
  }) : _kandangTypeService = kandangTypeService ?? KandangTypeService();

  final ContactVerificationService service;
  final KtpExtractionService _ktpService = KtpExtractionService();
  final NpwpExtractionService _npwpService = NpwpExtractionService();
  final KandangTypeService _kandangTypeService;

  int currentStep = 1;
  final TextEditingController contactController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final FocusNode otpFocusNode = FocusNode();

  // KTP related fields
  File? ktpImage;
  KtpData? extractedKtpData;
  bool isExtractingKtp = false;

  // NPWP related fields
  File? npwpImage;
  NpwpData? extractedNpwpData;
  bool isExtractingNpwp = false;

  // Step 3 fields controllers
  final TextEditingController nikController = TextEditingController();
  final TextEditingController namaController = TextEditingController();
  final TextEditingController tempatTglLahirController =
      TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController npwpController = TextEditingController();

  // Step 4 fields controllers (Kandang)
  final TextEditingController alamatKandangController = TextEditingController();
  final TextEditingController panjangController = TextEditingController();
  final TextEditingController lebarController = TextEditingController();
  final TextEditingController luasController = TextEditingController();
  final TextEditingController tipeController = TextEditingController();
  final TextEditingController kapasitasController = TextEditingController();
  final TextEditingController statusController = TextEditingController();

  // Step 4 dropdown options
  List<String> tipeKandangOptions = [];
  List<String> statusKandangOptions = [];

  // Step 5 fields controllers (Dokumen & Bank)
  final TextEditingController namaBankController = TextEditingController();
  final TextEditingController noRekeningController = TextEditingController();
  final TextEditingController namaPemilikController = TextEditingController();
  final TextEditingController cabangController = TextEditingController();
  final TextEditingController suratJaminanController = TextEditingController();

  // Step 5 document images
  File? docTandaDaftarImage;
  File? docPerjanjanianImage;
  File? docKesepakataanImage;

  // Step 5 document checks
  bool isDocTandaDaftarComplete = false;
  bool isDocPerjanjanianComplete = false;
  bool isDocKesepakataanComplete = false;

  // Step 6 agreement
  bool isAgreementChecked = false;

  bool isPhoneNumber = false;
  Timer? resendTimer;
  int remainingSeconds = 30;
  bool isResendRunning = false;
  bool isVerifyingContact = false;
  bool isContactLookupFailed = false;
  bool isVerificationSent = false;
  String expectedOtpCode = '';
  bool isContactFoundInFirebase = false;
  OtpValidationState otpValidationState = OtpValidationState.idle;

  @override
  void onInit() {
    super.onInit();
    loadTipeKandangOptions();
    loadStatusKandangOptions();
  }

  Future<void> loadTipeKandangOptions() async {
    try {
      tipeKandangOptions = await _kandangTypeService.fetchKandangTypes();
      debugPrint('DEBUG: Tipe kandang options loaded: $tipeKandangOptions');
      update();
    } catch (e) {
      tipeKandangOptions = [];
      debugPrint('ERROR loading tipe kandang: $e');
      Get.snackbar(
        'Peringatan',
        'Gagal memuat data tipe kandang: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      update();
    }
  }

  void onTipeKandangChanged(String? value) {
    tipeController.text = value ?? '';
    update();
  }

  Future<void> loadStatusKandangOptions() async {
    try {
      statusKandangOptions = await _kandangTypeService.fetchStatusKandang();
      debugPrint('DEBUG: Status kandang options loaded: $statusKandangOptions');
      update();
    } catch (e) {
      statusKandangOptions = [];
      debugPrint('ERROR loading status kandang: $e');
      update();
    }
  }

  void onStatusKandangChanged(String? value) {
    statusController.text = value ?? '';
    update();
  }

  void goToNextStep() {
    if (currentStep < 6) {
      currentStep++;
      // Autofill email atau phone di step 3 dari step 1
      if (currentStep == 3) {
        final contact = contactController.text.trim();
        if (contact.isNotEmpty) {
          if (checkEmail(contact)) {
            emailController.text = contact;
          } else if (checkPhoneNumber(contact)) {
            phoneController.text = contact;
          }
        }
      }
      update();
    }
  }

  void goToPreviousStep() {
    if (currentStep > 1) {
      currentStep--;
      update();
    }
  }

  bool checkPhoneNumber(String value) {
    final text = value.trim();
    final phoneRegex = RegExp(r'^\+?\d{8,15}$');
    return phoneRegex.hasMatch(text);
  }

  bool checkEmail(String value) {
    final text = value.trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(text);
  }

  bool canVerifyContact() {
    final value = contactController.text.trim();
    if (value.isEmpty ||
        isVerifyingContact ||
        isContactLookupFailed ||
        isVerificationSent) {
      return false;
    }
    return checkPhoneNumber(value) || checkEmail(value);
  }

  void clearOtpInputs() {
    otpController.clear();
  }

  String currentOtpInput() {
    return otpController.text.trim();
  }

  Future<void> verifyContactFromFirebase() async {
    final contact = contactController.text.trim();
    if (!canVerifyContact()) {
      return;
    }

    isVerifyingContact = true;
    isContactLookupFailed = false;
    isVerificationSent = false;
    isContactFoundInFirebase = false;
    expectedOtpCode = '';
    otpValidationState = OtpValidationState.idle;
    clearOtpInputs();
    update();

    try {
      final otp = await service.fetchOtpByContact(
        contact: contact,
        isPhoneNumber: checkPhoneNumber(contact),
      );

      if (otp == null || otp.isEmpty) {
        isContactLookupFailed = true;
        isContactFoundInFirebase = false;
        update();
        Get.snackbar(
          'Data tidak ditemukan',
          'Email / No Telpon belum terdaftar di Firebase',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      isContactLookupFailed = false;
      isVerificationSent = true;
      isContactFoundInFirebase = true;
      expectedOtpCode = otp;
      update();
      startResendTimer();
      // Auto focus ke box OTP
      Future.delayed(const Duration(milliseconds: 100), () {
        otpFocusNode.requestFocus();
      });
    } on FirebaseException {
      Get.snackbar(
        'Gagal verifikasi',
        'Tidak dapat mengakses Firebase, cek konfigurasi project',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Gagal verifikasi',
        'Terjadi kesalahan saat mengambil data OTP',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isVerifyingContact = false;
      update();
    }
  }

  void handleOtpChanged() {
    final otpInput = currentOtpInput();
    final isFilled = otpInput.length == 6;

    if (!isContactFoundInFirebase || !isFilled) {
      otpValidationState = OtpValidationState.idle;
      update();
      return;
    }

    if (otpInput == expectedOtpCode) {
      otpValidationState = OtpValidationState.valid;
    } else {
      otpValidationState = OtpValidationState.invalid;
    }
    update();
  }

  bool isCurrentStepValid() {
    switch (currentStep) {
      case 1:
        return otpValidationState == OtpValidationState.valid;
      case 2:
        return true;
      case 3:
        return true;
      case 4:
        return true;
      case 5:
        return true;
      case 6:
        return true;
      default:
        return false;
    }
  }

  void startResendTimer() {
    if (!isVerificationSent || isResendRunning) {
      return;
    }

    remainingSeconds = 30;
    isResendRunning = true;
    update();

    resendTimer?.cancel();
    resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds <= 1) {
        timer.cancel();
        remainingSeconds = 0;
        isResendRunning = false;
        update();
        return;
      }

      remainingSeconds--;
      update();
    });
  }

  void onContactChanged(String value) {
    isPhoneNumber = checkPhoneNumber(value);
    isContactLookupFailed = false;
    isVerificationSent = false;
    isContactFoundInFirebase = false;
    expectedOtpCode = '';
    otpValidationState = OtpValidationState.idle;
    clearOtpInputs();
    update();
  }

  /// Calculate luas (area) from panjang (length) x lebar (width)
  void calculateLuas() {
    try {
      final panjang = int.tryParse(panjangController.text) ?? 0;
      final lebar = int.tryParse(lebarController.text) ?? 0;

      if (panjang > 0 && lebar > 0) {
        final luas = panjang * lebar;
        luasController.text = luas.toString();
      } else {
        luasController.clear();
      }
      update();
    } catch (e) {
      debugPrint('Error calculating luas: $e');
    }
  }

  /// Capture KTP menggunakan camera dan otomatis extract data (Step 2)
  Future<void> captureAndExtractKtp() async {
    try {
      // Open camera screen dan ambil hasil capture
      final File? capturedImage = await Get.to(
        () => const KtpCameraScreen(),
        transition: Transition.rightToLeft,
      );

      if (capturedImage == null) return;

      ktpImage = capturedImage;
      isExtractingKtp = true;
      update();

      // 1. Ekstraksi Pertama (High Quality - Default)
      final extractedDataMain = await _ktpService.extractDataFromImage(
        capturedImage,
      );

      // 2. Ekstraksi Kedua (Lightweight / Downsampled) dari gambar yang sama
      // Ini bertindak sebagai `second opinion` bagi model OCR jika resolusi tinggi gagal membaca garis tipis.
      final extractedDataFallback = await _ktpService.extractDataFromImage(
        capturedImage,
        isRealtime: true,
      );

      // 3. Merge hasil dari kedua scan di balik layar
      // Data main diprioritaskan, jika ada field kosong akan diisi oleh data fallback
      final extractedData = extractedDataMain.merge(extractedDataFallback);

      extractedKtpData = extractedData;

      // Populate Step 3 fields dengan data parsial apa pun yang berhasil terbaca
      nikController.text = extractedData.nik ?? '';
      namaController.text = extractedData.nama ?? '';

      String tempatTgl = '';
      if (extractedData.tempatLahir?.isNotEmpty ?? false) {
        tempatTgl = extractedData.tempatLahir!;
      }
      if (extractedData.tanggalLahir?.isNotEmpty ?? false) {
        if (tempatTgl.isNotEmpty) {
          tempatTgl += ', ${extractedData.tanggalLahir}';
        } else {
          tempatTgl = extractedData.tanggalLahir!;
        }
      }
      tempatTglLahirController.text = tempatTgl;
      alamatController.text = extractedData.alamat ?? '';

      // Generate message based on what was extracted
      final extractedFields = <String>[];
      if (extractedData.nik?.isNotEmpty ?? false) extractedFields.add('NIK');
      if (extractedData.nama?.isNotEmpty ?? false) extractedFields.add('NAMA');
      if (extractedData.tempatLahir?.isNotEmpty ?? false) {
        extractedFields.add('TTL');
      }
      if (extractedData.alamat?.isNotEmpty ?? false) {
        extractedFields.add('ALAMAT');
      }

      // Otomatis populate Step 3 fields dengan extracted data
      // Use hasMinimumData untuk capture (hanya butuh NIK + NAMA)
      if (extractedData.hasMinimumData) {
        final message = extractedFields.isNotEmpty
            ? 'Berhasil extract: ${extractedFields.join(", ")}'
            : 'Foto berhasil diambil, silakan isi data';

        Get.snackbar(
          extractedData.isValid ? 'Sukses' : 'Sebagian Terdeteksi',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor:
              extractedData.isValid ? const Color(0xFF09AB00) : Colors.orange,
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      } else {
        // Data tidak memiliki minimum (NIK atau NAMA kosong)
        // Tetap simpan foto agar user bisa lanjut/manual input di Step berikutnya
        Get.snackbar(
          extractedFields.isNotEmpty ? 'Sebagian Terdeteksi' : 'Foto Tersimpan',
          extractedFields.isNotEmpty
              ? 'Berhasil extract: ${extractedFields.join(", ")}. Silakan lengkapi data lainnya.'
              : 'Foto berhasil diambil, tapi NIK/NAMA belum terbaca. Silakan isi data manual.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      debugPrint('Error capturing and extracting KTP: $e');
      Get.snackbar(
        'Error',
        'Gagal mengambil/extract foto KTP: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        borderRadius: 8,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isExtractingKtp = false;
      update();
    }
  }

  /// Pick KTP image dari galeri dan ekstrak data
  Future<void> pickKtpFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );

      if (pickedFile == null) return;

      final File imageFile = File(pickedFile.path);
      ktpImage = imageFile;
      isExtractingKtp = true;
      update();

      // Check if image has "NIK" label (validation for genuine KTP)
      final hasNikLabel = await _ktpService.hasNikLabelInImage(imageFile);

      if (!hasNikLabel) {
        Get.snackbar(
          '⚠ Peringatan',
          'Pastikan foto menunjukkan KTP dengan jelas.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 4),
        );
      }

      // 1. Ekstraksi Pertama (High Quality - Default)
      final extractedDataMain = await _ktpService.extractDataFromImage(
        imageFile,
      );

      // 2. Ekstraksi Kedua (Lightweight / Downsampled) dari gambar yang sama
      final extractedDataFallback = await _ktpService.extractDataFromImage(
        imageFile,
        isRealtime: true,
      );

      // 3. Merge hasil dari kedua scan
      final extractedData = extractedDataMain.merge(extractedDataFallback);

      extractedKtpData = extractedData;

      // Populate Step 3 fields dengan data yang terbaca
      nikController.text = extractedData.nik ?? '';
      namaController.text = extractedData.nama ?? '';

      String tempatTgl = '';
      if (extractedData.tempatLahir?.isNotEmpty ?? false) {
        tempatTgl = extractedData.tempatLahir!;
      }
      if (extractedData.tanggalLahir?.isNotEmpty ?? false) {
        if (tempatTgl.isNotEmpty) {
          tempatTgl += ', ${extractedData.tanggalLahir}';
        } else {
          tempatTgl = extractedData.tanggalLahir!;
        }
      }
      tempatTglLahirController.text = tempatTgl;
      alamatController.text = extractedData.alamat ?? '';

      // Generate message based on what was extracted
      final extractedFields = <String>[];
      if (extractedData.nik?.isNotEmpty ?? false) extractedFields.add('NIK');
      if (extractedData.nama?.isNotEmpty ?? false) extractedFields.add('NAMA');
      if (extractedData.tempatLahir?.isNotEmpty ?? false) {
        extractedFields.add('TTL');
      }
      if (extractedData.alamat?.isNotEmpty ?? false) {
        extractedFields.add('ALAMAT');
      }

      // Otomatis populate Step 3 fields dengan extracted data
      if (extractedData.hasMinimumData) {
        final message = extractedFields.isNotEmpty
            ? 'Berhasil extract: ${extractedFields.join(", ")}'
            : 'Foto berhasil diambil, silakan isi data';

        Get.snackbar(
          extractedData.isValid ? 'Sukses' : 'Sebagian Terdeteksi',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor:
              extractedData.isValid ? const Color(0xFF09AB00) : Colors.orange,
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      } else {
        Get.snackbar(
          extractedFields.isNotEmpty ? 'Sebagian Terdeteksi' : 'Foto Tersimpan',
          extractedFields.isNotEmpty
              ? 'Berhasil extract: ${extractedFields.join(", ")}. Silakan lengkapi data lainnya.'
              : 'Foto berhasil diambil, tapi NIK/NAMA belum terbaca. Silakan isi data manual.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memproses gambar: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isExtractingKtp = false;
      update();
    }
  }

  /// Remove KTP image dan reset extracted data
  void removeKtpImage() {
    ktpImage = null;
    extractedKtpData = null;
    nikController.clear();
    namaController.clear();
    tempatTglLahirController.clear();
    alamatController.clear();
    update();
  }

  /// Capture NPWP menggunakan camera dan otomatis extract nomor NPWP (Step 2)
  Future<void> captureAndExtractNpwp() async {
    try {
      // Open camera screen dan ambil hasil capture
      final File? capturedImage = await Get.to(
        () => const NpwpCameraScreen(),
        transition: Transition.rightToLeft,
      );

      if (capturedImage == null) return;

      npwpImage = capturedImage;
      isExtractingNpwp = true;
      update();

      // 1. Ekstraksi Pertama (High Quality - Default)
      final extractedDataMain = await _npwpService.extractDataFromImage(
        capturedImage,
      );

      // 2. Ekstraksi Kedua (Lightweight / Downsampled) dari gambar yang sama
      final extractedDataFallback = await _npwpService.extractDataFromImage(
        capturedImage,
        isRealtime: true,
      );

      // 3. Merge hasil dari kedua scan
      final extractedData = extractedDataMain.merge(extractedDataFallback);

      extractedNpwpData = extractedData;

      // Populate Step 3 NPWP field dengan data yang terbaca
      npwpController.text = extractedData.npwp ?? '';

      // Tampilkan notifikasi hasil ekstraksi
      if (extractedData.npwp?.isNotEmpty ?? false) {
        Get.snackbar(
          'Sukses',
          'Nomor NPWP berhasil terdeteksi: ${extractedData.npwp}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF09AB00),
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      } else {
        Get.snackbar(
          'Foto Tersimpan',
          'Foto berhasil diambil, tapi nomor NPWP belum terbaca. Silakan isi data manual.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memproses gambar: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isExtractingNpwp = false;
      update();
    }
  }

  /// Remove NPWP image dan reset extracted data
  void removeNpwpImage() {
    npwpImage = null;
    extractedNpwpData = null;
    npwpController.clear();
    update();
  }

  /// Pick NPWP dari gallery (alternatif method)
  Future<void> pickNpwpFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile =
          await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile == null) return;

      final File imageFile = File(pickedFile.path);
      npwpImage = imageFile;
      isExtractingNpwp = true;
      update();

      // Ekstraksi dengan 2 scan method seperti KTP
      final extractedDataMain = await _npwpService.extractDataFromImage(
        imageFile,
      );

      final extractedDataFallback = await _npwpService.extractDataFromImage(
        imageFile,
        isRealtime: true,
      );

      final extractedData = extractedDataMain.merge(extractedDataFallback);

      extractedNpwpData = extractedData;

      // Populate Step 3 NPWP field
      npwpController.text = extractedData.npwp ?? '';

      if (extractedData.npwp?.isNotEmpty ?? false) {
        Get.snackbar(
          'Sukses',
          'Nomor NPWP berhasil terdeteksi: ${extractedData.npwp}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF09AB00),
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      } else {
        Get.snackbar(
          'Foto Tersimpan',
          'Foto berhasil diambil, tapi nomor NPWP belum terbaca. Silakan isi data manual.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          borderRadius: 8,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memproses gambar: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isExtractingNpwp = false;
      update();
    }
  }

  /// Upload foto dokumen Tanda Daftar/Izin Usaha (Step 5)
  Future<void> uploadDocTandaDaftar() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
      );

      if (pickedFile == null) return;

      docTandaDaftarImage = File(pickedFile.path);
      isDocTandaDaftarComplete = true;
      update();

      Get.snackbar(
        'Sukses',
        'Foto Tanda Daftar/Izin Usaha berhasil diupload',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF09AB00),
        colorText: Colors.white,
        borderRadius: 8,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengambil foto: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Pick foto dokumen Tanda Daftar dari gallery
  Future<void> pickDocTandaDaftarFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile == null) return;

      docTandaDaftarImage = File(pickedFile.path);
      isDocTandaDaftarComplete = true;
      update();

      Get.snackbar(
        'Sukses',
        'Foto Tanda Daftar/Izin Usaha berhasil diupload',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF09AB00),
        colorText: Colors.white,
        borderRadius: 8,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memilih foto: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Remove foto dokumen Tanda Daftar
  void removeDocTandaDaftar() {
    docTandaDaftarImage = null;
    isDocTandaDaftarComplete = false;
    update();
  }

  /// Upload foto dokumen Perjanjian Kemitraan (Step 5)
  Future<void> uploadDocPerjanjian() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
      );

      if (pickedFile == null) return;

      docPerjanjanianImage = File(pickedFile.path);
      isDocPerjanjanianComplete = true;
      update();

      Get.snackbar(
        'Sukses',
        'Foto Perjanjian Kemitraan berhasil diupload',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF09AB00),
        colorText: Colors.white,
        borderRadius: 8,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengambil foto: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Pick foto dokumen Perjanjian dari gallery
  Future<void> pickDocPerjanjanianFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile == null) return;

      docPerjanjanianImage = File(pickedFile.path);
      isDocPerjanjanianComplete = true;
      update();

      Get.snackbar(
        'Sukses',
        'Foto Perjanjian Kemitraan berhasil diupload',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF09AB00),
        colorText: Colors.white,
        borderRadius: 8,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memilih foto: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Remove foto dokumen Perjanjian
  void removeDocPerjanjian() {
    docPerjanjanianImage = null;
    isDocPerjanjanianComplete = false;
    update();
  }

  /// Upload foto dokumen Kesepakatan Harga Garansi (Step 5)
  Future<void> uploadDocKesepakatan() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
      );

      if (pickedFile == null) return;

      docKesepakataanImage = File(pickedFile.path);
      isDocKesepakataanComplete = true;
      update();

      Get.snackbar(
        'Sukses',
        'Foto Kesepakatan Harga Garansi berhasil diupload',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF09AB00),
        colorText: Colors.white,
        borderRadius: 8,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengambil foto: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Pick foto dokumen Kesepakatan dari gallery
  Future<void> pickDocKesepakatanFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile == null) return;

      docKesepakataanImage = File(pickedFile.path);
      isDocKesepakataanComplete = true;
      update();

      Get.snackbar(
        'Sukses',
        'Foto Kesepakatan Harga Garansi berhasil diupload',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF09AB00),
        colorText: Colors.white,
        borderRadius: 8,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memilih foto: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Remove foto dokumen Kesepakatan
  void removeDocKesepakatan() {
    docKesepakataanImage = null;
    isDocKesepakataanComplete = false;
    update();
  }

  @override
  void onClose() {
    resendTimer?.cancel();
    contactController.dispose();
    otpController.dispose();
    otpFocusNode.dispose();
    nikController.dispose();
    namaController.dispose();
    tempatTglLahirController.dispose();
    alamatController.dispose();
    emailController.dispose();
    phoneController.dispose();
    npwpController.dispose();
    // Step 4 controllers
    alamatKandangController.dispose();
    panjangController.dispose();
    lebarController.dispose();
    luasController.dispose();
    tipeController.dispose();
    kapasitasController.dispose();
    statusController.dispose();
    // Step 5 controllers
    namaBankController.dispose();
    noRekeningController.dispose();
    namaPemilikController.dispose();
    cabangController.dispose();
    suratJaminanController.dispose();
    _ktpService.dispose();
    super.onClose();
  }
}

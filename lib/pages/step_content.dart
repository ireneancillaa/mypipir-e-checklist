import 'package:flutter/material.dart';
import 'dart:io';
import '../constants/assets.dart';
import '../models/otp_validation_state.dart';
import '../models/ktp_data_model.dart';

Widget buildStep1Content({
  required TextEditingController contactController,
  required TextEditingController otpController,
  required FocusNode otpFocusNode,
  required bool isPhoneNumber,
  required bool canVerifyContact,
  required bool isContactLookupFailed,
  required bool isVerificationSent,
  required bool isResendRunning,
  required int remainingSeconds,
  required OtpValidationState otpValidationState,
  required VoidCallback onVerifyTap,
  required VoidCallback onResendTap,
  required Function(String) onContactChanged,
  required Function(String) onOtpChanged,
}) {
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DAFTARKAN KONTAK',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E7E7E),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD8D8D8)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Text(
                'Email / No Telpon',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFB3B3B3),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: contactController,
                  onChanged: onContactChanged,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: isContactLookupFailed
                  ? const Text(
                      'Data tidak ditemukan di Firebase',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            GestureDetector(
              onTap: canVerifyContact ? onVerifyTap : null,
              child: Text(
                isVerificationSent ? 'Terkirim!' : 'Verifikasi',
                style: TextStyle(
                  fontSize: 12,
                  color: isVerificationSent
                      ? const Color(0xFFC4C4C4)
                      : (canVerifyContact
                          ? const Color(0xFF2F90E3)
                          : const Color(0xFFC4C4C4)),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const Divider(color: Color(0xFFE0E0E0), thickness: 1, height: 22),
        const SizedBox(height: 8),
        const Text(
          'VERIFIKASI KONTAK',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF848484),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Kode Verifikasi OTP',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Kami telah mengirimkan 6-digit kode ke Whatsapp nomor yang telah terdaftar',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: 14),
        Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                return ValueListenableBuilder<TextEditingValue>(
                  valueListenable: otpController,
                  builder: (context, value, child) {
                    final text = value.text;
                    final isFocused = otpFocusNode.hasFocus &&
                        (text.length == index ||
                            (text.length == 6 && index == 5));

                    Color borderColor;
                    Color textColor;
                    switch (otpValidationState) {
                      case OtpValidationState.valid:
                        borderColor = const Color(0xFF09AB00);
                        textColor = const Color(0xFF09AB00);
                        break;
                      case OtpValidationState.invalid:
                        borderColor = const Color(0xFFE53935);
                        textColor = const Color(0xFFE53935);
                        break;
                      case OtpValidationState.idle:
                        borderColor = isFocused
                            ? const Color(0xFF2196F3)
                            : const Color(0xFFD3D3D3);
                        textColor = const Color(0xFF121212);
                        break;
                    }

                    return Container(
                      width: 50,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: borderColor, width: isFocused ? 2 : 1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        index < text.length ? text[index] : '',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0.0,
                child: TextField(
                  controller: otpController,
                  focusNode: otpFocusNode,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  autofocus: false,
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                  ),
                  onChanged: onOtpChanged,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Tidak menerima OTP? ',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFFB0B0B0),
                  fontWeight: FontWeight.w500,
                ),
              ),
              GestureDetector(
                onTap: (!isResendRunning && isVerificationSent)
                    ? onResendTap
                    : null,
                child: Text(
                  isResendRunning
                      ? 'Kirim Ulang (${remainingSeconds}s)'
                      : 'Kirim Ulang',
                  style: TextStyle(
                    fontSize: 12,
                    color: isResendRunning
                        ? const Color(0xFFA6A6A6)
                        : (isVerificationSent
                            ? const Color(0xFF2F90E3)
                            : const Color(0xFFA6A6A6)),
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                    decorationThickness: 1.2,
                    decorationColor: isResendRunning
                        ? const Color(0xFFA6A6A6)
                        : (isVerificationSent
                            ? const Color(0xFF2F90E3)
                            : const Color(0xFFA6A6A6)),
                    height: 1.8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget buildStep2Content({
  File? ktpImage,
  required VoidCallback onCaptureKtp,
  required VoidCallback onRemoveKtp,
  required VoidCallback onPickFromGallery,
  File? npwpImage,
  required VoidCallback onCaptureNpwp,
  required VoidCallback onRemoveNpwp,
  required VoidCallback onPickNpwpFromGallery,
}) {
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'UNGGAH FOTO KTP',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF7E7E7E),
                letterSpacing: 0.3,
              ),
            ),
            GestureDetector(
              onTap: onPickFromGallery,
              child: const Icon(
                Icons.attach_file,
                color: Color(0xFF2F90E3),
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: onCaptureKtp,
          child: Container(
            width: double.infinity,
            height: 148,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomPaint(
              painter: _DashedBorderPainter(
                color: const Color(0xFFD8D8D8),
                strokeWidth: 1,
                dashWidth: 8,
                dashSpace: 6,
                borderRadius: 8,
              ),
              child: ktpImage != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(ktpImage, fit: BoxFit.cover),
                        ),
                        // Remove button
                        Positioned(
                          top: 10,
                          right: 10,
                          child: GestureDetector(
                            onTap: onRemoveKtp,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.8),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(Assets.preview, width: 100, height: 100),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap untuk scan KTP',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFB3B3B3),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Text(
              'UNGGAH FOTO NPWP',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF7E7E7E),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '(OPSIONAL)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: Colors.grey[400],
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onPickNpwpFromGallery,
              child: const Icon(
                Icons.attach_file,
                color: Color(0xFF2F90E3),
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: onCaptureNpwp,
          child: Container(
            width: double.infinity,
            height: 148,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomPaint(
              painter: _DashedBorderPainter(
                color: const Color(0xFFD8D8D8),
                strokeWidth: 1,
                dashWidth: 8,
                dashSpace: 6,
                borderRadius: 8,
              ),
              child: npwpImage != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(npwpImage, fit: BoxFit.cover),
                        ),
                        // Remove button
                        Positioned(
                          top: 10,
                          right: 10,
                          child: GestureDetector(
                            onTap: onRemoveNpwp,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.8),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(Assets.preview, width: 100, height: 100),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap untuk unggah NPWP',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFB3B3B3),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget buildStep3Content({
  KtpData? extractedKtpData,
  TextEditingController? nikController,
  TextEditingController? namaController,
  TextEditingController? tempatTglLahirController,
  TextEditingController? alamatController,
  TextEditingController? emailController,
  TextEditingController? phoneController,
  TextEditingController? npwpController,
}) {
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DATA DIRI PETERNAK',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E7E7E),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        _buildStep3InputField('NIK', controller: nikController),
        const SizedBox(height: 6),
        _buildStep3InputField('Nama Lengkap', controller: namaController),
        const SizedBox(height: 6),
        _buildStep3InputField(
          'Tempat/ Tgl Lahir',
          controller: tempatTglLahirController,
        ),
        const SizedBox(height: 6),
        _buildStep3InputField('Alamat Lengkap', controller: alamatController),
        const SizedBox(height: 14),
        const Text(
          'KONTAK & PENDUKUNG', // autofill sesuai yang diinput user untuk dapat otp di step 1
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E7E7E),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        _buildStep3InputField('Email', controller: emailController),
        const SizedBox(height: 6),
        _buildStep3InputField('No. Handphone', controller: phoneController),
        const SizedBox(height: 6),
        _buildStep3InputField('NPWP Peternak',
            hintText: '(Opsional)', controller: npwpController),
      ],
    ),
  );
}

Widget buildStep4Content({
  TextEditingController? alamatKandangController,
  TextEditingController? panjangController,
  TextEditingController? lebarController,
  TextEditingController? luasController,
  TextEditingController? tipeController,
  List<String> tipeKandangOptions = const [],
  ValueChanged<String?>? onTipeKandangChanged,
  VoidCallback? onRefreshTipeKandang,
  TextEditingController? kapasitasController,
  TextEditingController? statusController,
  List<String> statusKandangOptions = const [],
  ValueChanged<String?>? onStatusKandangChanged,
  VoidCallback? onRefreshStatusKandang,
  VoidCallback? onPanjangOrLebarChanged,
}) {
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'INFORMASI LENGKAP KANDANG',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E7E7E),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        _buildStep3InputField('Alamat Lengkap',
            controller: alamatKandangController),
        const SizedBox(height: 6),
        // Panjang dan Lebar in one row
        Row(
          children: [
            Expanded(
              child: _buildStep3InputField(
                'Panjang (m)',
                controller: panjangController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: false),
                onChanged: (_) => onPanjangOrLebarChanged?.call(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStep3InputField(
                'Lebar (m)',
                controller: lebarController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: false,
                ),
                onChanged: (_) => onPanjangOrLebarChanged?.call(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _buildStep3InputField(
          'Luas (m²)',
          controller: luasController,
          isReadOnly: true,
        ),
        const SizedBox(height: 6),
        _buildDropdownInputField(
          'Tipe Kandang',
          items: tipeKandangOptions,
          value: tipeController?.text,
          onChanged: onTipeKandangChanged,
          onRefresh: onRefreshTipeKandang,
        ),
        const SizedBox(height: 6),
        _buildStep3InputField(
          'Kapasitas Kandang',
          controller: kapasitasController,
          keyboardType: const TextInputType.numberWithOptions(decimal: false),
        ),
        const SizedBox(height: 6),
        _buildDropdownInputField(
          'Status Kandang',
          items: statusKandangOptions,
          value: statusController?.text,
          onChanged: onStatusKandangChanged,
          onRefresh: onRefreshStatusKandang,
        ),
      ],
    ),
  );
}

Widget buildStep5Content({
  TextEditingController? namaBankController,
  TextEditingController? noRekeningController,
  TextEditingController? namaPemilikController,
  TextEditingController? cabangController,
  TextEditingController? suratJaminanController,
  File? docTandaDaftarImage,
  File? docPerjanjanianImage,
  File? docKesepakataanImage,
  bool isDocTandaDaftarComplete = false,
  bool isDocPerjanjanianComplete = false,
  bool isDocKesepakataanComplete = false,
  VoidCallback? onUploadDocTandaDaftar,
  VoidCallback? onRemoveDocTandaDaftar,
  VoidCallback? onPickDocTandaDaftarFromGallery,
  VoidCallback? onUploadDocPerjanjian,
  VoidCallback? onRemoveDocPerjanjian,
  VoidCallback? onPickDocPerjanjanianFromGallery,
  VoidCallback? onUploadDocKesepakatan,
  VoidCallback? onRemoveDocKesepakatan,
  VoidCallback? onPickDocKesepakatanFromGallery,
  Function(bool)? onDocTandaDaftarChanged,
  Function(bool)? onDocPerjanjanianChanged,
  Function(bool)? onDocKesepakataanChanged,
}) {
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'KELENGKAPAN DOKUMEN',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E7E7E),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        _buildDocumentCheckItem(
          'Tanda Daftar/ Izin Usaha',
          isComplete: isDocTandaDaftarComplete,
          onChanged: onDocTandaDaftarChanged,
          onPickFromGallery: onPickDocTandaDaftarFromGallery,
        ),
        const SizedBox(height: 8),
        _buildDocumentUploadBox(
          docImage: docTandaDaftarImage,
          onUpload: onUploadDocTandaDaftar,
          onRemove: onRemoveDocTandaDaftar,
          label: 'Tap untuk upload foto Tanda Daftar/Izin Usaha',
        ),
        const SizedBox(height: 14),
        _buildDocumentCheckItem(
          'Perjanjian Kemitraan',
          isComplete: isDocPerjanjanianComplete,
          onChanged: onDocPerjanjanianChanged,
          onPickFromGallery: onPickDocPerjanjanianFromGallery,
        ),
        const SizedBox(height: 8),
        _buildDocumentUploadBox(
          docImage: docPerjanjanianImage,
          onUpload: onUploadDocPerjanjian,
          onRemove: onRemoveDocPerjanjian,
          label: 'Tap untuk upload foto Perjanjian Kemitraan',
        ),
        const SizedBox(height: 14),
        _buildDocumentCheckItem(
          'Kesepakatan Harga Garansi',
          isComplete: isDocKesepakataanComplete,
          onChanged: onDocKesepakataanChanged,
          onPickFromGallery: onPickDocKesepakatanFromGallery,
        ),
        const SizedBox(height: 8),
        _buildDocumentUploadBox(
          docImage: docKesepakataanImage,
          onUpload: onUploadDocKesepakatan,
          onRemove: onRemoveDocKesepakatan,
          label: 'Tap untuk upload foto Kesepakatan Harga Garansi',
        ),
        const SizedBox(height: 14),
        const Text(
          'INFORMASI TAMBAHAN',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E7E7E),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        _buildStep3InputField('Nama Bank', controller: namaBankController),
        const SizedBox(height: 6),
        _buildStep3InputField('No Rekening Bank',
            controller: noRekeningController),
        const SizedBox(height: 6),
        _buildStep3InputField('Nama Pemilik Rekening',
            controller: namaPemilikController),
        const SizedBox(height: 6),
        _buildStep3InputField('Cabang Rekening', controller: cabangController),
        const SizedBox(height: 6),
        _buildStep3InputField('Surat Jaminan ****',
            controller: suratJaminanController),
      ],
    ),
  );
}

Widget buildStep6Content({
  bool isAgreementChecked = false,
  Function(bool)? onAgreementChanged,
}) {
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PERSETUJUAN & KONFIRMASI',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E7E7E),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0)),
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFFF5F5F5),
          ),
          child: const Text(
            'Saya telah mengisi semua data dengan benar dan siap untuk verifikasi lebih lanjut.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF7E7E7E),
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: isAgreementChecked,
                activeColor: const Color(0xFF2196F3),
                checkColor: Colors.white,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: const VisualDensity(
                  horizontal: -4,
                  vertical: -4,
                ),
                onChanged: (value) => onAgreementChanged?.call(value ?? false),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Text.rich(
                    TextSpan(
                      text: 'Saya setuju dengan ',
                      children: [
                        TextSpan(
                          text: 'syarat dan ketentuan',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFFE53935),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF7E7E7E),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// Input field untuk Step 3 - Data Diri Peternak
Widget _buildStep3InputField(
  String label, {
  String? hintText,
  TextEditingController? controller,
  bool isReadOnly = false,
  ValueChanged<String>? onChanged,
  TextInputType? keyboardType,
}) {
  return Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE0E0E0)),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFFBBBBBB),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: TextField(
            controller: controller,
            readOnly: isReadOnly,
            onChanged: onChanged,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            textAlign: TextAlign.right,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              hintText: hintText,
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFFB3B3B3),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildDropdownInputField(
  String label, {
  required List<String> items,
  String? value,
  ValueChanged<String?>? onChanged,
  VoidCallback? onRefresh,
}) {
  final selectedValue =
      (value != null && value.isNotEmpty && items.contains(value))
          ? value
          : null;

  return Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE0E0E0)),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFFBBBBBB),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedValue,
              dropdownColor: Colors.white,
              elevation: 8,
              menuMaxHeight: 300,
              itemHeight: 48,
              borderRadius: BorderRadius.circular(8),
              hint: const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Pilih',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFB3B3B3),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              items: items
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      alignment: Alignment.center,
                      child: Container(
                        width: double.infinity,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          item,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: items.isEmpty ? null : onChanged,
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (items.isEmpty && onRefresh != null)
                    GestureDetector(
                      onTap: onRefresh,
                      child: const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.refresh,
                          size: 18,
                          color: Color(0xFF2F90E3),
                        ),
                      ),
                    ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: Color(0xFF7E7E7E),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildDocumentUploadBox({
  File? docImage,
  VoidCallback? onUpload,
  VoidCallback? onRemove,
  String label = 'Tap untuk upload foto',
}) {
  return GestureDetector(
    onTap: onUpload,
    child: Container(
      width: double.infinity,
      height: 148,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: const Color(0xFFD8D8D8),
          strokeWidth: 1,
          dashWidth: 8,
          dashSpace: 6,
          borderRadius: 8,
        ),
        child: docImage != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(docImage, fit: BoxFit.cover),
                  ),
                  // Remove button
                  Positioned(
                    top: 10,
                    right: 10,
                    child: GestureDetector(
                      onTap: onRemove,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(Assets.preview, width: 100, height: 100),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFB3B3B3),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    ),
  );
}

Widget _buildDocumentCheckItem(
  String label, {
  bool isComplete = false,
  Function(bool)? onChanged,
  VoidCallback? onPickFromGallery,
}) {
  return _DocumentCheckItem(
    label: label,
    initialValue: isComplete,
    onChanged: onChanged,
    onPickFromGallery: onPickFromGallery,
  );
}

class _DocumentCheckItem extends StatefulWidget {
  final String label;
  final bool initialValue;
  final Function(bool)? onChanged;
  final VoidCallback? onPickFromGallery;

  const _DocumentCheckItem({
    required this.label,
    this.initialValue = false,
    this.onChanged,
    this.onPickFromGallery,
  });

  @override
  State<_DocumentCheckItem> createState() => _DocumentCheckItemState();
}

class _DocumentCheckItemState extends State<_DocumentCheckItem> {
  late bool isComplete;

  @override
  void initState() {
    super.initState();
    isComplete = widget.initialValue;
  }

  @override
  void didUpdateWidget(_DocumentCheckItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      isComplete = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 35,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              widget.label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          ),
          if (widget.onPickFromGallery != null)
            GestureDetector(
              onTap: widget.onPickFromGallery,
              child: const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(
                  Icons.attach_file,
                  color: Color(0xFF2F90E3),
                  size: 20,
                ),
              ),
            ),
          IgnorePointer(
            child: Transform.scale(
              scale: 0.65,
              child: Switch(
                value: isComplete,
                onChanged: (_) {}, // Disabled - toggle otomatis dari box
                activeThumbColor: const Color(0xFF09AB00),
                inactiveThumbColor: const Color(0xFFFF0000),
                inactiveTrackColor: const Color.fromARGB(255, 255, 147, 147),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashSpace,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path();
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(borderRadius),
    );

    // Create dashed path
    final basePath = Path()..addRRect(rrect);
    final pathMetrics = basePath.computeMetrics().toList();

    for (final metric in pathMetrics) {
      double distance = 0;
      while (distance < metric.length) {
        final nextDistance = distance + dashWidth;
        final extractPath = metric.extractPath(
          distance,
          nextDistance > metric.length ? metric.length : nextDistance,
        );
        path.addPath(extractPath, Offset.zero);
        distance = nextDistance + dashSpace;
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashSpace != dashSpace ||
        oldDelegate.borderRadius != borderRadius;
  }
}

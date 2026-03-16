import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_contact_verification_controller.dart';
import '../constants/assets.dart';
import '../services/contact_verification_service.dart';
import 'step_content.dart' as step_content;

class RegisterContactVerificationPage extends StatelessWidget {
  const RegisterContactVerificationPage({super.key});

  // Helper methods for responsive sizes
  double _getResponsiveHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 16;
    if (width < 600) return 20;
    return 24;
  }

  double _getResponsiveImageHeight(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 100;
    if (width < 600) return 120;
    return 150;
  }

  double _getResponsiveTitleFontSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 18;
    if (width < 600) return 20;
    return 24;
  }

  double _getResponsiveButtonSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 50;
    if (width < 600) return 55;
    return 60;
  }

  double _getResponsiveIconSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 20;
    if (width < 600) return 22;
    return 25;
  }

  double _getResponsiveContainerPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 12;
    if (width < 600) return 16;
    return 20;
  }

  double _getResponsiveBorderRadius(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 400) return 35;
    if (width < 600) return 40;
    return 50;
  }

  Widget _buildStepContent(RegisterContactVerificationController controller) {
    switch (controller.currentStep) {
      case 1:
        return step_content.buildStep1Content(
          contactController: controller.contactController,
          otpController: controller.otpController,
          otpFocusNode: controller.otpFocusNode,
          isPhoneNumber: controller.isPhoneNumber,
          canVerifyContact: controller.canVerifyContact(),
          isContactLookupFailed: controller.isContactLookupFailed,
          isVerificationSent: controller.isVerificationSent,
          isResendRunning: controller.isResendRunning,
          remainingSeconds: controller.remainingSeconds,
          otpValidationState: controller.otpValidationState,
          onVerifyTap: controller.verifyContactFromFirebase,
          onResendTap: controller.startResendTimer,
          onContactChanged: controller.onContactChanged,
          onOtpChanged: (_) => controller.handleOtpChanged(),
        );
      case 2:
        return step_content.buildStep2Content(
          ktpImage: controller.ktpImage,
          onCaptureKtp: controller.captureAndExtractKtp,
          onRemoveKtp: controller.removeKtpImage,
          onPickFromGallery: controller.pickKtpFromGallery,
          npwpImage: controller.npwpImage,
          onCaptureNpwp: controller.captureAndExtractNpwp,
          onRemoveNpwp: controller.removeNpwpImage,
          onPickNpwpFromGallery: controller.pickNpwpFromGallery,
        );
      case 3:
        return step_content.buildStep3Content(
          extractedKtpData: controller.extractedKtpData,
          nikController: controller.nikController,
          namaController: controller.namaController,
          tempatTglLahirController: controller.tempatTglLahirController,
          alamatController: controller.alamatController,
          emailController: controller.emailController,
          phoneController: controller.phoneController,
          npwpController: controller.npwpController,
        );
      case 4:
        return step_content.buildStep4Content(
          alamatKandangController: controller.alamatKandangController,
          panjangController: controller.panjangController,
          lebarController: controller.lebarController,
          luasController: controller.luasController,
          tipeController: controller.tipeController,
          tipeKandangOptions: controller.tipeKandangOptions,
          onTipeKandangChanged: controller.onTipeKandangChanged,
          onRefreshTipeKandang: controller.loadTipeKandangOptions,
          kapasitasController: controller.kapasitasController,
          statusController: controller.statusController,
          statusKandangOptions: controller.statusKandangOptions,
          onStatusKandangChanged: controller.onStatusKandangChanged,
          onRefreshStatusKandang: controller.loadStatusKandangOptions,
          onPanjangOrLebarChanged: controller.calculateLuas,
        );
      case 5:
        return step_content.buildStep5Content(
          namaBankController: controller.namaBankController,
          noRekeningController: controller.noRekeningController,
          namaPemilikController: controller.namaPemilikController,
          cabangController: controller.cabangController,
          suratJaminanController: controller.suratJaminanController,
          docTandaDaftarImage: controller.docTandaDaftarImage,
          docPerjanjanianImage: controller.docPerjanjanianImage,
          docKesepakataanImage: controller.docKesepakataanImage,
          isDocTandaDaftarComplete: controller.isDocTandaDaftarComplete,
          isDocPerjanjanianComplete: controller.isDocPerjanjanianComplete,
          isDocKesepakataanComplete: controller.isDocKesepakataanComplete,
          onUploadDocTandaDaftar: controller.uploadDocTandaDaftar,
          onRemoveDocTandaDaftar: controller.removeDocTandaDaftar,
          onPickDocTandaDaftarFromGallery:
              controller.pickDocTandaDaftarFromGallery,
          onUploadDocPerjanjian: controller.uploadDocPerjanjian,
          onRemoveDocPerjanjian: controller.removeDocPerjanjian,
          onPickDocPerjanjanianFromGallery:
              controller.pickDocPerjanjanianFromGallery,
          onUploadDocKesepakatan: controller.uploadDocKesepakatan,
          onRemoveDocKesepakatan: controller.removeDocKesepakatan,
          onPickDocKesepakatanFromGallery:
              controller.pickDocKesepakatanFromGallery,
          onDocTandaDaftarChanged: (value) {
            controller.isDocTandaDaftarComplete = value;
            controller.update();
          },
          onDocPerjanjanianChanged: (value) {
            controller.isDocPerjanjanianComplete = value;
            controller.update();
          },
          onDocKesepakataanChanged: (value) {
            controller.isDocKesepakataanComplete = value;
            controller.update();
          },
        );
      case 6:
        return step_content.buildStep6Content(
          isAgreementChecked: controller.isAgreementChecked,
          onAgreementChanged: (value) {
            controller.isAgreementChecked = value;
            controller.update();
          },
        );
      default:
        return step_content.buildStep1Content(
          contactController: controller.contactController,
          otpController: controller.otpController,
          otpFocusNode: controller.otpFocusNode,
          isPhoneNumber: controller.isPhoneNumber,
          canVerifyContact: controller.canVerifyContact(),
          isContactLookupFailed: controller.isContactLookupFailed,
          isVerificationSent: controller.isVerificationSent,
          isResendRunning: controller.isResendRunning,
          remainingSeconds: controller.remainingSeconds,
          otpValidationState: controller.otpValidationState,
          onVerifyTap: controller.verifyContactFromFirebase,
          onResendTap: controller.startResendTimer,
          onContactChanged: controller.onContactChanged,
          onOtpChanged: (_) => controller.handleOtpChanged(),
        );
    }
  }

  String _getImageForStep(int step) {
    switch (step) {
      case 1:
        return Assets.daftar;
      case 2:
        return Assets.scanKtp;
      case 3:
        return Assets.ktpInfo;
      case 4:
        return Assets.farmer;
      case 5:
        return Assets.farmer;
      // case 6:
      //   return Assets.preview;
      default:
        return Assets.daftar;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RegisterContactVerificationController>(
      builder: (controller) {
        final statusBarTop = MediaQuery.paddingOf(context).top;
        return GestureDetector(
          onTap: () {
            // Hanya unfocus jika bukan step 1 atau jika step 1 dan semua OTP terisi
            if (controller.currentStep != 1 ||
                controller.otpController.text.length < 6) {
              FocusScope.of(context).unfocus();
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: const Color(0xFFF7F7F7),
            extendBody: true,
            body: ColoredBox(
              color: const Color(0xFFF7F7F7),
              child: Stack(
                children: [
                  Positioned(
                    top: statusBarTop + 4,
                    left: MediaQuery.of(context).size.width * 0.65,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.65,
                      height: MediaQuery.of(context).size.width * 0.65,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Color(0xFF2196F3),
                            Color(0xFFB2DDFF),
                            Color(0xFFE9F5FF),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.75,
                    left: MediaQuery.of(context).size.width * -0.2,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.75,
                      height: MediaQuery.of(context).size.width * 0.75,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Color(0xFF2196F3),
                            Color(0xFFB2DDFF),
                            Color(0xFFE9F5FF),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: statusBarTop + 6,
                    left: MediaQuery.of(context).size.width * 0.05,
                    child: IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(
                        Icons.arrow_back,
                        color: const Color(0xFF46A7F4),
                        size: _getResponsiveIconSize(context),
                      ),
                    ),
                  ),
                  if (controller.currentStep == 1)
                    Positioned(
                      top: statusBarTop + 6,
                      right: MediaQuery.of(context).size.width * 0.05,
                      child: IconButton(
                        onPressed: () {
                          // TODO: Implement history functionality
                        },
                        icon: Icon(
                          Icons.history,
                          color: const Color(0xFF46A7F4),
                          size: _getResponsiveIconSize(context),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      _getResponsiveHorizontalPadding(context),
                      8,
                      _getResponsiveHorizontalPadding(context),
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: statusBarTop),
                        Center(
                          child: SizedBox(
                            height: _getResponsiveImageHeight(context),
                            child: Image.asset(
                              _getImageForStep(controller.currentStep),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.fromLTRB(
                              _getResponsiveContainerPadding(context),
                              _getResponsiveContainerPadding(context),
                              _getResponsiveContainerPadding(context),
                              0,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(
                                _getResponsiveBorderRadius(context),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Text(
                                    'Daftar Peternak Baru',
                                    style: TextStyle(
                                      fontSize:
                                          _getResponsiveTitleFontSize(context),
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF121212),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: _StepHeader(
                                    currentStep: controller.currentStep,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Expanded(
                                  child: _buildStepContent(controller),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 16, bottom: 20),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Visibility(
                                        visible: controller.currentStep > 1,
                                        maintainSize: true,
                                        maintainAnimation: true,
                                        maintainState: true,
                                        child: GestureDetector(
                                          onTap: controller.goToPreviousStep,
                                          child: Container(
                                            width: _getResponsiveButtonSize(
                                                context),
                                            height: _getResponsiveButtonSize(
                                                context),
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  Color(0xFF2196F3),
                                                  Color(0xFFB2DDFF),
                                                  Color(0xFFE9F5FF),
                                                ],
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.arrow_back,
                                              color: Colors.white,
                                              size: _getResponsiveIconSize(
                                                  context),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (controller.currentStep < 6) ...[
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              const TextSpan(
                                                text: 'Langkah ',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              TextSpan(
                                                text:
                                                    '${controller.currentStep}',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const TextSpan(
                                                text: ' dari ',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const TextSpan(
                                                text: '6',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: controller.isCurrentStepValid()
                                              ? controller.goToNextStep
                                              : null,
                                          child: Container(
                                            width: _getResponsiveButtonSize(
                                                context),
                                            height: _getResponsiveButtonSize(
                                                context),
                                            decoration: BoxDecoration(
                                              gradient: controller
                                                      .isCurrentStepValid()
                                                  ? const LinearGradient(
                                                      begin: Alignment.topRight,
                                                      end: Alignment.bottomLeft,
                                                      colors: [
                                                        Color(0xFF2196F3),
                                                        Color(0xFFB2DDFF),
                                                        Color(0xFFE9F5FF),
                                                      ],
                                                    )
                                                  : null,
                                              color: controller
                                                      .isCurrentStepValid()
                                                  ? null
                                                  : const Color(0xFFD5D5D5),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.arrow_forward,
                                              color: Colors.white,
                                              size: _getResponsiveIconSize(
                                                  context),
                                            ),
                                          ),
                                        ),
                                      ] else ...[
                                        Expanded(
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(left: 20),
                                            child: GestureDetector(
                                              onTap: controller
                                                      .isAgreementChecked
                                                  ? () {
                                                      // TODO: Tambah action setelah selesai
                                                      Get.snackbar(
                                                        'Sukses',
                                                        'Data berhasil diverifikasi.',
                                                        snackPosition:
                                                            SnackPosition
                                                                .BOTTOM,
                                                        backgroundColor:
                                                            const Color(
                                                                0xFF09AB00),
                                                        colorText: Colors.white,
                                                      );
                                                    }
                                                  : null,
                                              child: Container(
                                                height: 50,
                                                decoration: BoxDecoration(
                                                  color: controller
                                                          .isAgreementChecked
                                                      ? const Color(0xFF2196F3)
                                                      : const Color(0xFFD5D5D5),
                                                  borderRadius:
                                                      BorderRadius.circular(25),
                                                ),
                                                alignment: Alignment.center,
                                                child: const Text(
                                                  'Selesai',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      init: RegisterContactVerificationController(
        service: ContactVerificationService(),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final int currentStep;
  const _StepHeader({required this.currentStep});

  static const Color _currentColor = Color(0xFFFFAE00);
  static const Color _completedColor = Color(0xFF09AB00);
  static const Color _inactiveBorderColor = Color(0xFF848484);
  static const Color _inactiveTextColor = Color(0xFF848484);

  static const List<String> stepLabels = [
    'Verifikasi Kontak',
    'Unggah Foto',
    'Data Diri',
    'Data Kandang',
    'Dokumen',
    'Jaminan',
  ];

  int _getDisplayedStepNumber(int displayIndex) {
    final startIndex = currentStep <= 3 ? 0 : 3;
    return startIndex + displayIndex + 1;
  }

  Color _getStepColor(int stepNum) {
    if (stepNum == currentStep) {
      return _currentColor;
    } else if (stepNum < currentStep) {
      return _completedColor;
    }
    return _inactiveBorderColor;
  }

  Color _getLineColor(int stepNum) {
    if (stepNum < currentStep) {
      return _completedColor;
    }
    if (stepNum == currentStep) {
      return _currentColor;
    }
    return _inactiveTextColor;
  }

  Color _getTextColor(int stepNum) {
    if (stepNum == currentStep) {
      return _currentColor;
    }
    if (stepNum < currentStep) {
      return _completedColor;
    }
    return _inactiveTextColor;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final labelFontSize = width < 400 ? 10.0 : (width < 600 ? 11.0 : 12.0);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final step1 = _getDisplayedStepNumber(0);
            final step2 = _getDisplayedStepNumber(1);
            final step3 = _getDisplayedStepNumber(2);

            return Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: width < 400 ? 12 : 18),
                      child: _StepCircle(
                        number: step1.toString(),
                        borderColor: _getStepColor(step1),
                        textColor: _getTextColor(step1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _DashedLine(color: _getLineColor(step1))),
                    SizedBox(width: width < 400 ? 30 : 40),
                    Expanded(child: _DashedLine(color: _getLineColor(step2))),
                    const SizedBox(width: 8),
                    Padding(
                      padding: EdgeInsets.only(right: width < 400 ? 12 : 18),
                      child: _StepCircle(
                        number: step3.toString(),
                        borderColor: _getStepColor(step3),
                        textColor: _getTextColor(step3),
                      ),
                    ),
                  ],
                ),
                Center(
                  child: _StepCircle(
                    number: step2.toString(),
                    borderColor: _getStepColor(step2),
                    textColor: _getTextColor(step2),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 24,
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    stepLabels[_getDisplayedStepNumber(0) - 1],
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: labelFontSize,
                      color: _getTextColor(_getDisplayedStepNumber(0)),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const Expanded(child: SizedBox()),
              Expanded(
                child: Center(
                  child: Text(
                    stepLabels[_getDisplayedStepNumber(1) - 1],
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: labelFontSize,
                      color: _getTextColor(_getDisplayedStepNumber(1)),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const Expanded(child: SizedBox()),
              Expanded(
                child: Center(
                  child: Text(
                    stepLabels[_getDisplayedStepNumber(2) - 1],
                    overflow: TextOverflow.visible,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: labelFontSize,
                      color: _getTextColor(_getDisplayedStepNumber(2)),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedLinePainter(color: color),
      size: const Size(double.infinity, 1),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 1.5;
    const dashSpace = 3.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;

    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset((startX + dashWidth).clamp(0, size.width), size.height / 2),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.number,
    required this.borderColor,
    required this.textColor,
  });

  final String number;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final size = width < 400 ? 26.0 : (width < 600 ? 28.0 : 30.0);
    final fontSize = width < 400 ? 11.0 : (width < 600 ? 12.0 : 13.0);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Text(
        number,
        style: TextStyle(
          fontSize: fontSize,
          color: textColor,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

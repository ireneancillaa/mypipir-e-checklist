import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/npwp_camera_controller.dart';
import '../widgets/ktp_camera_overlay_widgets.dart';

/// Screen untuk scan NPWP menggunakan camera
class NpwpCameraScreen extends StatelessWidget {
  final String title;

  const NpwpCameraScreen({super.key, this.title = 'Scan NPWP'});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NpwpCameraController>(
      init: NpwpCameraController(),
      builder: (controller) {
        final mediaQuery = MediaQuery.of(context);
        final screenSize = mediaQuery.size;
        final availableHeight =
            screenSize.height - kToolbarHeight - mediaQuery.padding.top;

        controller.setLayoutConstraints(
          currentScreenSize: screenSize,
          availableHeight: availableHeight,
        );

        final cameraController = controller.cameraController;
        final initializeFuture = controller.initializeControllerFuture;

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            centerTitle: true,
            backgroundColor: const Color(0xFF2F90E3),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: !controller.isCameraInitialized ||
                  cameraController == null ||
                  initializeFuture == null
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [
                    FutureBuilder<void>(
                      future: initializeFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return CameraPreview(cameraController);
                        } else {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                      },
                    ),

                    Positioned.fill(
                      child: CustomPaint(
                        painter: FrameOverlayPainter(
                          frameSize: Size(
                              controller.frameWidth, controller.frameHeight),
                          framePosition:
                              Offset(controller.frameLeft, controller.frameTop),
                        ),
                      ),
                    ),

                    Positioned(
                      top: controller.frameTop,
                      left: controller.frameLeft,
                      width: controller.frameWidth,
                      height: controller.frameHeight,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: GridOverlayPainter(
                                frameColor: controller.frameColor,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: controller.frameColor, width: 3),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Stack(
                              children: [
                                KtpCornerIndicator(
                                  isTop: true,
                                  isLeft: true,
                                  color: controller.frameColor,
                                  top: 10,
                                  left: 10,
                                ),
                                KtpCornerIndicator(
                                  isTop: true,
                                  isLeft: false,
                                  color: controller.frameColor,
                                  top: 10,
                                  right: 10,
                                ),
                                KtpCornerIndicator(
                                  isTop: false,
                                  isLeft: true,
                                  color: controller.frameColor,
                                  bottom: 10,
                                  left: 10,
                                ),
                                KtpCornerIndicator(
                                  isTop: false,
                                  isLeft: false,
                                  color: controller.frameColor,
                                  bottom: 10,
                                  right: 10,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Capture button
                    Positioned(
                      bottom: 30,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: FloatingActionButton(
                          onPressed: controller.canCapture
                              ? controller.captureImage
                              : null,
                          backgroundColor: controller.canCapture
                              ? const Color(0xFF2F90E3)
                              : Colors.grey,
                          shape: const CircleBorder(),
                          child: const Icon(Icons.camera_alt,
                              size: 28, color: Colors.white),
                        ),
                      ),
                    ),

                    Positioned(
                      bottom: 120,
                      left: 20,
                      right: 20,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  controller.isNpwpDetected
                                      ? '✓ Nomor NPWP Terdeteksi!'
                                      : '⚠ Posisikan NPWP lebih jelas',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: controller.isNpwpDetected
                                        ? const Color(0xFF09AB00)
                                        : Colors.orange,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Tekan tombol kamera untuk mengambil foto',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

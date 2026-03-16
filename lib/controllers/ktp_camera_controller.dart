import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

import '../services/ktp_extraction_service.dart';

class KtpCameraController extends GetxController {
  final KtpExtractionService _ktpService = KtpExtractionService();

  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;

  bool isCameraInitialized = false;
  bool isCameraBusy = false;
  bool isCaptureInProgress = false;
  bool isAnalyzing = false;
  bool isKtpDetected = false;
  Color frameColor = const Color(0xFF2F90E3);

  int _consecutiveValidDetections = 0;
  int _consecutiveInvalidDetections = 0;
  static const int _validThreshold = 2;
  static const int _invalidThreshold = 3;
  DateTime? _lastValidDetectedAt;
  static const int _greenGraceMs = 1200;

  double frameWidth = 0;
  double frameHeight = 0;
  double frameLeft = 0;
  double frameTop = 0;
  Size screenSize = Size.zero;
  Size bodySize = Size.zero;

  bool isStreamRunning = false;
  static const int _streamAnalysisIntervalMs = 180;
  DateTime? _lastAnalysisTime;
  String detectionDebug = '';

  CameraController? get cameraController => _cameraController;
  Future<void>? get initializeControllerFuture => _initializeControllerFuture;
  bool get canCapture => !isCaptureInProgress && isKtpDetected;

  @override
  void onReady() {
    super.onReady();
    initializeCamera();
  }

  void setLayoutConstraints({
    required Size currentScreenSize,
    required double availableHeight,
  }) {
    screenSize = currentScreenSize;
    bodySize = Size(currentScreenSize.width, availableHeight);

    const frameAspectRatio = 3.37 / 2.125;
    frameHeight = bodySize.width / frameAspectRatio;
    frameLeft = 20;
    frameWidth = bodySize.width - 40;
    frameTop = availableHeight * 0.2;
  }

  Future<void> startAnalysis() async {
    final controller = _cameraController;
    if (controller == null ||
        isStreamRunning ||
        !controller.value.isInitialized) {
      return;
    }

    try {
      await controller.startImageStream(analyzeFrameFromStream);
      isStreamRunning = true;
      debugPrint('Image stream analysis started');
    } catch (e) {
      debugPrint('Failed to start image stream: $e');
    }
  }

  Future<void> stopAnalysis() async {
    if (!isStreamRunning) return;

    final controller = _cameraController;
    if (controller == null) {
      isStreamRunning = false;
      return;
    }

    try {
      await controller.stopImageStream();
    } catch (_) {}

    isStreamRunning = false;
  }

  Future<void> analyzeFrameFromStream(CameraImage cameraImage) async {
    final now = DateTime.now();
    if (_lastAnalysisTime != null &&
        now.difference(_lastAnalysisTime!).inMilliseconds <
            _streamAnalysisIntervalMs) {
      return;
    }
    _lastAnalysisTime = now;

    if (isAnalyzing ||
        isCaptureInProgress ||
        isCameraBusy ||
        !isCameraInitialized) {
      return;
    }

    isAnalyzing = true;

    try {
      final inputImage = buildInputImage(cameraImage);
      if (inputImage == null) {
        detectionDebug = 'Format camera tidak didukung';
        update();
        return;
      }

      final isValid = await _ktpService.detectNikFromInputImage(inputImage);

      if (isValid) {
        _lastValidDetectedAt = DateTime.now();
      }

      if (isValid) {
        _consecutiveValidDetections++;
        _consecutiveInvalidDetections = 0;
      } else {
        _consecutiveInvalidDetections++;
        _consecutiveValidDetections = 0;
      }

      final debug = 'NIK: ${isValid ? "✓" : "✗"} '
          '[${_consecutiveValidDetections > 0 ? _consecutiveValidDetections : _consecutiveInvalidDetections}]';

      var shouldUpdateState = false;
      var newDetectionState = isKtpDetected;

      if (_consecutiveValidDetections >= _validThreshold && !isKtpDetected) {
        newDetectionState = true;
        shouldUpdateState = true;
      } else if (_consecutiveInvalidDetections >= _invalidThreshold &&
          (isKtpDetected || frameColor != const Color(0xFFE53935))) {
        final recentlyValid = _lastValidDetectedAt != null &&
            DateTime.now().difference(_lastValidDetectedAt!).inMilliseconds <
                _greenGraceMs;

        if (!recentlyValid) {
          newDetectionState = false;
          shouldUpdateState = true;
        }
      }

      if (shouldUpdateState) {
        isKtpDetected = newDetectionState;
        frameColor = newDetectionState
            ? const Color(0xFF09AB00)
            : const Color(0xFFE53935);
      }

      detectionDebug = debug;
      update();

      debugPrint(
          'KTP Detection: $debug - State: ${isKtpDetected ? "GREEN" : "RED"}');
    } catch (e) {
      debugPrint('Error analyzing frame: $e');
      detectionDebug = 'Error analyzing...';
      update();
    } finally {
      isAnalyzing = false;
    }
  }

  InputImage? buildInputImage(CameraImage cameraImage) {
    try {
      final controller = _cameraController;
      if (controller == null) return null;

      final rotation = InputImageRotationValue.fromRawValue(
              controller.description.sensorOrientation) ??
          InputImageRotation.rotation0deg;

      if (Platform.isAndroid) {
        if (cameraImage.planes.length < 3) return null;
        final bytes = yuv420ToNv21(cameraImage);
        return InputImage.fromBytes(
          bytes: bytes,
          metadata: InputImageMetadata(
            size: Size(
                cameraImage.width.toDouble(), cameraImage.height.toDouble()),
            rotation: rotation,
            format: InputImageFormat.nv21,
            bytesPerRow: cameraImage.planes.first.bytesPerRow,
          ),
        );
      }

      if (Platform.isIOS) {
        final plane = cameraImage.planes.first;
        return InputImage.fromBytes(
          bytes: plane.bytes,
          metadata: InputImageMetadata(
            size: Size(
                cameraImage.width.toDouble(), cameraImage.height.toDouble()),
            rotation: rotation,
            format: InputImageFormat.bgra8888,
            bytesPerRow: plane.bytesPerRow,
          ),
        );
      }

      return null;
    } catch (e) {
      debugPrint('Error building InputImage: $e');
      return null;
    }
  }

  Uint8List yuv420ToNv21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final nv21 = Uint8List(width * height + (width * height ~/ 2));
    var index = 0;

    for (var y = 0; y < height; y++) {
      final yRowOffset = y * yPlane.bytesPerRow;
      for (var x = 0; x < width; x++) {
        nv21[index++] = yPlane.bytes[yRowOffset + x];
      }
    }

    final uvWidth = width ~/ 2;
    final uvHeight = height ~/ 2;
    for (var y = 0; y < uvHeight; y++) {
      final uRowOffset = y * uPlane.bytesPerRow;
      final vRowOffset = y * vPlane.bytesPerRow;
      for (var x = 0; x < uvWidth; x++) {
        final uIndex = uRowOffset + (x * uPlane.bytesPerPixel!);
        final vIndex = vRowOffset + (x * vPlane.bytesPerPixel!);
        nv21[index++] = vPlane.bytes[vIndex];
        nv21[index++] = uPlane.bytes[uIndex];
      }
    }

    return nv21;
  }

  Future<void> initializeCamera() async {
    try {
      debugPrint('Starting camera initialization...');

      List<CameraDescription> cameras = [];
      try {
        cameras = await availableCameras().timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw TimeoutException('Camera lookup timeout'),
        );
      } catch (e) {
        debugPrint('Error getting cameras: $e');
        Get.snackbar(
          'Error',
          'Tidak dapat mengakses kamera: ${e.toString()}',
          duration: const Duration(seconds: 3),
        );
        Get.back();
        return;
      }

      if (cameras.isEmpty) {
        debugPrint('No cameras available');
        Get.snackbar('Error', 'Tidak ada kamera tersedia');
        Get.back();
        return;
      }

      debugPrint('Found ${cameras.length} camera(s)');
      final firstCamera = cameras.first;

      try {
        final controller = CameraController(
          firstCamera,
          ResolutionPreset.veryHigh,
          enableAudio: false,
          imageFormatGroup: Platform.isIOS
              ? ImageFormatGroup.bgra8888
              : ImageFormatGroup.yuv420,
        );

        _cameraController = controller;

        debugPrint('Initializing camera controller...');
        _initializeControllerFuture = controller.initialize().timeout(
              const Duration(seconds: 15),
              onTimeout: () =>
                  throw TimeoutException('Camera initialization timeout'),
            );

        await _initializeControllerFuture;

        if (isClosed) return;

        debugPrint('Camera initialized successfully');
        isCameraInitialized = true;
        update();
        await startAnalysis();
      } catch (e) {
        debugPrint('Error initializing camera controller: $e');
        Get.snackbar(
          'Error',
          'Gagal menginisialisasi kamera: ${e.toString()}',
          duration: const Duration(seconds: 3),
        );
        Get.back();
      }
    } catch (e) {
      debugPrint('Unexpected error in camera initialization: $e');
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        duration: const Duration(seconds: 3),
      );
      Get.back();
    }
  }

  Future<void> takePicture() async {
    if (isCaptureInProgress || isCameraBusy) return;

    await stopAnalysis();

    isCaptureInProgress = true;
    update();

    try {
      final initializeFuture = _initializeControllerFuture;
      final controller = _cameraController;
      if (initializeFuture == null || controller == null) {
        throw Exception('Camera belum siap');
      }

      await initializeFuture;

      late XFile image;
      try {
        isCameraBusy = true;
        image = await controller.takePicture().timeout(
              const Duration(seconds: 5),
              onTimeout: () => throw TimeoutException('Capture timeout'),
            );
      } on CameraException catch (e) {
        debugPrint('Camera exception during capture: ${e.description}');
        throw Exception('Gagal mengambil foto: ${e.description}');
      } finally {
        isCameraBusy = false;
      }

      debugPrint('Picture taken: ${image.path}');

      final croppedImage = await cropCapturedImage(File(image.path));
      Get.back(result: croppedImage);
    } catch (e) {
      debugPrint('Error taking picture: $e');
      Get.snackbar('Error', 'Gagal mengambil foto: ${e.toString()}');

      isCaptureInProgress = false;
      update();

      if (isCameraInitialized) {
        await startAnalysis();
      }
    }
  }

  Future<File> cropCapturedImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final decodedImage = img.decodeImage(bytes);

      if (decodedImage == null) {
        throw Exception('Failed to decode image');
      }

      final imgWidth = decodedImage.width.toDouble();
      final imgHeight = decodedImage.height.toDouble();

      final previewSize = _cameraController?.value.previewSize;
      if (previewSize == null) {
        throw Exception('Preview size not available');
      }

      final scaleX = imgWidth / screenSize.width;
      final scaleY = imgHeight / bodySize.height;

      var cropX = (frameLeft * scaleX).toInt().clamp(0, decodedImage.width - 1);
      var cropY = (frameTop * scaleY).toInt().clamp(0, decodedImage.height - 1);
      var cropWidth = (frameWidth * scaleX).toInt();
      var cropHeight = (frameHeight * scaleY).toInt();

      if (cropX + cropWidth > decodedImage.width) {
        cropWidth = decodedImage.width - cropX;
      }
      if (cropY + cropHeight > decodedImage.height) {
        cropHeight = decodedImage.height - cropY;
      }

      debugPrint('Original image: ${decodedImage.width}x${decodedImage.height}');
      debugPrint(
          'Crop area: x=$cropX, y=$cropY, width=$cropWidth, height=$cropHeight');

      final croppedImage = img.copyCrop(
        decodedImage,
        x: cropX,
        y: cropY,
        width: cropWidth,
        height: cropHeight,
      );

      final croppedBytes = img.encodeJpg(croppedImage, quality: 95);

      final tempDir = await getTempDirectory();
      final croppedFile = File(
          '${tempDir.path}/ktp_cropped_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await croppedFile.writeAsBytes(croppedBytes);

      try {
        await imageFile.delete();
      } catch (_) {}

      return croppedFile;
    } catch (e) {
      debugPrint('Error cropping image: $e');
      return imageFile;
    }
  }

  Future<Directory> getTempDirectory() async {
    return Directory.systemTemp;
  }

  @override
  void onClose() {
    stopAnalysis();
    _cameraController?.dispose();
    super.onClose();
  }
}

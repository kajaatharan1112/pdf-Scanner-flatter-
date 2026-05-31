import 'package:camera/camera.dart' as camera;
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ScanFlashMode { off, torch }

class ScannerState {
  const ScannerState({
    this.capturedImagePath,
    this.flashMode = ScanFlashMode.off,
    this.isCapturing = false,
  });

  final String? capturedImagePath;
  final ScanFlashMode flashMode;
  final bool isCapturing;

  bool get hasCapture => capturedImagePath != null;

  ScannerState copyWith({
    String? capturedImagePath,
    ScanFlashMode? flashMode,
    bool? isCapturing,
    bool clearCapture = false,
  }) =>
      ScannerState(
        capturedImagePath:
            clearCapture ? null : capturedImagePath ?? this.capturedImagePath,
        flashMode: flashMode ?? this.flashMode,
        isCapturing: isCapturing ?? this.isCapturing,
      );
}

class ScannerNotifier extends Notifier<ScannerState> {
  @override
  ScannerState build() => const ScannerState();

  void setCapturedImage(String path) {
    state = state.copyWith(capturedImagePath: path);
  }

  void retake() {
    state = state.copyWith(clearCapture: true);
  }

  Future<void> toggleFlash(camera.CameraController controller) async {
    final next = state.flashMode == ScanFlashMode.off
        ? ScanFlashMode.torch
        : ScanFlashMode.off;
    state = state.copyWith(flashMode: next);
    await controller.setFlashMode(
      next == ScanFlashMode.torch
          ? camera.FlashMode.torch
          : camera.FlashMode.off,
    );
  }

  void setCapturing(bool value) {
    state = state.copyWith(isCapturing: value);
  }

  void reset() {
    state = const ScannerState();
  }
}

final scannerProvider =
    NotifierProvider<ScannerNotifier, ScannerState>(ScannerNotifier.new);

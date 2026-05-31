import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../core/widgets/primary_button.dart';
import '../provider/scanner_provider.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _hasPermission = false;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    setState(() => _isInitializing = true);

    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() {
        _hasPermission = false;
        _isInitializing = false;
      });
      return;
    }

    _cameras = await availableCameras();
    if (_cameras.isEmpty) {
      setState(() => _isInitializing = false);
      return;
    }

    final controller = CameraController(
      _cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await controller.initialize();
    if (!mounted) return;

    _cameraController = controller;
    setState(() {
      _hasPermission = true;
      _isInitializing = false;
    });
  }

  Future<void> _capture() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    if (controller.value.isTakingPicture) return;

    ref.read(scannerProvider.notifier).setCapturing(true);

    try {
      final file = await controller.takePicture();
      ref.read(scannerProvider.notifier).setCapturedImage(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }
    } finally {
      ref.read(scannerProvider.notifier).setCapturing(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scannerProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_isInitializing)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else if (!_hasPermission)
            _PermissionDeniedWidget(onSettings: openAppSettings)
          else if (scanState.hasCapture)
            _CapturePreview(
              imagePath: scanState.capturedImagePath!,
              onRetake: () => ref.read(scannerProvider.notifier).retake(),
              onProcess: () => context.push(
                AppRoutes.processing,
                extra: scanState.capturedImagePath,
              ),
            )
          else
            _CameraPreviewWidget(
              controller: _cameraController!,
              flashMode: scanState.flashMode,
              isCapturing: scanState.isCapturing,
              onCapture: _capture,
              onToggleFlash: () => ref
                  .read(scannerProvider.notifier)
                  .toggleFlash(_cameraController!),
              onClose: () => context.pop(),
            ),
        ],
      ),
    );
  }
}

class _CameraPreviewWidget extends StatelessWidget {
  const _CameraPreviewWidget({
    required this.controller,
    required this.flashMode,
    required this.isCapturing,
    required this.onCapture,
    required this.onToggleFlash,
    required this.onClose,
  });

  final CameraController controller;
  final ScanFlashMode flashMode;
  final bool isCapturing;
  final VoidCallback onCapture;
  final VoidCallback onToggleFlash;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: CameraPreview(controller)),
        _ScanOverlay(),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: onClose,
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                    Text(
                      AppStrings.scanTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      onPressed: onToggleFlash,
                      icon: Icon(
                        flashMode == ScanFlashMode.torch
                            ? Icons.flash_on_rounded
                            : Icons.flash_off_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  AppStrings.positionDocument,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: GestureDetector(
                  onTap: isCapturing ? null : onCapture,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          isCapturing ? Colors.white70 : Colors.white,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 4,
                      ),
                    ),
                    child: isCapturing
                        ? const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 3,
                            ),
                          )
                        : null,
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

class _ScanOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _ScanFramePainter()),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.scanBorder
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const margin = 40.0;
    const cornerLength = 30.0;
    final rect = Rect.fromLTRB(margin, size.height * 0.15,
        size.width - margin, size.height * 0.75);

    // Dim overlay
    final dimPaint = Paint()..color = Colors.black38;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), dimPaint);

    // Clear the document area
    canvas.drawRect(rect, Paint()..blendMode = BlendMode.clear);

    // Corner brackets
    final tl = rect.topLeft;
    final tr = rect.topRight;
    final bl = rect.bottomLeft;
    final br = rect.bottomRight;

    void drawCorner(Offset corner, double dx, double dy) {
      canvas.drawLine(corner, corner.translate(dx, 0), paint);
      canvas.drawLine(corner, corner.translate(0, dy), paint);
    }

    drawCorner(tl, cornerLength, cornerLength);
    drawCorner(tr, -cornerLength, cornerLength);
    drawCorner(bl, cornerLength, -cornerLength);
    drawCorner(br, -cornerLength, -cornerLength);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _CapturePreview extends StatelessWidget {
  const _CapturePreview({
    required this.imagePath,
    required this.onRetake,
    required this.onProcess,
  });

  final String imagePath;
  final VoidCallback onRetake;
  final VoidCallback onProcess;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.file(
            File(imagePath),
            fit: BoxFit.cover,
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
                child: Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: AppStrings.retake,
                        onPressed: onRetake,
                        isOutlined: true,
                        icon: Icons.refresh_rounded,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Process',
                        onPressed: onProcess,
                        icon: Icons.auto_fix_high_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

}

class _PermissionDeniedWidget extends StatelessWidget {
  const _PermissionDeniedWidget({required this.onSettings});
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt_outlined,
                size: 64, color: Colors.white54),
            const SizedBox(height: 16),
            const Text(
              AppStrings.cameraPermissionDenied,
              style: TextStyle(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              AppStrings.cameraPermissionMessage,
              style: TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onSettings,
              child: const Text(AppStrings.openSettings),
            ),
          ],
        ),
      ),
    );
  }
}

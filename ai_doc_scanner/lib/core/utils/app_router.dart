import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/scanner/ui/scanner_screen.dart';
import '../../features/scanner/ui/ocr_processing_screen.dart';
import '../../features/preview/ui/preview_screen.dart';
import '../../features/preview/ui/pdf_viewer_screen.dart';
import '../../features/splash/ui/splash_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/home';
  static const scanner = '/scanner';
  static const processing = '/processing';
  static const preview = '/preview';
  static const pdfViewer = '/pdf-viewer';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (_, state) => _fadeTransition(state, const HomeScreen()),
    ),
    GoRoute(
      path: AppRoutes.scanner,
      pageBuilder: (_, state) =>
          _slideTransition(state, const ScannerScreen()),
    ),
    GoRoute(
      path: AppRoutes.processing,
      builder: (_, state) {
        final imagePath = state.extra as String;
        return OcrProcessingScreen(imagePath: imagePath);
      },
    ),
    GoRoute(
      path: AppRoutes.preview,
      pageBuilder: (_, state) =>
          _fadeTransition(state, const PreviewScreen()),
    ),
    GoRoute(
      path: AppRoutes.pdfViewer,
      builder: (_, state) {
        final pdfPath = state.extra as String;
        return PdfViewerScreen(pdfPath: pdfPath);
      },
    ),
  ],
);

Page<void> _fadeTransition(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (_, animation, __, c) =>
          FadeTransition(opacity: animation, child: c),
    );

Page<void> _slideTransition(GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (_, animation, __, c) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: c,
      ),
    );

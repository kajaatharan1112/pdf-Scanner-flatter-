import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/services/pdf_service.dart';
import '../../../core/widgets/animated_page_wrapper.dart';
import '../../../core/widgets/loading_widget.dart';

class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({super.key, required this.pdfPath});
  final String pdfPath;

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  bool _isSharing = false;

  Future<void> _share() async {
    setState(() => _isSharing = true);
    try {
      await PdfService.instance.sharePdf(widget.pdfPath);
    } catch (e) {
      if (mounted) context.showSnack(AppStrings.pdfShareFailed, isError: true);
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = File(widget.pdfPath);

    return AnimatedPageWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.pdfViewerTitle),
          actions: [
            if (_isSharing)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                onPressed: _share,
                icon: const Icon(Icons.share_rounded),
                tooltip: AppStrings.sharePdf,
              ),
          ],
        ),
        body: FutureBuilder<bool>(
          future: file.exists(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const LoadingWidget(message: 'Loading PDF...');
            }
            if (snapshot.data == false) {
              return const Center(child: Text('PDF file not found.'));
            }
            return PdfPreview(
              build: (_) => file.readAsBytes(),
              allowPrinting: true,
              allowSharing: true,
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
              pdfFileName: widget.pdfPath.split('/').last,
            );
          },
        ),
      ),
    );
  }
}

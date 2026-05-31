import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/pdf_service.dart';
import '../../../core/services/storage_service.dart';
import '../../ocr/models/ocr_result.dart';
import '../../pdf_export/models/document_model.dart';
import '../../home/provider/home_provider.dart';

class PreviewState {
  const PreviewState({
    this.pages = const [],
    this.imagePaths = const [],
    this.title = 'Document',
    this.isSaving = false,
    this.savedPdfPath,
    this.error,
  });

  final List<String> pages;
  final List<String> imagePaths;
  final String title;
  final bool isSaving;
  final String? savedPdfPath;
  final String? error;

  bool get hasSaved => savedPdfPath != null;

  PreviewState copyWith({
    List<String>? pages,
    List<String>? imagePaths,
    String? title,
    bool? isSaving,
    String? savedPdfPath,
    String? error,
    bool clearError = false,
    bool clearPdf = false,
  }) =>
      PreviewState(
        pages: pages ?? this.pages,
        imagePaths: imagePaths ?? this.imagePaths,
        title: title ?? this.title,
        isSaving: isSaving ?? this.isSaving,
        savedPdfPath: clearPdf ? null : savedPdfPath ?? this.savedPdfPath,
        error: clearError ? null : error ?? this.error,
      );
}

class PreviewNotifier extends Notifier<PreviewState> {
  @override
  PreviewState build() => const PreviewState();

  void addPage(OcrResult result) {
    state = state.copyWith(
      pages: [...state.pages, result.correctedText],
      imagePaths: [...state.imagePaths, result.imagePath],
    );
  }

  void updatePage(int index, String text) {
    final updated = List<String>.from(state.pages);
    updated[index] = text;
    state = state.copyWith(pages: updated);
  }

  void setTitle(String title) {
    state = state.copyWith(title: title.isEmpty ? 'Document' : title);
  }

  void reset() {
    state = const PreviewState();
  }

  Future<void> saveAsPdf(WidgetRef ref) async {
    if (state.pages.isEmpty) return;
    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final pdfPath = await PdfService.instance.generatePdf(
        title: state.title,
        pages: state.pages,
        imagePaths: state.imagePaths,
      );

      final doc = DocumentModel(
        id: const Uuid().v4(),
        title: state.title,
        pages: state.pages,
        imagePaths: state.imagePaths,
        pdfPath: pdfPath,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        pageCount: state.pages.length,
      );

      await StorageService.instance.saveDocument(doc);
      ref.read(homeProvider.notifier).refresh();

      state = state.copyWith(isSaving: false, savedPdfPath: pdfPath);
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to generate PDF: $e',
      );
    }
  }
}

final previewProvider =
    NotifierProvider<PreviewNotifier, PreviewState>(PreviewNotifier.new);

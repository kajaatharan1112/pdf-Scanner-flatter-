import 'dart:io';
import '../../../core/services/storage_service.dart';
import '../../pdf_export/models/document_model.dart';

class DocumentRepository {
  const DocumentRepository();

  List<DocumentModel> getAll() => StorageService.instance.getAllDocuments();

  DocumentModel? getById(String id) => StorageService.instance.getDocument(id);

  Future<void> save(DocumentModel document) =>
      StorageService.instance.saveDocument(document);

  Future<void> update(DocumentModel document) =>
      StorageService.instance.updateDocument(document);

  Future<void> delete(String id) async {
    final doc = StorageService.instance.getDocument(id);
    if (doc != null) {
      // Clean up files
      for (final path in doc.imagePaths) {
        try {
          final f = File(path);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
      try {
        final pdf = File(doc.pdfPath);
        if (await pdf.exists()) await pdf.delete();
      } catch (_) {}
    }
    await StorageService.instance.deleteDocument(id);
  }

  List<DocumentModel> search(String query) {
    if (query.trim().isEmpty) return getAll();
    final q = query.toLowerCase();
    return getAll()
        .where((d) =>
            d.title.toLowerCase().contains(q) ||
            d.pages.any((p) => p.toLowerCase().contains(q)))
        .toList();
  }
}

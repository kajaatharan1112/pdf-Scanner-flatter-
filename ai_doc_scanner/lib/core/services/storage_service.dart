import 'package:hive_flutter/hive_flutter.dart';
import '../../features/pdf_export/models/document_model.dart';
import '../constants/app_constants.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  late final Box<DocumentModel> _documentsBox;
  late final Box<dynamic> _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(DocumentModelAdapter());
    _documentsBox = await Hive.openBox<DocumentModel>(AppConstants.documentsBox);
    _settingsBox = await Hive.openBox(AppConstants.settingsBox);
  }

  // Documents CRUD
  List<DocumentModel> getAllDocuments() {
    final docs = _documentsBox.values.toList();
    docs.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return docs;
  }

  DocumentModel? getDocument(String id) =>
      _documentsBox.values.cast<DocumentModel?>().firstWhere(
            (d) => d?.id == id,
            orElse: () => null,
          );

  Future<void> saveDocument(DocumentModel document) async {
    await _documentsBox.put(document.id, document);
  }

  Future<void> deleteDocument(String id) async {
    await _documentsBox.delete(id);
  }

  Future<void> updateDocument(DocumentModel document) async {
    await _documentsBox.put(document.id, document);
  }

  // Settings
  bool get isDarkMode =>
      _settingsBox.get(AppConstants.darkModeKey, defaultValue: false) as bool;

  Future<void> setDarkMode(bool value) async {
    await _settingsBox.put(AppConstants.darkModeKey, value);
  }
}

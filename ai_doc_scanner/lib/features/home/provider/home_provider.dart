import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pdf_export/models/document_model.dart';
import '../repository/document_repository.dart';

final documentRepositoryProvider = Provider((_) => const DocumentRepository());

class HomeNotifier extends Notifier<List<DocumentModel>> {
  @override
  List<DocumentModel> build() {
    return ref.read(documentRepositoryProvider).getAll();
  }

  void refresh() {
    state = ref.read(documentRepositoryProvider).getAll();
  }

  void search(String query) {
    state = ref.read(documentRepositoryProvider).search(query);
  }

  Future<void> delete(String id) async {
    await ref.read(documentRepositoryProvider).delete(id);
    refresh();
  }

  Future<void> rename(String id, String newTitle) async {
    final repo = ref.read(documentRepositoryProvider);
    final doc = repo.getById(id);
    if (doc == null) return;
    await repo.update(doc.copyWith(title: newTitle, updatedAt: DateTime.now()));
    refresh();
  }
}

final homeProvider =
    NotifierProvider<HomeNotifier, List<DocumentModel>>(HomeNotifier.new);

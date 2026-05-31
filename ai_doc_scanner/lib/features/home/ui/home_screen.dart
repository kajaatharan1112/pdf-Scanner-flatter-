import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/services/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../core/widgets/animated_page_wrapper.dart';
import '../provider/home_provider.dart';
import '../../pdf_export/models/document_model.dart';
import '../../preview/provider/preview_provider.dart';
import '../../scanner/provider/scanner_provider.dart';
import 'widgets/document_card.dart';
import 'widgets/empty_state_widget.dart';
import 'widgets/search_bar_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    ref.read(homeProvider.notifier).search(query);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _isSearching = false);
    ref.read(homeProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(homeProvider);
    final isDark = ref.watch(themeProvider);

    return AnimatedPageWrapper(
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              _buildAppBar(isDark),
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: SearchBarWidget(
                    controller: _searchController,
                    onChanged: _onSearch,
                    onClear: _clearSearch,
                    isActive: _isSearching,
                    onTap: () => setState(() => _isSearching = true),
                  ),
                ),
              ),
              if (documents.isEmpty)
                const SliverFillRemaining(child: EmptyStateWidget())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => DocumentCard(
                        document: documents[index],
                        index: index,
                        onDelete: () => _confirmDelete(documents[index].id),
                        onRename: () => _showRenameDialog(
                            documents[index].id, documents[index].title),
                        onOpen: () => context.push(
                          AppRoutes.pdfViewer,
                          extra: documents[index].pdfPath,
                        ),
                      ),
                      childCount: documents.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
        floatingActionButton: _buildFab(context),
      ),
    );
  }

  SliverAppBar _buildAppBar(bool isDark) {
    return SliverAppBar(
      floating: true,
      snap: true,
      titleSpacing: 16,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.homeTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            '${ref.watch(homeProvider).length} documents',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => ref.read(themeProvider.notifier).toggle(),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey(isDark),
            ),
          ),
          tooltip: isDark ? AppStrings.lightMode : AppStrings.darkMode,
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showCaptureOptions(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Create'),
    )
        .animate()
        .scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          delay: 300.ms,
          duration: 400.ms,
          curve: Curves.elasticOut,
        );
  }

  Future<void> _showCaptureOptions(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.document_scanner_rounded),
                  title: const Text('Scan with camera'),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(scannerProvider.notifier).reset();
                    ref.read(previewProvider.notifier).reset();
                    this.context.push(AppRoutes.scanner);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image_rounded),
                  title: const Text('Upload image'),
                  onTap: () {
                    Navigator.pop(context);
                    _uploadImageFromDevice();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_rounded),
                  title: const Text('Upload PDF document'),
                  onTap: () {
                    Navigator.pop(context);
                    _uploadPdfFromDevice();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _uploadImageFromDevice() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: false,
    );
    if (result == null || result.files.single.path == null || !mounted) return;

    final sourcePath = result.files.single.path!;
    final ext = sourcePath.split('.').last.toLowerCase();
    final copiedPath = await _copyToAppStorage(
      sourcePath: sourcePath,
      fileName: 'imported_${DateTime.now().millisecondsSinceEpoch}.$ext',
    );
    if (!mounted) return;

    ref.read(scannerProvider.notifier).reset();
    ref.read(previewProvider.notifier).reset();
    context.push(AppRoutes.processing, extra: copiedPath);
  }

  Future<void> _uploadPdfFromDevice() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
      withData: false,
    );
    if (result == null || result.files.single.path == null || !mounted) return;

    final sourcePath = result.files.single.path!;
    final copiedPath = await _copyToAppStorage(
      sourcePath: sourcePath,
      fileName: 'document_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    if (!mounted) return;

    final now = DateTime.now();
    final title = result.files.single.name.replaceAll('.pdf', '');
    final document = DocumentModel(
      id: const Uuid().v4(),
      title: title.isEmpty ? 'Uploaded document' : title,
      pages: const ['Imported PDF'],
      imagePaths: const [],
      pdfPath: copiedPath,
      createdAt: now,
      updatedAt: now,
      pageCount: 1,
    );

    await ref.read(documentRepositoryProvider).save(document);
    ref.read(homeProvider.notifier).refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF uploaded successfully')),
    );
  }

  Future<String> _copyToAppStorage({
    required String sourcePath,
    required String fileName,
  }) async {
    final appDir = await getApplicationDocumentsDirectory();
    final importDir = Directory('${appDir.path}/imports');
    if (!await importDir.exists()) {
      await importDir.create(recursive: true);
    }
    final target = File('${importDir.path}/$fileName');
    await File(sourcePath).copy(target.path);
    return target.path;
  }

  Future<void> _confirmDelete(String id) async {
    final confirmed = await context.showConfirmDialog(
      title: AppStrings.deleteDocument,
      message: AppStrings.deleteConfirm,
      confirmLabel: AppStrings.delete,
      cancelLabel: AppStrings.cancel,
      isDestructive: true,
    );
    if (confirmed == true) {
      await ref.read(homeProvider.notifier).delete(id);
    }
  }

  Future<void> _showRenameDialog(String id, String currentTitle) async {
    final controller = TextEditingController(text: currentTitle);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(AppStrings.renameDocument),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: AppStrings.documentName,
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      await ref.read(homeProvider.notifier).rename(id, result.trim());
    }
    controller.dispose();
  }
}

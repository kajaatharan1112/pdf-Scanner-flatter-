import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../core/widgets/animated_page_wrapper.dart';
import '../../../core/widgets/primary_button.dart';
import '../provider/preview_provider.dart';
import '../../scanner/provider/scanner_provider.dart';

class PreviewScreen extends ConsumerStatefulWidget {
  const PreviewScreen({super.key});

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  int _currentPage = 0;
  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(previewProvider);

    if (state.pages.isEmpty) {
      return const Scaffold(
        body: Center(child: Text(AppStrings.errorNoText)),
      );
    }

    return AnimatedPageWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.previewTitle),
          actions: [
            TextButton.icon(
              onPressed: () => _addPage(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(AppStrings.addPage),
            ),
          ],
        ),
        body: Column(
          children: [
            if (state.pages.length > 1) _PageIndicator(
              current: _currentPage,
              total: state.pages.length,
            ),
            _GeminiChip().animate().fadeIn(delay: 200.ms),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: state.pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) => _PageContent(
                  pageIndex: i,
                  text: state.pages[i],
                  imagePath: i < state.imagePaths.length
                      ? state.imagePaths[i]
                      : null,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _BottomBar(
          isSaving: state.isSaving,
          onSave: () => _savePdf(context),
        ),
      ),
    );
  }

  Future<void> _addPage(BuildContext context) async {
    ref.read(scannerProvider.notifier).reset();
    context.push(AppRoutes.scanner);
  }

  Future<void> _savePdf(BuildContext context) async {
    await ref.read(previewProvider.notifier).saveAsPdf(ref);
    final state = ref.read(previewProvider);

    if (state.error != null && mounted) {
      context.showSnack(state.error!, isError: true);
      return;
    }
    if (state.savedPdfPath != null && mounted) {
      context.showSnack(AppStrings.pdfSaved);
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        context.go(AppRoutes.pdfViewer, extra: state.savedPdfPath);
      }
    }
  }
}

class _PageContent extends ConsumerWidget {
  const _PageContent({
    required this.pageIndex,
    required this.text,
    this.imagePath,
  });

  final int pageIndex;
  final String text;
  final String? imagePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imagePath != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(imagePath!),
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          _EditableTextCard(
            pageIndex: pageIndex,
            text: text,
            onChanged: (t) =>
                ref.read(previewProvider.notifier).updatePage(pageIndex, t),
          ),
        ],
      ),
    );
  }
}

class _EditableTextCard extends StatefulWidget {
  const _EditableTextCard({
    required this.pageIndex,
    required this.text,
    required this.onChanged,
  });

  final int pageIndex;
  final String text;
  final ValueChanged<String> onChanged;

  @override
  State<_EditableTextCard> createState() => _EditableTextCardState();
}

class _EditableTextCardState extends State<_EditableTextCard> {
  late final TextEditingController _controller;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _editing
              ? AppColors.primary
              : isDark
                  ? AppColors.dividerDark
                  : AppColors.dividerLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            onPressed: () => setState(() => _editing = !_editing),
            icon: Icon(_editing ? Icons.check_rounded : Icons.edit_rounded,
                size: 20),
            color: AppColors.primary,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            readOnly: !_editing,
            maxLines: null,
            onChanged: widget.onChanged,
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.6,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
          ),
        ],
      ),
    );
  }
}

class _GeminiChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    size: 14, color: AppColors.success),
                const SizedBox(width: 6),
                Text(
                  AppStrings.correctedBy,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.current, required this.total});
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Text(
            'Page ${current + 1} of $total',
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.isSaving, required this.onSave});
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.paddingOf(context).bottom + 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.dividerDark
                : AppColors.dividerLight,
          ),
        ),
      ),
      child: PrimaryButton(
        label: AppStrings.savePdf,
        onPressed: onSave,
        icon: Icons.picture_as_pdf_rounded,
        isLoading: isSaving,
        width: double.infinity,
      ),
    );
  }
}

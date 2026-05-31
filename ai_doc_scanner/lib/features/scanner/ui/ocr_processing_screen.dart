import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../features/ocr/services/ocr_pipeline_service.dart';
import '../../../features/preview/provider/preview_provider.dart';

class OcrProcessingScreen extends ConsumerStatefulWidget {
  const OcrProcessingScreen({super.key, required this.imagePath});
  final String imagePath;

  @override
  ConsumerState<OcrProcessingScreen> createState() =>
      _OcrProcessingScreenState();
}

class _OcrProcessingScreenState extends ConsumerState<OcrProcessingScreen> {
  OcrStep _currentStep = OcrStep.idle;
  bool _failed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _runPipeline();
  }

  Future<void> _runPipeline() async {
    setState(() {
      _currentStep = OcrStep.idle;
      _failed = false;
      _errorMessage = null;
    });

    try {
      final result = await OcrPipelineService.instance.run(
        imagePath: widget.imagePath,
        onStep: (step) {
          if (mounted) setState(() => _currentStep = step);
        },
      );

      if (!mounted) return;

      ref.read(previewProvider.notifier).addPage(result);
      context.go(AppRoutes.preview);
    } catch (e) {
      if (mounted) {
        setState(() {
          _failed = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildIcon(),
              const SizedBox(height: 40),
              Text(
                _failed
                    ? AppStrings.processingFailed
                    : AppStrings.processingTitle,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (!_failed) _buildSteps(),
              if (_failed) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage ?? AppStrings.errorGeneric,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.error,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.pop(),
                        child: const Text('Go Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _runPipeline,
                        child: const Text(AppStrings.retry),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: _failed
            ? AppColors.error.withOpacity(0.1)
            : AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Icon(
        _failed
            ? Icons.error_outline_rounded
            : _currentStep == OcrStep.done
                ? Icons.check_circle_outline_rounded
                : Icons.auto_fix_high_rounded,
        size: 48,
        color: _failed
            ? AppColors.error
            : _currentStep == OcrStep.done
                ? AppColors.success
                : AppColors.primary,
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 1500.ms, color: Colors.white24);
  }

  Widget _buildSteps() {
    final steps = [
      (OcrStep.compressing, AppStrings.stepCompressing, Icons.compress_rounded),
      (OcrStep.extracting, AppStrings.stepOcr, Icons.text_fields_rounded),
      (OcrStep.correcting, AppStrings.stepGemini, Icons.auto_awesome_rounded),
      (OcrStep.done, AppStrings.stepDone, Icons.check_circle_rounded),
    ];

    return Column(
      children: steps.asMap().entries.map((e) {
        final (step, label, icon) = e.value;
        final stepIndex = e.key;
        final currentIndex = steps.indexWhere((s) => s.$1 == _currentStep);
        final isDone = stepIndex < currentIndex ||
            _currentStep == OcrStep.done;
        final isActive = stepIndex == currentIndex;

        return _StepRow(
          label: label,
          icon: icon,
          isDone: isDone,
          isActive: isActive,
          index: stepIndex,
        );
      }).toList(),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.icon,
    required this.isDone,
    required this.isActive,
    required this.index,
  });

  final String label;
  final IconData icon;
  final bool isDone;
  final bool isActive;
  final int index;

  @override
  Widget build(BuildContext context) {
    final color = isDone
        ? AppColors.success
        : isActive
            ? AppColors.primary
            : Theme.of(context).brightness == Brightness.dark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isDone ? Icons.check_rounded : icon,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
            ),
          ),
          if (isActive)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: 100 * index)).fadeIn(duration: 300.ms);
  }
}

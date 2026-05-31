import '../../../core/services/gemini_service.dart';
import '../../../core/services/ocr_service.dart';
import '../models/ocr_result.dart';

enum OcrStep { idle, compressing, extracting, correcting, done, failed }

class OcrPipelineService {
  OcrPipelineService._();
  static final OcrPipelineService instance = OcrPipelineService._();

  Future<OcrResult> run({
    required String imagePath,
    void Function(OcrStep step)? onStep,
  }) async {
    try {
      onStep?.call(OcrStep.compressing);
      // OCR service handles compression + enhancement internally
      onStep?.call(OcrStep.extracting);
      final rawText = await OcrService.instance.extractText(imagePath);

      onStep?.call(OcrStep.correcting);
      final corrected = await GeminiService.instance.correctOcrText(rawText);

      onStep?.call(OcrStep.done);
      return OcrResult(
        rawText: rawText,
        correctedText: corrected,
        imagePath: imagePath,
      );
    } catch (e) {
      onStep?.call(OcrStep.failed);
      rethrow;
    }
  }
}

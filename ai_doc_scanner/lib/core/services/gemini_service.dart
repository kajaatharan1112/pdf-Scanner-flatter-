import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  GeminiService._();
  static final GeminiService instance = GeminiService._();

  static const _systemInstruction = '''
You are an OCR correction assistant.
Your job is to fix OCR extraction mistakes only.
Rules:
- Fix broken letters and words caused by OCR
- Remove unwanted spaces inserted by OCR
- Fix merged words (e.g. "hel lo" → "hello")
- Fix missing punctuation where obviously missing
- Fix duplicated words caused by scanning errors
- Fix incorrect line breaks
- Preserve paragraph structure and document formatting
- Keep proper names, numbers, dates, and codes unchanged
- Do NOT change the original meaning of the text
- Do NOT add new information or summaries
- Return ONLY the corrected text, nothing else
''';

  late final GenerativeModel _model = GenerativeModel(
    model: 'gemini-1.5-flash',
    apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
    systemInstruction: Content.system(_systemInstruction),
    generationConfig: GenerationConfig(
      maxOutputTokens: 2048,
      temperature: 0.1,
    ),
  );

  Future<String> correctOcrText(String rawText) async {
    if (rawText.trim().isEmpty) return rawText;

    try {
      final prompt =
          'Correct the following OCR-extracted text:\n\n$rawText';
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? rawText;
    } catch (e) {
      return rawText;
    }
  }
}

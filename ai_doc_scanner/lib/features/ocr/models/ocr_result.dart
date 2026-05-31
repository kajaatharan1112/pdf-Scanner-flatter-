import 'package:equatable/equatable.dart';

class OcrResult extends Equatable {
  const OcrResult({
    required this.rawText,
    required this.correctedText,
    required this.imagePath,
    this.confidence = 0.0,
  });

  final String rawText;
  final String correctedText;
  final String imagePath;
  final double confidence;

  OcrResult copyWith({
    String? rawText,
    String? correctedText,
    String? imagePath,
    double? confidence,
  }) =>
      OcrResult(
        rawText: rawText ?? this.rawText,
        correctedText: correctedText ?? this.correctedText,
        imagePath: imagePath ?? this.imagePath,
        confidence: confidence ?? this.confidence,
      );

  @override
  List<Object?> get props => [rawText, correctedText, imagePath, confidence];
}

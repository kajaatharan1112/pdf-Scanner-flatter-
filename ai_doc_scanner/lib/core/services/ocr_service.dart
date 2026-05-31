import 'dart:io';
import 'dart:isolate';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class OcrService {
  OcrService._();
  static final OcrService instance = OcrService._();

  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Full pipeline: compress → enhance → OCR → return raw text
  Future<String> extractText(String imagePath) async {
    final enhanced = await _preprocessImage(imagePath);
    return _runOcr(enhanced);
  }

  Future<String> _preprocessImage(String imagePath) async {
    final compressed = await _compressImage(imagePath);
    final enhanced = await Isolate.run(() => _enhanceImage(compressed));
    return enhanced;
  }

  Future<String> _compressImage(String imagePath) async {
    final dir = await getTemporaryDirectory();
    final outPath =
        '${dir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final result = await FlutterImageCompress.compressAndGetFile(
      imagePath,
      outPath,
      quality: 80,
      minWidth: 1080,
      minHeight: 1440,
    );

    return result?.path ?? imagePath;
  }

  static String _enhanceImage(String imagePath) {
    final bytes = File(imagePath).readAsBytesSync();
    var image = img.decodeImage(bytes);
    if (image == null) return imagePath;

    image = img.grayscale(image);
    image = img.adjustColor(image, contrast: 1.3, brightness: 1.1);

    final dir = File(imagePath).parent.path;
    final outPath = '$dir/enhanced_${DateTime.now().millisecondsSinceEpoch}.jpg';
    File(outPath).writeAsBytesSync(img.encodeJpg(image, quality: 90));
    return outPath;
  }

  Future<String> _runOcr(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognized = await _textRecognizer.processImage(inputImage);
    return recognized.text;
  }

  void dispose() {
    _textRecognizer.close();
  }
}

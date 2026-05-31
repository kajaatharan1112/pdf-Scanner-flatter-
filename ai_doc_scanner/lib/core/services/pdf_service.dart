import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  PdfService._();
  static final PdfService instance = PdfService._();

  Future<String> generatePdf({
    required String title,
    required List<String> pages,
    required List<String> imagePaths,
  }) async {
    final baseFont = await PdfGoogleFonts.poppinsRegular();
    final boldFont = await PdfGoogleFonts.poppinsBold();

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(base: baseFont, bold: boldFont),
    );

    for (int i = 0; i < pages.length; i++) {
      final text = pages[i];
      pw.ImageProvider? pageImage;

      if (i < imagePaths.length) {
        try {
          final imageFile = File(imagePaths[i]);
          if (await imageFile.exists()) {
            pageImage = pw.MemoryImage(await imageFile.readAsBytes());
          }
        } catch (_) {}
      }

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (i == 0) ...[
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    font: boldFont,
                    fontSize: 18,
                    color: PdfColor.fromHex('#183B56'),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Divider(color: PdfColor.fromHex('#BCCCDC'), thickness: 1),
                pw.SizedBox(height: 16),
              ],
              if (pageImage != null) ...[
                pw.ClipRRect(
                  horizontalRadius: 8,
                  verticalRadius: 8,
                  child: pw.Image(pageImage, height: 240, fit: pw.BoxFit.cover),
                ),
                pw.SizedBox(height: 16),
              ],
              pw.Text(
                text,
                style: pw.TextStyle(
                  font: baseFont,
                  fontSize: 12,
                  lineSpacing: 1.5,
                ),
              ),
              if (i < pages.length - 1)
                pw.Footer(
                  leading: pw.Text(
                    'Page ${i + 1} of ${pages.length}',
                    style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    final dir = await getApplicationDocumentsDirectory();
    final pdfDir = Directory('${dir.path}/pdfs');
    if (!await pdfDir.exists()) await pdfDir.create(recursive: true);

    final fileName =
        '${_sanitizeFilename(title)}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final filePath = '${pdfDir.path}/$fileName';

    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());
    return filePath;
  }

  String _sanitizeFilename(String name) =>
      name.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');

  Future<void> sharePdf(String pdfPath) async {
    await Printing.sharePdf(
      bytes: await File(pdfPath).readAsBytes(),
      filename: pdfPath.split('/').last,
    );
  }
}

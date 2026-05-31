abstract final class AppConstants {
  // Hive box names
  static const documentsBox = 'documents_box';
  static const settingsBox = 'settings_box';

  // Hive type IDs
  static const documentModelTypeId = 0;

  // Settings keys
  static const darkModeKey = 'dark_mode';

  // Gemini
  static const geminiModel = 'gemini-1.5-flash';
  static const geminiMaxTokens = 2048;

  // Image processing
  static const compressQuality = 80;
  static const maxImageDimension = 1920;

  // PDF
  static const pdfPageMargin = 40.0;
  static const pdfFontSize = 12.0;
  static const pdfTitleFontSize = 18.0;

  // UI
  static const animationDuration = Duration(milliseconds: 350);
  static const fastAnimation = Duration(milliseconds: 200);
  static const splashDuration = Duration(milliseconds: 2500);

  // Border radius
  static const borderRadius = 18.0;
  static const smallBorderRadius = 10.0;
  static const largeBorderRadius = 24.0;
}

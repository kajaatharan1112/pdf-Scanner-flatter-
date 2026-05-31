abstract final class AppStrings {
  // App
  static const appName = 'My Doc';
  static const appTagline = 'Scan, Extract, Perfect.';

  // Home
  static const homeTitle = 'My Documents';
  static const homeEmpty = 'No documents yet';
  static const homeEmptySubtitle = 'Tap the scan button to get started';
  static const searchHint = 'Search documents...';
  static const deleteDocument = 'Delete Document';
  static const deleteConfirm = 'Are you sure you want to delete this document?';
  static const cancel = 'Cancel';
  static const delete = 'Delete';
  static const rename = 'Rename';
  static const renameDocument = 'Rename Document';
  static const documentName = 'Document name';
  static const save = 'Save';

  // Scanner
  static const scanTitle = 'Scan Document';
  static const captureButton = 'Capture';
  static const retake = 'Retake';
  static const flashOn = 'Flash On';
  static const flashOff = 'Flash Off';
  static const positionDocument = 'Position document within frame';
  static const cameraPermissionDenied = 'Camera permission denied';
  static const cameraPermissionMessage =
      'Please grant camera permission to scan documents.';
  static const openSettings = 'Open Settings';

  // OCR Processing
  static const processingTitle = 'Processing Document';
  static const stepCompressing = 'Compressing image...';
  static const stepOcr = 'Extracting text...';
  static const stepGemini = 'Correcting with AI...';
  static const stepDone = 'Processing complete!';
  static const processingFailed = 'Processing failed';
  static const retry = 'Retry';

  // Preview
  static const previewTitle = 'Document Preview';
  static const editText = 'Edit Text';
  static const addPage = 'Add Page';
  static const savePdf = 'Save as PDF';
  static const correctedBy = 'Corrected by Gemini AI';

  // PDF Viewer
  static const pdfViewerTitle = 'PDF Preview';
  static const sharePdf = 'Share PDF';
  static const deletePdf = 'Delete PDF';
  static const pdfSaved = 'PDF saved successfully';
  static const pdfShareFailed = 'Failed to share PDF';

  // Errors
  static const errorGeneric = 'Something went wrong. Please try again.';
  static const errorNoText = 'No text detected in the document.';
  static const errorGemini = 'AI correction failed. Using raw OCR text.';
  static const errorPdf = 'Failed to generate PDF.';
  static const errorStorage = 'Failed to save document.';

  // Settings / Theme
  static const darkMode = 'Dark Mode';
  static const lightMode = 'Light Mode';

  // Date formats
  static const dateFormat = 'MMM dd, yyyy';
  static const timeFormat = 'hh:mm a';
}

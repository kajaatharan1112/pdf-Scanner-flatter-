# AI Doc Scanner — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a production-ready Flutter document scanner with ML Kit OCR, Gemini AI text correction, PDF generation, and Hive local storage.

**Architecture:** Feature-first clean architecture with Riverpod for state, GoRouter for navigation, and service singletons for OCR/Gemini/PDF/Storage.

**Tech Stack:** Flutter 3.24+, Dart 3.5+, Riverpod, GoRouter, Google ML Kit, Gemini 1.5 Flash, pdf/printing, Hive, flutter_animate, shimmer

---

## File Map

| File | Responsibility |
|------|---------------|
| `lib/main.dart` | App bootstrap, ProviderScope, theme wiring |
| `lib/core/theme/app_colors.dart` | All color constants |
| `lib/core/theme/app_text_styles.dart` | Typography helpers |
| `lib/core/theme/app_theme.dart` | Light + Dark ThemeData |
| `lib/core/constants/app_strings.dart` | All user-visible strings |
| `lib/core/constants/app_constants.dart` | Config values (box names, durations) |
| `lib/core/extensions/context_extensions.dart` | BuildContext helpers |
| `lib/core/extensions/string_extensions.dart` | String utilities |
| `lib/core/utils/app_router.dart` | GoRouter config |
| `lib/core/utils/date_utils.dart` | Date formatting helpers |
| `lib/core/services/ocr_service.dart` | ML Kit OCR + image preprocessing |
| `lib/core/services/gemini_service.dart` | Gemini API client |
| `lib/core/services/pdf_service.dart` | PDF generation + sharing |
| `lib/core/services/storage_service.dart` | Hive CRUD operations |
| `lib/core/services/theme_provider.dart` | Riverpod dark mode notifier |
| `lib/core/widgets/primary_button.dart` | Reusable button component |
| `lib/core/widgets/custom_card.dart` | Reusable card component |
| `lib/core/widgets/loading_widget.dart` | Loading + shimmer states |
| `lib/core/widgets/animated_page_wrapper.dart` | Page entry animation |
| `lib/features/splash/ui/splash_screen.dart` | Animated splash |
| `lib/features/home/repository/document_repository.dart` | Document CRUD abstraction |
| `lib/features/home/provider/home_provider.dart` | Home state (list, search, delete, rename) |
| `lib/features/home/ui/home_screen.dart` | Document grid + search |
| `lib/features/home/ui/widgets/document_card.dart` | Grid card with thumbnail |
| `lib/features/home/ui/widgets/empty_state_widget.dart` | Empty state UI |
| `lib/features/home/ui/widgets/search_bar_widget.dart` | Search input |
| `lib/features/scanner/provider/scanner_provider.dart` | Camera capture state |
| `lib/features/scanner/ui/scanner_screen.dart` | Camera view + capture |
| `lib/features/scanner/ui/ocr_processing_screen.dart` | Step-by-step progress UI |
| `lib/features/ocr/services/ocr_pipeline_service.dart` | Orchestrates compress→OCR→Gemini |
| `lib/features/ocr/models/ocr_result.dart` | Immutable OCR result |
| `lib/features/preview/provider/preview_provider.dart` | Preview state + PDF save |
| `lib/features/preview/ui/preview_screen.dart` | Corrected text + edit + multi-page |
| `lib/features/preview/ui/pdf_viewer_screen.dart` | PDF preview + share |
| `lib/features/pdf_export/models/document_model.dart` | Hive document model |
| `lib/features/pdf_export/models/document_model.g.dart` | Generated Hive adapter |

---

## Task 1: Project Setup & Dependencies

- [x] Create `pubspec.yaml` with all packages
- [x] Create `.env` template
- [x] Create `analysis_options.yaml`
- [x] Set up folder structure

## Task 2: Core Theme & Constants

- [x] `app_colors.dart` — brand colors
- [x] `app_text_styles.dart` — Poppins typography
- [x] `app_theme.dart` — light + dark ThemeData
- [x] `app_strings.dart` — all UI strings
- [x] `app_constants.dart` — config values

## Task 3: Extensions & Utilities

- [x] `context_extensions.dart`
- [x] `string_extensions.dart`
- [x] `date_utils.dart`

## Task 4: Reusable Widgets

- [x] `PrimaryButton` — single source of truth for buttons
- [x] `CustomCard` — dark/light aware card
- [x] `LoadingWidget` + `ShimmerCard` + `ShimmerGrid`
- [x] `AnimatedPageWrapper`

## Task 5: Data Models

- [x] `OcrResult` — immutable Equatable model
- [x] `DocumentModel` — Hive annotated model
- [x] `document_model.g.dart` — Hive adapter (pre-generated)

## Task 6: Services

- [x] `StorageService` — Hive init, CRUD, settings
- [x] `OcrService` — compress → enhance (isolate) → ML Kit OCR
- [x] `GeminiService` — Gemini 1.5 Flash correction
- [x] `PdfService` — PDF generation + share
- [x] `ThemeProvider` — Riverpod dark mode toggle

## Task 7: Routing

- [x] `app_router.dart` — GoRouter with fade + slide transitions

## Task 8: Home Feature

- [x] `DocumentRepository` — search, CRUD wrapping StorageService
- [x] `HomeNotifier` — Riverpod list state
- [x] `HomeScreen` — SliverAppBar, grid, FAB
- [x] `DocumentCard` — thumbnail, page badge, context menu
- [x] `EmptyStateWidget`
- [x] `SearchBarWidget`

## Task 9: Scanner Feature

- [x] `ScannerState` / `ScannerNotifier`
- [x] `ScannerScreen` — CameraPreview, scan overlay, flash, capture
- [x] `OcrProcessingScreen` — animated step progress

## Task 10: OCR & Preview Feature

- [x] `OcrPipelineService` — orchestrates full pipeline
- [x] `PreviewNotifier` — pages, edit, save
- [x] `PreviewScreen` — PageView with editable text
- [x] `PdfViewerScreen` — printing package preview + share

## Task 11: Platform Configuration

- [x] `AndroidManifest.xml` — camera + storage + internet
- [x] `Info.plist` — iOS camera + photo permissions
- [x] `build.gradle` files
- [x] `MainActivity.kt`

## Task 12: Assets

- [ ] Download and add Poppins font files to `assets/fonts/`
  - Download from https://fonts.google.com/specimen/Poppins
  - Add: Poppins-Regular.ttf, Poppins-Medium.ttf, Poppins-SemiBold.ttf, Poppins-Bold.ttf
- [ ] Add a placeholder Lottie animation JSON to `assets/animations/` if desired

## Remaining Steps to Run

```bash
# 1. Add your Gemini API key
echo "GEMINI_API_KEY=your_key" > .env

# 2. Add Poppins font files to assets/fonts/

# 3. Install dependencies
flutter pub get

# 4. Run on device
flutter run
```

## Testing Checklist

- [ ] Camera opens and previews on Android/iOS device
- [ ] Flash toggle works
- [ ] Image capture and retake
- [ ] OCR extracts text from a real document photo
- [ ] Gemini corrects the text
- [ ] Text is editable in preview
- [ ] Additional pages can be scanned
- [ ] PDF is generated and viewable
- [ ] PDF sharing works
- [ ] Documents persist after app restart
- [ ] Search filters correctly
- [ ] Rename and delete work
- [ ] Dark mode toggle persists
- [ ] Animations are smooth (60 fps)

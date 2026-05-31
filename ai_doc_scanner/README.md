# AI Doc Scanner

An AI-powered document scanner Flutter app with OCR, Gemini text correction, and PDF generation.

## Features

- **Smart Scanning** — Live camera with document edge overlay
- **OCR Extraction** — Google ML Kit text recognition
- **AI Correction** — Gemini 1.5 Flash fixes OCR mistakes
- **PDF Export** — Professional PDF generation with preview
- **Local Storage** — Hive-powered offline document management
- **Dark Mode** — Full light/dark theme support
- **Multi-page** — Scan multiple pages into one document

## Setup

### 1. Gemini API Key

Copy `.env.example` to `.env` and add your key:

```
GEMINI_API_KEY=your_key_here
```

Get a free key at: https://aistudio.google.com/app/apikey

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Hive Adapters (already included)

If you modify `DocumentModel`, regenerate with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Run

```bash
flutter run
```

## Architecture

```
lib/
├── core/
│   ├── constants/     # App strings, constants
│   ├── extensions/    # BuildContext, String helpers
│   ├── services/      # OCR, Gemini, PDF, Storage, Theme
│   ├── theme/         # Colors, text styles, theme data
│   ├── utils/         # Router, date utils
│   └── widgets/       # PrimaryButton, CustomCard, Loading
└── features/
    ├── home/          # Document list, search, CRUD
    ├── scanner/       # Camera capture, flash
    ├── ocr/           # OCR pipeline + models
    ├── preview/       # Text preview, edit, PDF save
    ├── pdf_export/    # PDF service + Document model
    └── splash/        # Animated splash screen
```

## Tech Stack

| Layer | Technology |
|-------|-----------|
| State | Riverpod |
| Routing | GoRouter |
| OCR | Google ML Kit |
| AI | Gemini 1.5 Flash |
| PDF | `pdf` + `printing` |
| Storage | Hive |
| Animations | flutter_animate, shimmer |

## Permissions Required

**Android:** `CAMERA`, `INTERNET`, `READ_MEDIA_IMAGES`

**iOS:** `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`

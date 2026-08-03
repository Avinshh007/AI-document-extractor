# DocExtract AI — Flutter Application

A production-ready Flutter implementation of DocExtract AI (Intelligent Document Extractor).

## Requirements

- Flutter SDK `>=3.20.0`
- Dart SDK `>=3.2.0`

## Quick Start

Run the following commands in your terminal:

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run the application
flutter run
```

### Supported Platforms
- Android (`flutter run -d android`)
- iOS (`flutter run -d ios`)
- Web (`flutter run -d chrome`)
- Windows / macOS / Linux (`flutter run -d windows`)

## Backend API Configuration

The app connects to the Express/Gemini REST API backend. 
- **Android Emulator**: `http://10.0.2.2:3000`
- **Web / iOS / Desktop**: `http://localhost:3000`

You can change the backend URL in `lib/core/constants/app_strings.dart` or via `.env` configuration.

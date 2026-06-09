# Coffee Plant Disease Detection App

## Overview
Production-ready Flutter application that detects coffee plant diseases using on-device AI, Firebase services, and Clean Architecture best practices.

## Architecture
- Clean, feature-first folder structure
- Riverpod for state management
- GoRouter for navigation
- Separation between data, domain, and presentation layers

## Project Structure
```
lib/
  core/            # Config, constants, theme, utilities
  features/
    disease_detection/
      data/        # DTOs, repositories
      domain/      # Entities, repositories, use cases
      presentation/ # Screens, widgets, providers
  shared/
    services/      # Cross-feature services (e.g., ML, storage)
    widgets/       # Reusable UI components
```

## Setup Instructions
1. **Install Flutter 3.0+** and required tooling.
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Configure Firebase (optional)**
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
4. **Add the PyTorch Lite model**
   - Place the optimized `.ptl` model (e.g., `resnet34_optimized.ptl`) inside `assets/models/`
   - Ensure `assets/labels.txt` matches the model output order (default: Health, LeafRust, Mealybugs, TwigBorer)
5. **Run the app**
   ```bash
   flutter run
   ```

## Key Dependencies
- `firebase_core`, `firebase_auth`, `firebase_storage`, `cloud_firestore`
- `pytorch_lite` for on-device inference
- `camera`, `image_picker` for acquiring images
- `flutter_riverpod` for state management
- `go_router` for navigation
- `dartz`, `equatable` for functional patterns and equality

## Features
- Live camera capture and gallery uploads
- On-device disease detection with confidence scores
- Detailed disease descriptions and care tips
- Firebase-backed history (optional)
- Production-ready UI/UX

## Platforms
- Android
- iOS
- Web (in progress)

### Platform Notes
- **Android:** Release builds keep `minifyEnabled`/`shrinkResources` disabled to avoid stripping PyTorch symbols. Only arm ABIs (`armeabi-v7a`, `arm64-v8a`) are packaged to keep APKs lean.
- **iOS:** Run `pod install` in `ios/` after `flutter pub get` so `LibTorch-Lite` is fetched. If the pod install fails, run `pod repo update` and retry.

## Testing
```bash
flutter test
```

## Contributing
Contributions are welcome! Please review `CONTRIBUTING.md` and open a PR.

## License
MIT License. See `LICENSE` for details.

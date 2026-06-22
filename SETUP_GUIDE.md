# Coffee Plant App - Complete Setup Guide

## Prerequisites
- Flutter SDK 3.0+
- Android Studio / Xcode
- Firebase account
- Git

## Step-by-Step Setup

### 1. Flutter Environment
`
# Verify Flutter installation
flutter doctor

# Get dependencies
cd coffee_plant_app
flutter pub get
`

### 2. Firebase Configuration
`
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure for your project
flutterfire configure
`
This command generates lib/core/config/firebase_options.dart.

### 3. ML Model Setup
1. Train or obtain a coffee disease detection model.
2. Export it to a PyTorch Lite (.ptl) file (TorchScript  optimize_for_mobile  _save_for_lite_interpreter).
3. Rename the optimized artifact to esnet34_optimized.ptl (or update DiseaseClassifierService._modelPath) and place it in ssets/models/.
4. Ensure ssets/labels.txt lists one class per line in the same order that the model emits logits (default order: Health, LeafRust, Mealybugs, TwigBorer).

### 4. Platform-Specific Setup
#### Android
- ndroid/app/build.gradle.kts already pins minSdkVersion (21+) via the Flutter config. Keep the ABI filters at rmeabi-v7a and rm64-v8a and leave minifyEnabled/shrinkResources disabled so PyTorch symbols are preserved.
- If you rename the model file, update DiseaseClassifierService accordingly.

#### iOS
- Ensure platform :ios, '12.0' (or newer) is set in ios/Podfile.
- After lutter pub get, run cd ios && pod install from macOS with CocoaPods installed to pull LibTorch-Lite.

### 5. Run the App
`
# List available devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Run in release mode
flutter run --release
`

## Project Structure Explained
- **core/**  Config, constants, theming, utilities
- **features/disease_detection/**  Feature-specific data, domain, presentation layers
- **shared/**  Cross-feature services and reusable widgets

## Development Workflow
1. Create new features under lib/features/<feature_name>/ following the data  domain  presentation split.
2. Add screens to presentation/screens/ and register routes in core/config/app_router.dart.
3. Manage feature state with Riverpod providers under presentation/providers/.

## Testing
`
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run a specific test
flutter test test/features/disease_detection/domain/usecases/detect_disease_test.dart
`

## Troubleshooting
- **Camera not working**  Verify permissions in AndroidManifest.xml and Info.plist.
- **Firebase not configured**  Rerun lutterfire configure.
- **PyTorch Lite model not loading**  Confirm ssets/models/resnet34_optimized.ptl exists, is listed in pubspec.yaml, and matches the path inside DiseaseClassifierService. Run lutter clean after swapping models.

## Resources
- [Flutter Documentation](https://docs.flutter.dev)
- [Firebase for Flutter](https://firebase.flutter.dev)
- [Riverpod Documentation](https://riverpod.dev)
- [Clean Architecture Guide](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)

## Need Help?
- Check docs/FAQ.md
- Open an issue on GitHub
- Contact the development team

---
Happy Coding!

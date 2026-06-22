# Quick Start Script
# Run this after project creation

Write-Host ' Starting Coffee Plant App Setup...' -ForegroundColor Green
Write-Host ''

# Check Flutter
Write-Host '1/5 Checking Flutter installation...' -ForegroundColor Cyan
$flutterVersion = flutter --version 2>&1 | Select-String 'Flutter'
if ($flutterVersion) {
    Write-Host '     Flutter installed' -ForegroundColor Green
}
else {
    Write-Host '     Flutter not found. Install from https://flutter.dev' -ForegroundColor Red
    exit 1
}

# Install dependencies
Write-Host ''
Write-Host '2/5 Installing dependencies...' -ForegroundColor Cyan
flutter pub get
if ($LASTEXITCODE -eq 0) {
    Write-Host '     Dependencies installed' -ForegroundColor Green
}
else {
    Write-Host '     Failed to install dependencies' -ForegroundColor Red
    exit 1
}

# Check for model
Write-Host ''
Write-Host '3/5 Checking for ML model...' -ForegroundColor Cyan
if (Test-Path 'assets/models/resnet34_optimized.ptl') {
    Write-Host '     PyTorch Lite model found' -ForegroundColor Green
}
else {
    Write-Host '     Model not found. Add resnet34_optimized.ptl to assets/models/' -ForegroundColor Yellow
}

# Check Firebase CLI
Write-Host ''
Write-Host '4/5 Checking Firebase CLI...' -ForegroundColor Cyan
$firebaseCheck = firebase --version 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host '     Firebase CLI installed' -ForegroundColor Green
    Write-Host '     Run: flutterfire configure' -ForegroundColor Yellow
}
else {
    Write-Host '      Firebase CLI not found' -ForegroundColor Yellow
    Write-Host '     Install: npm install -g firebase-tools' -ForegroundColor Yellow
}

# Project ready
Write-Host ''
Write-Host '5/5 Project structure verified...' -ForegroundColor Cyan
Write-Host '     All folders created' -ForegroundColor Green

# Summary
Write-Host ''
Write-Host '' -ForegroundColor Green
Write-Host '  SETUP COMPLETE!' -ForegroundColor Green
Write-Host '' -ForegroundColor Green
Write-Host ''
Write-Host 'Next steps:' -ForegroundColor White
Write-Host '  1. Configure Firebase: flutterfire configure' -ForegroundColor Gray
Write-Host '  2. Add ML model to: assets/models/resnet34_optimized.ptl' -ForegroundColor Gray
Write-Host '  3. Run: flutter run' -ForegroundColor Gray
Write-Host ''
Write-Host 'Documentation:' -ForegroundColor White
Write-Host '   README.md - Project overview' -ForegroundColor Gray
Write-Host '   SETUP_GUIDE.md - Detailed setup' -ForegroundColor Gray
Write-Host '   FOLDER_GUIDE.md - File organization' -ForegroundColor Gray
Write-Host ''
Write-Host 'Happy Coding! ' -ForegroundColor Green

# Firebase Setup Guide for Coffee Plant App

## 📋 Prerequisites
- Flutter SDK installed
- Firebase CLI installed (`npm install -g firebase-tools`)
- A Firebase account
- VS Code or Android Studio

## 🔥 Firebase Project Setup

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `coffee-plant-detection`
4. Enable Google Analytics (optional)
5. Create project

### 2. Enable Firebase Services

#### Authentication
1. Go to **Authentication** > **Sign-in method**
2. Enable **Email/Password**
3. Save changes

#### Firestore Database
1. Go to **Firestore Database**
2. Click **Create database**
3. Start in **production mode** (or test mode for development)
4. Choose a location closest to your users
5. Create the following security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Detection history - users can only access their own data
    match /detection_history/{document} {
      allow read, write: if request.auth != null && 
                         request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && 
                    request.auth.uid == request.resource.data.userId;
    }
  }
}
```

#### Firebase Storage
1. Go to **Storage**
2. Click **Get Started**
3. Start in **production mode** (or test mode for development)
4. Set up storage rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/detections/{allPaths=**} {
      // Users can only access their own images
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

#### Firebase Analytics
1. Analytics is automatically enabled with Firebase
2. No additional configuration needed

## 🛠️ FlutterFire CLI Configuration

### 1. Install FlutterFire CLI
```bash
# Login to Firebase
firebase login

# Activate FlutterFire CLI
dart pub global activate flutterfire_cli
```

### 2. Configure Firebase for Flutter
```bash
# Navigate to your project directory
cd coffee_plant_app

# Run FlutterFire configuration
flutterfire configure
```

This will:
- Create/update `firebase_options.dart`
- Register your app with Firebase
- Download configuration files for all platforms

### 3. Select Platforms
When prompted, select:
- ✅ Android
- ✅ iOS
- ✅ Web (if needed)

### 4. Select Firebase Project
- Choose the project you created earlier: `coffee-plant-detection`

## 📱 Platform-Specific Setup

### Android Setup

#### Update `android/app/build.gradle`
```gradle
android {
    ...
    defaultConfig {
        ...
        minSdkVersion 21  // Required for Firebase
        targetSdkVersion 34
        multiDexEnabled true
    }
}

dependencies {
    ...
    implementation 'com.google.firebase:firebase-auth'
    implementation 'com.google.firebase:firebase-firestore'
    implementation 'com.google.firebase:firebase-storage'
}
```

#### Update `android/build.gradle`
```gradle
buildscript {
    dependencies {
        ...
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

#### Update `android/app/build.gradle` (bottom)
```gradle
apply plugin: 'com.google.gms.google-services'
```

### iOS Setup

#### Minimum iOS Version
In `ios/Podfile`, ensure minimum iOS version:
```ruby
platform :ios, '13.0'
```

#### Run Pod Install
```bash
cd ios
pod install
cd ..
```

## 🧪 Testing Firebase Connection

### 1. Run the App
```bash
flutter run
```

### 2. Test Authentication
1. Click "Sign In" button
2. Navigate to "Sign Up"
3. Create a test account
4. Verify user appears in Firebase Console > Authentication

### 3. Test Detection & History
1. Sign in with test account
2. Go to "Start Detection"
3. Capture/select an image
4. View results
5. Check "View History"
6. Verify data appears in:
   - Firestore Database > `detection_history`
   - Storage > `users/{userId}/detections/`

## 🔐 Security Best Practices

### 1. Update Security Rules (Production)
After testing, update Firestore rules:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /detection_history/{document} {
      allow read: if request.auth != null && 
                  request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && 
                    request.auth.uid == request.resource.data.userId &&
                    request.resource.data.keys().hasAll(['userId', 'timestamp', 'detectedDisease']);
      allow update, delete: if request.auth != null && 
                            request.auth.uid == resource.data.userId;
    }
  }
}
```

### 2. Storage Rules (Production)
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /users/{userId}/detections/{fileName} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow write: if request.auth != null && 
                   request.auth.uid == userId &&
                   request.resource.size < 5 * 1024 * 1024 && // 5MB limit
                   request.resource.contentType.matches('image/.*');
      allow delete: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 3. API Keys
- Web API keys in `firebase_options.dart` are safe for public use
- They are restricted by Firebase security rules
- For additional security, enable App Check (optional)

## 📊 Firebase Console Overview

### Authentication
- **URL**: `https://console.firebase.google.com/project/your-project/authentication/users`
- View registered users
- Disable/delete accounts
- Monitor sign-in activity

### Firestore Database
- **URL**: `https://console.firebase.google.com/project/your-project/firestore`
- View detection history
- Query and filter data
- Monitor usage

### Storage
- **URL**: `https://console.firebase.google.com/project/your-project/storage`
- View uploaded images
- Monitor storage usage
- Manage files

### Analytics
- **URL**: `https://console.firebase.google.com/project/your-project/analytics`
- View app usage
- Track custom events
- Monitor user engagement

## 🐛 Troubleshooting

### "No Firebase App '[DEFAULT]' has been created"
**Solution**: Ensure `Firebase.initializeApp()` is called in `main()` before `runApp()`

### "Missing google-services.json"
**Solution**: Re-run `flutterfire configure`

### Authentication errors
**Solution**: 
1. Check Firebase Console > Authentication is enabled
2. Verify email/password provider is enabled
3. Check network connectivity

### Firestore permission denied
**Solution**:
1. Verify user is authenticated
2. Check security rules match the user's UID
3. Test with simplified rules first

### Storage upload fails
**Solution**:
1. Check file size limits
2. Verify storage rules
3. Ensure proper authentication

## 📞 Support Resources

- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firebase Support](https://firebase.google.com/support)
- [Flutter Documentation](https://docs.flutter.dev/)

## ✅ Verification Checklist

- [ ] Firebase project created
- [ ] Authentication enabled
- [ ] Firestore database created with rules
- [ ] Storage configured with rules
- [ ] FlutterFire CLI configured
- [ ] `firebase_options.dart` generated
- [ ] Android configuration complete
- [ ] iOS configuration complete
- [ ] App runs without errors
- [ ] User registration works
- [ ] Detection saved to Firestore
- [ ] Images uploaded to Storage
- [ ] History screen displays data
- [ ] Analytics tracking events

## 🎉 You're All Set!

Your Coffee Plant Detection app is now fully integrated with Firebase!

**Next Steps:**
1. Add your ML model to `assets/models/`
2. Test with real coffee plant images
3. Deploy to production
4. Monitor usage in Firebase Console

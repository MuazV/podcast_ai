# 🎙️ PodcastAI - Flutter App

AI-powered podcast creator app. Transform your PDFs, images, or text into professional podcasts.

## 📱 Features

- ✅ Create podcasts from PDFs
- ✅ Extract text from images with OCR
- ✅ Direct text input
- ✅ Minimax AI integration
- ✅ Customizable settings
- ✅ Built-in audio player
- ✅ Light/Dark mode

## 🚀 Quick Start (Windows)

### Option 1: Using CMD (Command Prompt)

```cmd
:: Extract the project
tar -xf podcast_ai_project.tar.gz
cd podcast_ai

:: Install dependencies
flutter pub get

:: Run the app
flutter run
```

### Option 2: Using PowerShell

```powershell
# Extract the project
tar -xf podcast_ai_project.tar.gz
cd podcast_ai

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Option 3: Manual Extract
1. Right-click on `podcast_ai_project.tar.gz`
2. Extract with WinRAR/7-Zip
3. Open CMD or PowerShell
4. Navigate to folder:
```cmd
cd path\to\podcast_ai
flutter pub get
flutter run
```

## 📋 Prerequisites

### 1. Install Flutter SDK
Download from: https://docs.flutter.dev/get-started/install/windows

Add to PATH:
```cmd
setx PATH "%PATH%;C:\flutter\bin"
```

### 2. Install Android Studio
Download from: https://developer.android.com/studio

### 3. Setup Android SDK
In Android Studio:
- Tools > SDK Manager
- Install Android SDK Platform 34
- Install Android SDK Build-Tools

### 4. Accept Android Licenses
```cmd
flutter doctor --android-licenses
```

## ✅ Check Setup

```cmd
flutter doctor
```

Should show:
- ✓ Flutter
- ✓ Android toolchain
- ✓ Android Studio

## 🎯 Project Structure

```
podcast_ai/
├── lib/
│   ├── app/                 # Routes
│   ├── core/                # Constants, Theme, Widgets
│   │   ├── constants/
│   │   ├── theme/
│   │   └── widgets/
│   ├── data/                # Models, Repositories
│   │   └── models/
│   ├── domain/              # Business logic
│   └── presentation/        # UI Screens
│       └── screens/
│           ├── splash/
│           ├── onboarding/
│           └── home/
├── pubspec.yaml
└── README.md
```

## 📱 Run on Device

### Physical Android Device
1. Enable Developer Options
2. Enable USB Debugging
3. Connect via USB
4. Run:
```cmd
flutter devices
flutter run
```

### Android Emulator
1. Open Android Studio
2. AVD Manager > Create Virtual Device
3. Start emulator
4. Run:
```cmd
flutter run
```

## 🔧 Common Commands

```cmd
:: Install packages
flutter pub get

:: Run debug
flutter run

:: Run release
flutter run --release

:: Build APK
flutter build apk --release

:: Build App Bundle
flutter build appbundle --release

:: Clean build
flutter clean
flutter pub get

:: Check for issues
flutter doctor -v

:: View logs
flutter logs

:: Format code
flutter format lib/
```

## 🐛 Troubleshooting

### "flutter is not recognized"
- Add Flutter to PATH
- Restart CMD/PowerShell

### "Android licenses not accepted"
```cmd
flutter doctor --android-licenses
```
Press 'y' to accept all

### "Gradle build failed"
```cmd
cd android
gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### "Unable to locate Android SDK"
Set environment variable:
```cmd
setx ANDROID_HOME "C:\Users\YourName\AppData\Local\Android\Sdk"
```

## 📦 Build Release APK

```cmd
flutter build apk --release
```

APK location:
```
build\app\outputs\flutter-apk\app-release.apk
```

## 🎨 Completed Features

✅ Splash Screen with animations
✅ Onboarding (3 slides)
✅ Home Screen
✅ Navigation system
✅ Custom widgets
✅ Light/Dark theme support
✅ Clean Architecture structure

## 📝 Next Steps

### Week 1: Input Screens
- [ ] PDF Input Screen
- [ ] Image Input Screen + OCR
- [ ] Text Input Screen

### Week 2: AI Integration
- [ ] Minimax API setup
- [ ] Processing Screen
- [ ] Podcast Settings

### Week 3: Player
- [ ] Audio Player Screen
- [ ] Waveform visualizer
- [ ] Database setup

## 🔑 Minimax API Setup

1. Get API key from https://www.minimax.chat
2. Create `.env` file:
```
MINIMAX_API_KEY=your_key_here
MINIMAX_BASE_URL=https://api.minimax.chat
```

## 📚 Resources

- Flutter Docs: https://docs.flutter.dev
- Material Design: https://m3.material.io
- Riverpod: https://riverpod.dev

## 💡 Tips

- Use `r` key for hot reload
- Use `R` key for hot restart
- Use `q` to quit
- Check logs with `flutter logs`

## ✉️ Support

Questions? Check:
- Stack Overflow
- Flutter Discord
- GitHub Issues

---

Made with ❤️ using Flutter
# Update

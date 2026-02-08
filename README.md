# 🃏 Set Solver

A real-time **Set card game** solver and hinter built with Flutter. Uses the device camera to detect cards, find valid Sets, and provide intelligent hints — all in real-time.

## ✨ Features

| Feature | Description |
|---------|-------------|
| **Real-time Detection** | Camera identifies up to 12 cards with bounding boxes |
| **Set Counter** | Live overlay showing how many valid Sets exist |
| **Direct Solve** | Toggle to highlight all cards belonging to valid Sets |
| **Hint: The Single** | Highlights one random card from a valid Set |
| **Hint: The Attribute** | Text clue about a shared/distinct property |

## 🏗 Architecture

```
lib/
├── main.dart                    # App entry point
├── models/
│   ├── card_attributes.dart     # Color, Shape, Number, Shading enums
│   ├── set_card.dart            # Card model with bounding box
│   ├── card_set.dart            # Set of 3 cards + hint generation
│   └── detection_result.dart    # Frame detection output
├── logic/
│   ├── set_validator.dart       # Core Set algorithm (mod 3)
│   └── hint_generator.dart      # Hint Type 1 & 2 generation
├── services/
│   ├── camera_service.dart      # Camera lifecycle & frame streaming
│   └── card_detection_service.dart  # Image preprocessing & card detection
├── state/
│   ├── game_state.dart          # Immutable UI state
│   └── game_controller.dart     # Business logic coordinator
├── widgets/
│   ├── card_overlay_painter.dart    # CustomPainter for bounding boxes
│   ├── card_overlay_widget.dart     # Animated overlay widget
│   ├── stats_overlay.dart           # Set count / card count / FPS
│   ├── hint_overlay.dart            # Text hint display
│   └── control_bar.dart             # Bottom action buttons
└── screens/
    └── solver_screen.dart       # Main screen composing all layers
```

## 🧮 The Set Algorithm

A **Set** is valid when, for each of the four attributes (Color, Shape, Number, Shading), the three cards are either **all the same** or **all different**.

Using values `0, 1, 2` for each attribute:

$$
(A + B + C) \pmod{3} = 0
$$

- **All same:** `0+0+0=0`, `1+1+1=3`, `2+2+2=6` → all ≡ 0 (mod 3) ✓
- **All different:** `0+1+2=3` → ≡ 0 (mod 3) ✓  
- **Two same, one different:** `0+0+1=1` → ≢ 0 (mod 3) ✗

This check runs for all C(n,3) combinations. For 12 cards: **220 checks** — effectively instant.

## 🔍 Detection Pipeline

```
Camera Frame
    ↓
[YUV420/BGRA → RGB conversion]
    ↓
[Grayscale conversion]          ← Eliminates color noise
    ↓
[Gaussian Blur (radius=2)]      ← Reduces glare/lighting artifacts
    ↓
[Sobel Edge Detection]
    ↓
[Contour Detection]             ← Find rectangular card regions
    ↓
[Card Classification]           ← Identify 4 attributes per card
    ↓
[Set Validation]                ← Find all valid Sets
    ↓
[UI Update]                     ← Draw overlays, update stats
```

## 🚀 Getting Started

### Prerequisites

1. **Flutter SDK** (≥ 3.16.0)
2. **Xcode** (for iOS) with CocoaPods
3. **Android Studio** (for Android) with SDK 21+

### Setup

```bash
# 1. Install dependencies
cd set_solver
flutter pub get

# 2. iOS: Install CocoaPods dependencies
cd ios && pod install && cd ..

# 3. Run on device (camera requires physical device)
flutter run

# 4. Run tests
flutter test
```

### ⚠️ Important: Camera on Simulators

The camera plugin does **not** work on iOS Simulator or most Android emulators. You must test on a **physical device** for camera features. The app gracefully shows an error overlay on simulators.

### iOS Configuration

Camera permission is pre-configured in `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Set Solver needs camera access to detect and analyze Set cards in real-time.</string>
```

### Android Configuration

Camera permission is pre-configured in `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
```

## 🎨 UI Design

- **Non-blocking overlay** — camera feed stays fluid at all times
- **Frosted glass controls** — semi-transparent bottom bar
- **Pulsing highlights** — animated gold glow for hint cards
- **Corner markers** — scanner-style brackets on detected cards
- **Color-coded Sets** — each Set gets a unique highlight color

## 📱 Supported Platforms

| Platform | Status | Notes |
|----------|--------|-------|
| iOS | ✅ | Requires physical device for camera |
| Android | ✅ | Requires physical device for camera |
| Web | ❌ | Camera plugin not supported |
| macOS | ❌ | Not targeted |

## 🔮 Future Improvements

- [ ] TFLite model for production-quality card detection
- [ ] Training pipeline for custom Set card classifier
- [ ] Augmented reality card labels
- [ ] Game history and statistics
- [ ] Multiplayer competitive mode

## 📄 License

MIT License

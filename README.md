# Delivery App - Flutter Frontend

A modern Flutter application for managing food delivery services with separate interfaces for restaurants and drivers.

## 🚀 Features

### Restaurant Dashboard

- ✅ Create and manage delivery requests
- ✅ Real-time order tracking
- ✅ QR code generation for orders
- ✅ Customer information management
- ✅ Order status updates

### Driver Dashboard

- ✅ View available delivery requests
- ✅ Accept and manage deliveries
- ✅ Route information and navigation
- ✅ Customer contact integration
- ✅ Earnings tracking
- ✅ Real-time status updates

### General Features

- ✅ Dark/Light theme support
- ✅ Authentication system with BLoC
- ✅ Responsive design
- ✅ Error handling and loading states
- ✅ Material Design 3

## 🛠️ Tech Stack

- **Flutter 3.x** - UI framework
- **Dart 3.x** - Programming language
- **BLoC Pattern** - State management
- **Provider** - Theme management
- **Dio** - HTTP client
- **QR Flutter** - QR code generation
- **Shared Preferences** - Local storage
- **Geolocator** - Location services
- **Material Design 3** - Design system

## 📱 Screenshots

[Add screenshots here]

## 🔧 Setup & Installation

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- iOS Simulator / Android Emulator

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/delivery-app.git
cd delivery-app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Run on Different Platforms

```bash
# Web
flutter run -d chrome

# iOS Simulator
flutter run -d ios

# Android Emulator
flutter run -d android
```

## 🏗️ Project Structure

```
lib/
├── blocs/              # BLoC state management
│   ├── auth/           # Authentication logic
│   └── delivery/       # Delivery management
├── models/             # Data models
│   ├── user.dart
│   └── delivery_request.dart
├── screens/            # UI screens
│   ├── auth/           # Login screens
│   ├── restaurant/     # Restaurant dashboard
│   └── driver/         # Driver dashboard
├── services/           # API and external services
├── utils/              # Utilities and helpers
├── theme_provider.dart # Theme management
└── main.dart          # App entry point
```

## 🔐 Authentication

Default test credentials:

- **Restaurant**: `restaurant@example.com` / `password123`
- **Driver**: `driver@example.com` / `password123`

## 🌐 API Integration

This app connects to a Rails API backend. Update the API endpoint in:

```dart
// lib/services/api_service.dart
static const String _baseUrl = 'https://your-api-url.com/api/v1';
```

## 🎨 Theming

The app supports both light and dark themes with Material Design 3. Users can toggle between themes using the theme switch in the app bar.

## 📦 Dependencies

Key dependencies used in this project:

```yaml
dependencies:
  flutter_bloc: ^8.1.6 # State management
  provider: ^6.1.2 # Theme provider
  dio: ^5.6.0 # HTTP client
  qr_flutter: ^4.1.0 # QR code generation
  shared_preferences: ^2.3.2 # Local storage
  geolocator: ^9.0.2 # Location services
  geocoding: ^2.2.2 # Address geocoding
  flutter_screenutil: ^5.9.3 # Responsive design
```

## 🚧 Development Status

- [x] Basic authentication
- [x] Restaurant dashboard
- [x] Driver dashboard
- [x] Delivery management
- [x] Theme system
- [ ] Real-time notifications
- [ ] Location tracking
- [ ] Push notifications
- [ ] Offline support

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support, email your-email@example.com or create an issue in this repository.

---

Built with ❤️ using Flutter

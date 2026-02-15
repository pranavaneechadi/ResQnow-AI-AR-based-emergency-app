# ResQNow - AI/AR Based Emergency Response App

> A comprehensive Flutter application for rapid emergency response, connecting users with emergency services and nearby responders in critical situations.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue)
![License](https://img.shields.io/badge/License-MIT-green)
![Version](https://img.shields.io/badge/Version-1.0.0-blue)

## 📋 Overview

**ResQNow** is a cross-platform emergency response application built with Flutter that leverages AI and AR technologies to provide rapid assistance during emergencies. The app enables users to:

- Send immediate SOS alerts to emergency services
- Contact nearby responders and emergency contacts
- Share real-time location with responders
- Integrate with BLE (Bluetooth Low Energy) devices for enhanced connectivity
- Access in-app communication features (chat and voice)
- Receive AI-driven emergency guidance

## ✨ Key Features

### Emergency Response
- 🚨 **SOS Alerts**: One-tap emergency notifications to multiple contacts
- 📍 **Real-time Location Sharing**: GPS-based location tracking and sharing
- 👥 **Responder Network**: Connect with nearby emergency responders
- 🔔 **Push Notifications**: Instant alerts and updates

### Technology Integration
- 🔵 **BLE Device Support**: Connect with Bluetooth Low Energy devices for enhanced capabilities
- 🤖 **AI Integration**: Smart emergency guidance and responder matching
- 📱 **Cross-Platform**: Seamless experience on iOS, Android, macOS, Windows, and Linux
- 🔐 **Firebase Authentication**: Secure user authentication and data management

### Communication
- 💬 **In-App Chat**: Direct messaging with responders
- 🎤 **Voice Features**: Voice calls for critical situations
- 📊 **Status Updates**: Real-time communication of emergency status

## 🏗️ Project Structure

```
ResQnow-AI-AR-based-emergency-app/
├── resqnow/                    # Main Flutter application
│   ├── lib/                    # Flutter app source code
│   │   ├── models/             # Data models
│   │   ├── screens/            # UI screens
│   │   ├── services/           # Business logic and API services
│   │   ├── widgets/            # Reusable UI components
│   │   └── main.dart           # App entry point
│   ├── android/                # Android platform-specific code
│   ├── ios/                    # iOS platform-specific code
│   ├── macos/                  # macOS platform-specific code
│   ├── windows/                # Windows platform-specific code
│   ├── linux/                  # Linux platform-specific code
│   ├── pubspec.yaml            # Flutter dependencies
│   └── README.md               # Flutter app documentation
├── backend/                    # Backend services (Python/Flask)
│   ├── app.py                  # Main backend application
│   ├── .env                    # Environment variables (ignored by git)
│   ├── requirements.txt        # Python dependencies
│   └── DEPLOYMENT.md           # Backend deployment guide
├── .gitignore                  # Git ignore rules
└── README.md                   # This file

```

## 🛠️ Tech Stack

### Frontend
- **Framework**: Flutter 3.0+
- **Language**: Dart
- **State Management**: [Your state management choice - e.g., Provider, Riverpod, GetX]
- **Database**: Firebase Firestore, Local SQLite
- **Authentication**: Firebase Authentication
- **UI/UX**: Material Design 3

### Backend
- **Framework**: Python Flask/FastAPI
- **Database**: PostgreSQL / MongoDB
- **Real-time Communication**: WebSockets / Firebase Realtime Database
- **APIs**: RESTful API with JWT authentication

### Third-Party Services
- **Firebase**: Authentication, Firestore, Push Notifications
- **Maps**: Google Maps / OpenStreetMap integration
- **BLE**: Flutter BLE Mesh / Bluetooth Plus plugins
- **Video/Voice**: Agora SDK / Twilio

## 📱 Platform Support

| Platform | Status | Requirements |
|----------|--------|--------------|
| **iOS** | ✅ Supported | iOS 12.0+ |
| **Android** | ✅ Supported | Android 5.0+ (API 21+) |
| **macOS** | ✅ Supported | macOS 10.14+ |
| **Windows** | ✅ Supported | Windows 10+ |
| **Linux** | ✅ Supported | GTK 3.0+ |
| **Web** | 🔄 In Development | Chrome, Firefox, Safari |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Git
- Android Studio (for Android development) or Xcode (for iOS development)
- Python 3.8+ (for backend services)

### Installation

1. **Clone the Repository**
```bash
git clone https://github.com/pranavaneechadi/ResQnow-AI-AR-based-emergency-app.git
cd ResQnow-AI-AR-based-emergency-app
```

2. **Navigate to Flutter App Directory**
```bash
cd resqnow
```

3. **Install Flutter Dependencies**
```bash
flutter pub get
```

4. **Get Packages for Platform-Specific Code**
```bash
flutter pub upgrade
```

### Running the App

#### On Emulator/Simulator
```bash
flutter run
```

#### On Physical Device
```bash
# List connected devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

#### Build for Production
```bash
# iOS
flutter build ios --release

# Android
flutter build apk --release
flutter build appbundle --release

# macOS
flutter build macos --release

# Windows
flutter build windows --release

# Linux
flutter build linux --release
```

## 🔧 Backend Setup (Optional)

If you plan to run the backend service:

1. **Navigate to Backend Directory**
```bash
cd backend
```

2. **Create Virtual Environment**
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. **Install Dependencies**
```bash
pip install -r requirements.txt
```

4. **Configure Environment Variables**
```bash
cp .env.example .env
# Edit .env with your configuration
```

5. **Run Backend Server**
```bash
python app.py
```

For detailed deployment instructions, see [backend/DEPLOYMENT.md](backend/DEPLOYMENT.md).

## 📚 Documentation

- **Flutter App Documentation**: See [resqnow/README.md](resqnow/README.md)
- **API Documentation**: See [backend/API.md](backend/API.md) (if available)
- **Contributing Guidelines**: See [CONTRIBUTING.md](CONTRIBUTING.md)
- **Architecture Documentation**: See [ARCHITECTURE.md](ARCHITECTURE.md) (if available)

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Code Coverage
```bash
flutter test --coverage
lcov --list coverage/lcov.info
```

## 🐛 Known Issues & Limitations

- BLE connectivity may vary on different Android devices
- iOS requires App Tracking Transparency permissions
- Backend deployment requires specific environment setup

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. **Fork the Repository**
```bash
# Click the 'Fork' button on GitHub
```

2. **Create a Feature Branch**
```bash
git checkout -b feature/your-feature-name
```

3. **Make Your Changes**
- Follow existing code style and conventions
- Write clear commit messages
- Add tests for new features

4. **Push to Your Fork**
```bash
git push origin feature/your-feature-name
```

5. **Create a Pull Request**
- Provide detailed description of changes
- Reference any related issues
- Wait for review and address feedback

### Code Style Guidelines
- Use Dart formatting: `dartfmt`
- Follow Flutter best practices
- Document complex functions with comments
- Use meaningful variable names

## 📋 Project Status

| Component | Status | Notes |
|-----------|--------|-------|
| Core Features | ✅ Complete | SOS alerts, location sharing |
| BLE Integration | ✅ Complete | Full device support |
| Firebase Integration | ✅ Complete | Auth & real-time database |
| Backend API | 🔄 In Progress | REST API development |
| Testing | 🔄 In Progress | Unit & integration tests |
| Documentation | ✅ Ongoing | Continuous improvement |
| Deployment | 🔄 In Progress | CI/CD pipeline setup |

## 📄 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

## 👥 Authors & Contributors

- **Lead Developer**: [Pranav Aneechadi](https://github.com/pranavaneechadi)
- **Contributors**: [List contributors here]

## 💬 Support & Contact

- **Issues**: [Create an issue](https://github.com/pranavaneechadi/ResQnow-AI-AR-based-emergency-app/issues)
- **Discussions**: [Join our discussions](https://github.com/pranavaneechadi/ResQnow-AI-AR-based-emergency-app/discussions)
- **Email**: [Your contact email]
- **Website**: [Your website if available]

## 🙏 Acknowledgments

- Flutter and Dart communities
- Firebase for backend services
- All contributors and supporters
- Emergency services and responders

## 📊 Repository Statistics

![Language Distribution](https://img.shields.io/github/languages/top/pranavaneechadi/ResQnow-AI-AR-based-emergency-app)
![Repo Size](https://img.shields.io/github/repo-size/pranavaneechadi/ResQnow-AI-AR-based-emergency-app)
![Last Commit](https://img.shields.io/github/last-commit/pranavaneechadi/ResQnow-AI-AR-based-emergency-app)

---

**Last Updated**: February 15, 2026

**Version**: 1.0.0

⭐ If you find this project helpful, please consider giving it a star!
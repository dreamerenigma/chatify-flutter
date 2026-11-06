# 📱 Chatify — Cross-Platform Messenger

Chatify is a modern, cross-platform messaging application built with Flutter, inspired by nature in its simplicity and ease of use.

Chatify brings people together through real-time messaging, audio and video calls, group conversations, and AI-powered assistance.

Designed with a focus on usability, performance, and a consistent experience across platforms.

<p align="center">
  <img src="/assets/vectors/logos/chatify_logo_blue.svg" width="250" alt="Chatify Logo">
</p>

---

## 🚀 Features

💬 Messaging
- Real-time messaging.
- Private conversations.
- Group chats and group management.
- Image and file sharing.
- Message history and synchronization.
- Real-time notifications.

📞 Audio & Video
- Audio calls.
- Video calls.
- WebRTC-based communication.

🤖 AI Assistant
- AI-powered conversations.
- Dedicated AI chat interface.
- Conversation history.
- Integration with configurable AI models and providers.

🔐 Authentication & Privacy
- Firebase Authentication.
- Google Sign-In.
- Secure authentication and authorization.
- Firebase-based application services.

🎨 Personalization
- Light and dark themes.
- Customizable interface colors.
- Consistent cross-platform user experience.

---

## 🧪 Demonstration (screenshots)

| Chat                              | Call                              | Group                               |
|-----------------------------------|-----------------------------------|-------------------------------------|
| ![](/assets/screenshots/chat.png) | ![](/assets/screenshots/call.png) | ![](/assets/screenshots/group.png) |

## 📱 Supported platforms

| Planform | Status | Notes |
|---|:---:|---|
| <img src="/assets/vectors/logos/android.svg" width="24"> | ✅ | Fully supported |
| <img src="/assets/vectors/logos/web.svg" width="24"> | ✅ | Fully supported |
| <img src="/assets/vectors/logos/microsoft.svg" width="24"> | ✅ | Fully supported |
| <img src="/assets/vectors/logos/ios.svg" width="24"> | 🚧 | Planned |
| <img src="/assets/vectors/logos/macos.svg" width="24"> | 🚧 | Planned |
| <img src="/assets/vectors/logos/linux.svg" width="24"> | ✅ | Fully supported |

Platform availability and feature support may vary depending on the application version.

## 🛠 Technology Stack

| Planform | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart    | Application programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Application data storage |
| WebRTC | Audio and video communication |
| NestJS | AI backend API |
| PostgreSQL | AI backend data storage |
| Prisma | Database access and ORM |
| Ollama | Local AI model execution |

Some technologies are used by separate application services and may require additional configuration

---

## ⚙️ Getting Started

Before running Chatify, install:

- Flutter SDK
- Dart SDK
- Git
- Android Studio or Visual Studio Code

Platform-specific development tools for your target platform

### 1. Clone the repository

```dart
git clone https://github.com/dreamerenigma/chatify-flutter.git
cd chatify-flutter
```

### 2. Installing dependencies

```dart
flutter pub get
```

### 3.Configure Firebase

Configure Firebase for your application using the official Firebase setup instructions.

Make sure the required platform configuration files are present:

- Android: google-services.json
- iOS: GoogleService-Info.plist
- Web: Firebase web application configuration
- Windows and Linux: platform-specific Firebase initialization, where supported

You can use the [FlutterFire](https://firebase.google.com/docs/flutter/setup) CLI to configure Firebase for supported platforms.

Important: Never commit private keys, service account credentials, access tokens, or other sensitive configuration files to the repository.

Create a file in the `lib/config.dart` directory and add your API keys, tokens, and other settings:

```dart
const String googleClientId = 'YOUR_GOOGLE_CLIENT_ID';
const String googleClientSecret = 'YOUR_GOOGLE_CLIENT_SECRET';
```

### 4. Configure the backend

For Android: ```dart flutter run -d android```

For Web: ```dart flutter run -d chrome```

For Windows: ```dart flutter run -d windows```

For Linux: ```flutter run -d linux```

## 📦 Building for Production

Android APK: ```dart flutter build apk --release```

Android App Bundle: ```flutter build appbundle --release```

Web: ```flutter build web --release```

Windows: ```flutter build windows --release```

Linux: ```flutter build linux --release```

Build availability depends on the installed Flutter SDK and platform development environment.

---

## 📚 Documentation

Additional project documentation:

| Planform | Purpose |
|---|---|
| [CONTRIBUTING.md](./CONTRIBUTING.md) | Contribution and development guidelinest |
| [CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md) | Community standards |
| [SECURITY.md](./SECURITY.md) | Security vulnerability reporting |
| [MANIFESTO.md](./MANIFESTO.md) | Input Studios development principles |
| [THIRD_PARTY_NOTICES.md](./docs/THIRD_PARTY_NOTICES.md) | Third-party licenses and attributions |
| [ARCHITECTURE.md](./ARCHITECTURE.md) | Project architecture |

## 🤝 Contributing

Contributions, suggestions, bug reports, and feature requests are welcome!

Before contributing, please read our Contributing Guidelines and Code of Conduct.

We appreciate every contribution that helps improve Chatify.

## 🔒 Security

If you discover a potential security vulnerability, please report it responsibly.

Read our Security Policy for instructions on submitting security reports.

Please do not disclose security vulnerabilities publicly before coordinating with the project maintainers.

### 📄 Licenses

Chatify and its third-party dependencies may be distributed under different licenses.

For information about third-party software, copyright notices, and attribution requirements, see [Third-Party Notices](docs/THIRD_PARTY_NOTICES.md).

The license governing Chatify itself is specified in the repository's LICENSE file.

## 🏢 Input Studios

Chatify is developed under Input Studios.

We believe in creating useful, accessible, and thoughtfully designed software.

Our goal is to build products that make everyday digital communication simpler and more convenient.

<p align="center">
  Made with ❤️ by <strong>Input Studios</strong>
</p>

###

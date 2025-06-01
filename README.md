# BetPot

A social goal-setting app where users create symbolic challenges and track their progress with friends.

## Features

- Create and join bets with customizable challenges
- Track daily or weekly check-ins
- Compete with friends and maintain streaks
- Earn rewards for completing challenges
- Private and public bet visibility options

## Getting Started

### Prerequisites

- Flutter SDK (>=3.2.0)
- Dart SDK (>=3.2.0)
- Firebase project with:
  - Authentication
  - Cloud Firestore
  - Analytics
  - Performance Monitoring

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/betpot.git
   cd betpot
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure Firebase:
   - Create a new Firebase project
   - Add Android and iOS apps
   - Download and add the configuration files:
     - Android: `google-services.json` to `android/app/`
     - iOS: `GoogleService-Info.plist` to `ios/Runner/`

4. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── core/
│   ├── config/      # App configuration
│   ├── di/          # Dependency injection
│   ├── theme/       # App theme
│   └── utils/       # Utility functions
├── domain/
│   └── bet/
│       ├── models/  # Domain models
│       └── services/ # Core services
└── features/
    ├── explore/     # Bet discovery
    ├── track/       # Bet tracking
    ├── friends/     # Social features
    └── profile/     # User profile
```

## Development

### Code Style

- Follow the [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Use [flutter_lints](https://pub.dev/packages/flutter_lints) for linting
- Run `flutter analyze` to check for issues

### Testing

- Unit tests: `flutter test`
- Widget tests: `flutter test test/widget_test.dart`
- Integration tests: `flutter test integration_test`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

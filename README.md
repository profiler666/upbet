# BetPot

BetPot is a social goal-setting app where users create symbolic challenges ("bets") for themselves or others. Each challenge includes a reward pot made of symbolic monetary and non-monetary contributions. Progress is tracked through a check-in system, and other users can boost motivation by contributing to the pot. If the challenge is completed successfully, the participant wins the entire pot.

## Features
- Place and join social bets with friends
- Symbolic reward pots (monetary & non-monetary)
- Public feed of challenges
- Check-in system with streaks and jokers
- Guest access and Google sign-in
- Firebase integration (Firestore, Auth, Remote Config, Analytics, Performance)

## Tech Stack
- Flutter (Dart)
- Firebase (Firestore, Auth, Remote Config, Analytics, Performance)
- flutter_bloc, get_it, injectable
- Modern UI with Pokémon GO-inspired theme

## Getting Started

1. **Clone the repo:**
   ```sh
   git clone https://github.com/YOUR_GITHUB_USERNAME/betpot.git
   cd betpot
   ```
2. **Install dependencies:**
   ```sh
   flutter pub get
   ```
3. **Add Firebase config:**
   - Place your `google-services.json` in `android/app/`
   - Place your `GoogleService-Info.plist` in `ios/Runner/`
4. **Run the app:**
   ```sh
   flutter run
   ```

## Contributing
Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

## License
[MIT](LICENSE)

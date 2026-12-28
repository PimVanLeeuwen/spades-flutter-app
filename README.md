# ♠️ Scorebord

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.50+-02569B?logo=flutter" alt="Flutter Version">
  <img src="https://img.shields.io/badge/Dart-3.14+-0175C2?logo=dart" alt="Dart Version">
  <img src="https://img.shields.io/badge/Platform-Web-lightgrey" alt="Platforms">
  <img src="https://img.shields.io/badge/License-MIT-green" alt="License">
</p>

A scoreboard for the card games **Spades** and **Boeren Bridge**, built with Flutter for the web. The app itself is in Dutch.

🌐 **Live app**: [spades.pvleeuwen.com](https://spades.pvleeuwen.com/)

---

## ✨ Features

### Spades

- 📝 **Bids per player, tricks per team**: filling in one team's tricks fills in the other's
- 🎯 **Nil**: marked as made or failed, and checked against the tricks
- 🎒 **Bags**: counted for you, including the penalty at 10
- 🏆 **Win**: the score lines of the whole game draw themselves and end in a spade

### Boeren Bridge

- 👥 **2 to 10 players**, and as many rounds as you like
- ➕ **-10, -2, +2 and +10** for every player
- 💡 **Soft warnings** for scores that look like a mistake, which never stop you
- 🤝 **Finish when you want**: the highest total wins, and a tie shares the win

### Both games

- ✏️ **Correct or delete any round**, also after the game: the score and the winner are worked out again
- 💾 **Saved on your device** after every tap, with a history of all games
- 👤 **Player suggestions** from earlier games
- 📶 **Works offline** and can be installed on your home screen
- 🔒 **No accounts and no tracking**: games never leave the device

---

## 📲 Install on a Phone

- **iPhone**: open the site in Safari, tap Share and then "Add to Home Screen" ("Zet op beginscherm").
- **Android**: open the site in Chrome, tap the menu and then "Install app" or "Add to Home screen".

Open the app once with a connection. After that it also works without one. A new version is downloaded in the background and used the next time you open the app.

On an iPhone the installed app keeps its own games: those you saved in Safari do not move along. Clearing the browser's data for the site also deletes the games.

---

## 🏗️ Project Structure

```
lib/
├── main.dart     # App entry point, routes and theme
├── colors.dart   # Colour palette
├── spades/       # Rules, scoring and game of Spades
├── bridge/       # Rules and game of Boeren Bridge
├── games/        # Saved games: storage, state and shared texts
├── screens/      # Home, history and a score screen per game
└── widget/       # Cards, buttons, editors and the score line chart
tool/
└── prepare_offline.dart   # Lists the files of a build for offline use
web/              # Start page, icons, manifest and service worker
test/             # Tests of the rules, the storage and every screen
```

The rules in `spades/` and `bridge/` do not depend on any screen. Games are immutable: every change gives a new game, which is saved right away.

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.50+)
- Dart SDK (3.14+)
- An IDE (VS Code, Android Studio, or IntelliJ)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/PimVanLeeuwen/spades_flutter_app.git
   cd spades_flutter_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run -d chrome
   ```

### Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

### Building

```bash
flutter build web --no-web-resources-cdn
dart run tool/prepare_offline.dart
```

The first command bundles the engine and the font, so the app loads nothing from other servers. The second one prepares the build for offline use. Every push to `main` does both and publishes the result to GitHub Pages.

---

## 🎴 Spades Rules

| Scenario | Points |
|----------|--------|
| Make your bid | +10 × tricks bid |
| Fail your bid | -10 × tricks bid |
| Overtricks (bags) | +1 each |
| Every 10 bags | -100 penalty |
| Nil bid made | +100 |
| Nil bid failed | -100 |

**Winning**: a team wins at the end of a round when it is ahead with 500 points or more, or when it leads by 500 points. A tie plays on.

## 🃏 Boeren Bridge Scores

A correct bid gives 10 points plus 2 per trick, a wrong one costs 2 per trick you are off. Groups play with their own rules, so the app only points out scores that are unlikely with these:

- odd scores
- 0 to +8
- more or less than possible when all 52 cards are dealt, for example above +36 or below -26 with 4 players

---

## 🛠️ Tech Stack

| Technology | Purpose |
|------------|---------|
| **Flutter** | UI framework |
| **Riverpod** | State management |
| **GoRouter** | Declarative routing |
| **shared_preferences** | Storage on the device |
| **UUID** | Unique identifier generation |

---

## 📚 Learning Resources

If you're using this project to learn Flutter, here are helpful resources:

- 📖 [Flutter Documentation](https://docs.flutter.dev/)
- 🎥 [Flutter YouTube Channel](https://www.youtube.com/c/flutterdev)
- 📦 [Riverpod Documentation](https://riverpod.dev/)
- 🗺️ [GoRouter Documentation](https://pub.dev/packages/go_router)

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

## 👨‍💻 Author

**Pim van Leeuwen**


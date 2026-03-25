# weekendforge

**weekendforge** is a modular, cross-platform productivity and AI assistant app built with Flutter. It helps users manage tasks, decisions, logs, and AI-powered workflows, with a focus on extensibility, modern UI/UX, and offline-first operation.

---

## Features

- **Vault**: Securely store and manage notes, ideas, and files.
- **Stage**: Organize and prioritize tasks or projects into actionable stages.
- **Build Log**: Track progress, sprints, and daily accomplishments with immutable logs.
- **Decision Log**: Log decisions and rationales for future reference.
- **History**: Review past actions, logs, and outcomes.
- **AI Integration**: Leverage AI for chat, summarization, and research gap analysis.
- **Notifications**: Local reminders and alerts for tasks, sprints, and deadlines.
- **PDF Export**: Generate terminal-styled PDF reports for sprints and history.
- **Voice Input**: Capture notes and commands via speech-to-text.
- **Responsive UI**: Adapts to all device sizes using Sizer.
- **Offline Support**: Works seamlessly with local storage and background sync.

---

## Architecture

The project follows a clean, layered architecture:

- **lib/core/**: Core utilities, dependency injection, error handling, use cases, and shared logic.
- **lib/domain/**: Domain logic and repository interfaces.
- **lib/data/**: Data sources and repository implementations.
- **lib/presentation/**: UI screens and widgets for each feature.
- **lib/services/**: Platform and network services (background sync, notifications, PDF export, AI, stats, log, storage).
- **lib/widgets/**: Reusable UI components (navigation, error, icons, images, skeletons, etc.).
- **lib/theme/**: App theming and style.
- **lib/routes/**: App navigation and route definitions.

### Modular Feature Codegen

The `generate_repos.py` script scaffolds new features (vault, stage, build_log, decision, history, ai) with domain, data source, and repository layers for rapid extensibility.

---

## Key Services

- **BackgroundSyncService**: Watches connectivity and flushes pending queue to backend when online.
- **LocalStorageService**: Manages vault entries, timer state, and pending sync queue using SharedPreferences.
- **NotificationService**: Facade for local notifications (reminders, deadlines, sprints, synthesis alerts).
- **PdfExportService**: Generates and shares terminal-styled PDFs for sprint reflections and history.
- **PerplexityResearchService**: Integrates with AI to surface missing research angles for vault topics.
- **BuildLogService**: Persistent, append-only build log for sprints and stages.
- **StatsService**: Tracks daily streaks, sprint counts, and local leaderboard.
- **TerminalEffectsService**: Provides CRT scanline and glitch effects for retro terminal UI.

---

## Getting Started

### Prerequisites

- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Android Studio or Xcode (for mobile builds)

### Installation

1. **Clone the repository:**

   ```sh
   git clone <repo-url>
   cd weekendforge
   ```

2. **Install dependencies:**

   ```sh
   flutter pub get
   ```

3. **Run the app:**
   ```sh
   flutter run
   ```

### Web

To run on web:

```sh
flutter run -d chrome
```

---

## Asset & Dependency Management

- All assets must be placed in `assets/` or `assets/images/` only.
- Do **not** add new asset directories (e.g., `assets/svg/`, `assets/icons/`).
- Use Google Fonts via the `google_fonts` package; do **not** add local font files.
- Core dependencies are locked in `pubspec.yaml` and should not be removed or modified unless extending features.

---

## Contribution

1. Fork the repo
2. Create your feature branch (`git checkout -b feature/YourFeature`)
3. Commit your changes (`git commit -am 'Add new feature'`)
4. Push to the branch (`git push origin feature/YourFeature`)
5. Open a pull request

---

## Developer Notes

- **Error Handling**: Custom error widget for graceful error display. Device orientation is locked to portrait for consistent UX.
- **Extensibility**: Add new features by following the modular pattern in `generate_repos.py` and the layered architecture.
- **State Management**: Uses Riverpod for robust, testable state management.
- **Offline-First**: All user data is stored locally and synced when online.
- **AI Integration**: PerplexityResearchService and chat completion services enable AI-powered workflows.
- **PDF Export**: Terminal-styled PDF reports for sprints and history can be generated and shared natively.
- **Notifications**: Local notifications for deadlines, reminders, and sprint events are supported on mobile.
- **UI/UX**: Responsive layouts, terminal effects, and modern design principles throughout.

---

## License

MIT License. See [LICENSE](LICENSE) for details.

---

## Credits

- Built with Flutter and open-source packages.
- Inspired by productivity and AI assistant workflows.

---

## iOS Launch Screen Assets

You can customize the iOS launch screen by replacing the image files in `ios/Runner/Assets.xcassets/LaunchImage.imageset/`.
Or open the Xcode project and drop in your desired images.

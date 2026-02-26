# Quiz Learning App

Flutter Developer Assessment submission for a responsive Quiz Learning App that runs on **Web** and **Mobile**.

## Overview

This app implements a complete quiz gameplay loop using the Open Trivia DB API:

1. Home tab with user/profile progress and category list.
2. 3-second animated countdown before each quiz.
3. Timed quiz experience (1 minute per question).
4. Immediate answer feedback (correct/incorrect) with visual highlighting.
5. Results screen with summary and score updates.
6. Return to Home with persisted progress.

## Requirement Coverage

| Assessment Requirement | Status |
| --- | --- |
| Responsive app for Web + Mobile | ✅ Implemented |
| Clean modular structure + dependency injection | ✅ `get_it` + layered architecture |
| State management for quiz/user session | ✅ `flutter_bloc` |
| Routing with GoRouter | ✅ `GoRouter` + `ShellRoute` |
| Home screen with user info + progress | ✅ Implemented |
| 5 quiz categories with progress | ✅ Implemented |
| Includes General Knowledge, Math, English categories | ✅ Implemented |
| Fetch 10 questions from Open Trivia DB | ✅ Implemented |
| 3..2..1 timer animation before quiz | ✅ Implemented |
| Hide bottom tab during quiz flow | ✅ Implemented (root navigator routes) |
| Question progress (e.g. 3/10 and %) | ✅ Implemented |
| 1-minute timer per question with progress bar | ✅ Implemented |
| Immediate answer feedback + correct/incorrect label | ✅ Implemented |
| Highlight correct (green) and wrong (red) answer | ✅ Implemented |
| Auto-advance to next question after 1 second | ✅ Implemented |
| Result screen + navigate back home + update score/progress | ✅ Implemented |
| Loading and error handling | ✅ Implemented |
| Unit/widget tests (at least one) | ✅ Implemented |

## Project Structure

```text
lib/
  app.dart
  main.dart
  core/
    constants/
    di/
    router/
    theme/
    utils/
  data/
    models/
    repositories/
    services/
  presentation/
    blocs/
      quiz/
      user/
    screens/
      countdown/
      home/
      quiz/
      result/
      shell/
    widgets/

test/
  home_screen_test.dart
  quiz_bloc_test.dart
```

## Tech Stack

- Flutter (Material 3)
- `flutter_bloc` for state management
- `go_router` for navigation
- `get_it` for dependency injection
- `http` for API calls
- `shared_preferences` for local persistence
- `cached_network_image` for avatar loading
- `bloc_test` + `mocktail` + `flutter_test` for tests

## App Flow

1. **Home** shows user avatar, name, rank, score, and overall quiz progress.
2. User taps a category; app dispatches `LoadQuiz` and fetches 10 questions.
3. **Countdown** screen animates `3 → 2 → 1`.
4. **Quiz** screen shows:
   - current question index + percentage
   - question content + options
   - 60-second timer progress bar
5. User selects an answer:
   - timer stops
   - correct/incorrect feedback appears
   - answer borders highlight correctly
6. After a 1-second feedback delay, next question appears.
7. On completion, **Result** screen shows total score/percentage.
8. Returning to Home updates user score and category progress.

## API Integration

Base endpoint:

- `https://opentdb.com/api.php`

Query pattern used:

- `amount=10`
- `category=<categoryId>`
- `difficulty=easy`
- `type` is intentionally omitted to allow mixed question types (multiple + boolean)

Current category mapping:

| Category Name | Open Trivia DB Category ID |
| --- | --- |
| General Knowledge | 9 |
| Mathematics | 19 |
| English | 10 |
| Science & Nature | 17 |
| History | 23 |

## Setup and Run

### Prerequisites

- Flutter **3.41.2** (stable)
- Dart **3.11.0**
- Xcode / Android SDK tooling (for iOS/Android builds)

### Install

```bash
flutter pub get
```

### Run on Web

```bash
flutter run -d chrome
```

### Run on Android

```bash
flutter run -d android
```

### Run on iOS (macOS only)

```bash
flutter run -d ios
```

## Testing and Validation

### Static Analysis

```bash
flutter analyze
```

### Test Suite

```bash
flutter test
```

### Build Verification

```bash
flutter build web
flutter build apk --debug
```

Validation was executed locally on **February 26, 2026** and all commands above passed.

## Design Decisions

- **BLoC architecture** for predictable event-driven quiz state transitions.
- **ShellRoute + root routes** to keep bottom navigation on Home while hiding it in countdown/quiz/result flows.
- **Mixed question type support** by not constraining API `type`, then rendering based on each question’s type.
- **SharedPreferences persistence** for user summary and per-category quiz progress.
- **Graceful UX states** for loading, time expiration, and API error handling.

## Bonus Features Implemented

- Local storage persistence for user and category progress.
- Responsive layout adjustments for narrow and wide screens.
- Countdown, question transitions, timer bar animations, and animated score visualization.
- HTML entity decoding for clean question/answer text.


# UniFlow

**UniFlow** is an intelligent productivity hub for university students. It combines AI-powered task extraction, smart scheduling, attendance tracking, and motivational analytics to help students stay ahead of deadlines with clarity and focus.

## Features

- **Dashboard** — Adaptive home screen with streak tracking, GPA stats, today's classes, and upcoming assignments
- **Timetable** — Weekly schedule with OCR-style import and manual class entry
- **Assignments** — AI text parser for WhatsApp/LMS announcements with urgency scoring
- **Analytics** — GPA predictor with grade simulator and attendance tracker with safe-bunk calculator
- **Profile** — Student profile with onboarding and local persistence via Hive

## Tech Stack

- Flutter + Dart
- Riverpod (state management)
- GoRouter (navigation)
- Hive (local storage)
- fl_chart (analytics charts)
- flutter_animate (UI animations)

## Getting Started

```bash
flutter pub get
flutter run
```

## Project Structure

```text
lib/
├── core/           # Theme, services (Hive, OCR, router)
├── features/       # Feature modules (auth, dashboard, timetable, etc.)
└── widgets/        # Shared UI components (glass cards, buttons)
```

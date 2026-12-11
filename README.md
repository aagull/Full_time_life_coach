<div align="center">

# Prolife — Full-Time AI Life Coach

**An AI-powered mobile life coach for personalized nutrition, workout routines, and daily habit tracking.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/Supabase-Auth%20%26%20Edge%20Functions-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![Gemini AI](https://img.shields.io/badge/Google%20Gemini-Generative%20AI-4285F4?logo=googlegemini&logoColor=white)](https://ai.google.dev)

</div>

---

## Overview

**Prolife** is a cross-platform Flutter application backed by Supabase and Google Gemini AI. It combines daily calorie and meal analysis, adaptive workout plans, voice-assisted routine management, and real-time habit tracking (steps, water, streaks) into a single personalized coaching experience.

---

## Screenshots

<div align="center">

| Home Dashboard & Streak | AI Calorie & Meal Analysis | Workout Plan & Difficulty | Active Workout & Video Guide |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home-dashboard.jpeg" width="210" alt="Home Dashboard" /> | <img src="docs/screenshots/ai-calories.jpeg" width="210" alt="AI Calorie Tracking" /> | <img src="docs/screenshots/workout-plan.jpeg" width="210" alt="Workout Plan" /> | <img src="docs/screenshots/active-workout.jpeg" width="210" alt="Active Workout" /> |

</div>

---

## Key Features

- **Personalized Onboarding:** Collects user goals, physical metrics, daily availability/schedule, and food allergens to tailor recommendations.
- **AI Meal & Calorie Analysis:** Log meals by snapping a photo or describing them via voice/text; powered by Gemini AI (`analyze-meal` Edge Function).
- **Daily AI Advice:** Contextual nutrition and lifestyle tips generated from recent activity and meal logs (`generate-daily-advice`).
- **AI Life Coach Chat:** Conversational assistant that answers questions and extracts actionable insights (`chat-assistant`).
- **Smart Routine & Voice Events:** Generates weekly schedules (`weekly-routine-generator`) and supports voice-triggered routine updates (`routine-voice-event`).
- **Interactive Workouts:** Multi-level workout plans with set/rest tracking and in-app exercise demonstration videos.
- **Habit & Health Tracking:** Built-in step counter (`pedometer`), water intake tracker, calorie ring, and local notification reminders.
- **Authentication:** Email/password and Google Sign-In integrated with Supabase Auth.

---

## Architecture & Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Mobile App** | Flutter, Dart (`^3.10.8`), `supabase_flutter`, `google_sign_in`, `pedometer`, `speech_to_text`, `image_picker`, `video_player`, `flutter_local_notifications` |
| **Backend** | Supabase (PostgreSQL, Auth, Row-Level Security, Deno Edge Functions) |
| **AI Engine** | Google Generative AI (`@google/generative-ai`) |

### Project Structure

```text
.
├── docs/
│   ├── screenshots/                  # App UI screenshots
│   └── database-schema.csv           # Supabase table & column reference
└── flutter_application_1/
    ├── lib/
    │   ├── main.dart                 # App entry point, theme & onboarding
    │   ├── home_screen.dart          # Main navigation shell
    │   ├── home_tab.dart             # Dashboard, streak & trackers
    │   ├── calories_page.dart        # AI meal logging & calorie tracker
    │   ├── workouts_tab.dart         # Workout categories, levels & video player
    │   ├── routine_screen.dart       # Weekly AI routine & voice events
    │   ├── profile_screen.dart       # User profile & preferences
    │   └── services/                 # Auth, chat, meal, step, water & notification services
    ├── supabase/
    │   ├── functions/                # Edge Functions (analyze-meal, chat-assistant, etc.)
    │   ├── routine_plans.sql
    │   ├── step_tracking.sql
    │   └── water_tracking.sql
    ├── .env.example                  # Environment variable template
    └── pubspec.yaml
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.10.8`)
- A [Supabase](https://supabase.com) project
- A [Google Gemini API](https://ai.google.dev) key (configured in Supabase Edge Function secrets)

### 1. Clone & Configure Environment

```bash
git clone https://github.com/aagull/Full_time_life_coach.git
cd Full_time_life_coach/flutter_application_1
cp .env.example .env
```

Fill in `.env` with your own credentials:

```env
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
GOOGLE_WEB_CLIENT_ID=your-google-web-client-id.apps.googleusercontent.com
```

### 2. Set Up Supabase

1. Run the SQL scripts in `flutter_application_1/supabase/` (`routine_plans.sql`, `step_tracking.sql`, `water_tracking.sql`) in your Supabase SQL Editor.
2. Deploy the Edge Functions in `flutter_application_1/supabase/functions/` and set your `GEMINI_API_KEY` secret in Supabase.

### 3. Run the App

```bash
flutter pub get
flutter run
```

---

## Contributors

- **Ahmet Gül** ([@aagull](https://github.com/aagull))
- **Şehriban M.**

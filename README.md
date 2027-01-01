# 🧭 Tripline (Smart AI Travel Ecosystem)

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![State Management](https://img.shields.io/badge/State-Provider-blue)](https://pub.dev/packages/provider)
[![Backend](https://img.shields.io/badge/Backend-Supabase-green?logo=supabase)](https://supabase.com)
[![AI Engine](https://img.shields.io/badge/AI-Groq%20Llama%203.3%2070B-orange?logo=meta)](https://console.groq.com)
[![Database](https://img.shields.io/badge/Database-PostgreSQL%20RLS-blue?logo=postgresql)](https://postgresql.org)
[![License](https://img.shields.io/badge/License-Proprietary-red)]()

A cross-platform Flutter travel application ecosystem. Tripline provides 8 travel planning features, user authentication with brute-force protection, cloud-synced favorites, interactive map tiles, digital travel journaling, expense cost-splitting, trip buddy matching, and a Web Admin Dashboard for moderation and system audit logging.

---

## 📸 Core Features Overview

### 1. 🤖 AI Itinerary Generator (Groq Llama 3.3 70B)
- Generates instant multi-day travel itineraries based on selected destinations and travel style (Budget, Luxury, Family, Adventure).
- Includes an interactive, context-aware 24/7 AI travel assistant with quick-prompt chips.

### 2. 🧳 Trip Planner & Expense Tracker
- Allows users to create custom trip itineraries, group multiple destinations, and log expenses by category (Food, Transport, Lodging, Activities).
- Calculates total trip expenditure and compares spending against destination average budget benchmarks.

### 3. 📖 Digital Travel Journal
- Enables travelers to create journal entries with notes and photo links for each stop during a trip.
- Includes social share integration to export formatted journal summaries to friends and social apps.

### 4. 🛂 Travel Requirements & Visa Assistant
- Evaluates origin-to-destination passport requirements and alerts travelers to required visas or entry forms.
- Features intelligent domestic travel detection (e.g., Pakistan → Pakistan) to automatically confirm visa-free domestic travel.

### 5. 👥 Trip Buddy Matchmaker
- Matches travelers planning to visit the same destination during overlapping date ranges.
- Filters and displays user profiles with contact options to connect before or during trips.

### 6. 📱 QR Code Trip Export & Import
- Generates custom QR codes for any user trip.
- Enables instant peer-to-peer trip importing via QR scanning without manual data entry.

### 7. 💬 Ask Locals Q&A Board & Community Hidden Gems
- Community board for travelers to ask questions and receive crowd-sourced answers from locals.
- Allows users to submit secret spots (Hidden Gems) which route through an Admin Moderation workflow before public display.

### 8. 🎧 Audio Guide & Real-Time Local Pulse
- Integrated TTS text-to-speech audio narration for destination descriptions and highlights.
- Fetches live weather conditions (temperature, icon) and Air Quality Index (AQI) snapshots for destination coordinates.

---

## 🛠️ Technology Stack & Architecture

### Tech Stack
| Category | Technology / Package | Purpose |
| :--- | :--- | :--- |
| **Framework** | Flutter (Dart SDK ^3.3.0) | Cross-platform mobile (Android & iOS) and web application |
| **State Management** | Provider (`provider: ^6.1.2`) | Reactive state management, theme switching, and localization |
| **Backend & Auth** | Supabase (`supabase_flutter: ^2.5.6`) | User Auth (Email/Password), PostgreSQL database with RLS policies |
| **AI Processing** | Groq API (`http: ^1.2.1`) | High-speed REST calls to `llama-3.3-70b-versatile` AI model |
| **Maps & Tiles** | Flutter Map (`flutter_map: ^7.0.2`, `latlong2`) | Interactive open-source maps using CartoDB Voyager and OpenStreetMap tiles |
| **Notifications** | Local Notifications (`flutter_local_notifications: ^17.0.0`) | Local push reminders and update alerts |
| **Local Storage** | Dotenv (`flutter_dotenv: ^5.1.0`) & Shared Preferences | Environment variables and client-side settings persistence |
| **Admin Web UI** | Flutter Web (`fl_chart`, `data_table_2`) | Analytics, audit logging, and data moderation dashboard |

---

## 📁 Codebase Architecture

```text
lib/
├── main.dart                       # Application entry point, Supabase, Dotenv & Notification init
├── l10n/                           # Internationalization & localization assets
├── models/                         # Data models (DestinationModel, ReviewModel, etc.)
│   ├── destination_model.dart
│   └── review_model.dart
├── services/                       # API clients, DB interfaces, & business logic
│   ├── ai_service.dart             # Groq AI Llama 3.3 integration client
│   ├── audio_tour_service.dart     # Text-to-speech audio guide narration
│   ├── currency_service.dart      # Real-time / fallback currency converter
│   ├── local_pulse_service.dart    # Air quality and safety metrics API
│   ├── login_guard.dart            # Client-side lockout protection service
│   ├── notification_service.dart   # Push notification manager
│   ├── supabase_data_service.dart  # Supabase database queries & CRUD operations
│   ├── supabase_service.dart       # Supabase initialization wrapper
│   ├── visa_checklist_service.dart # Visa requirement lookup & auto packing list generator
│   └── weather_service.dart        # Weather API service
├── theme/                          # Design tokens, AppColors, ThemeProvider, LocaleProvider
│   ├── app_colors.dart
│   ├── locale_provider.dart
│   └── theme_provider.dart
├── utils/                          # Helper classes and UI utilities
│   ├── app_toast.dart
│   ├── result.dart
│   └── validators.dart
├── widgets/                        # Reusable UI widgets
│   ├── change_password_dialog.dart
│   ├── destination_card.dart
│   └── vista_logo.dart
└── screens/                        # 26 Screen implementations
    ├── admin_screen.dart
    ├── ai_screen.dart
    ├── detail_screen.dart
    ├── favorites_screen.dart
    ├── home_screen.dart
    ├── landmark_scan_screen.dart
    ├── login_screen.dart
    ├── main_shell.dart
    ├── map_screen.dart
    ├── map_screen_tab.dart
    ├── notifications_screen.dart
    ├── onboarding_screen.dart
    ├── privacy_policy_screen.dart
    ├── profile_screen.dart
    ├── qr_scan_screen.dart
    ├── settings_menu.dart
    ├── settings_screen.dart
    ├── signup_screen.dart
    ├── splash_screen.dart
    ├── support_screen.dart
    ├── terms_screen.dart
    ├── travel_stats_screen.dart
    ├── trip_blueprint_screen.dart
    ├── trip_buddies_screen.dart
    ├── trip_detail_screen.dart
    ├── trip_journal_screen.dart
    └── trip_planner_screen.dart

tripline_admin_dashboard/            # Standalone Web Admin Dashboard project
├── lib/
│   ├── main.dart
│   ├── screens/                    # Admin Login, Dashboard, Audit Log, Moderation, Manage Destinations
│   ├── services/                   # Admin Auth & Data services
│   └── theme/                      # Web dashboard styling
└── pubspec.yaml
```

---

## 🗺️ System Architecture & Navigation Route Map

### 🏗️ High-Level System Architecture

```mermaid
graph TD
    User([📱 Mobile User / Traveler]) -->|HTTPS / REST| MobileApp[Tripline Flutter App]
    Admin([🖥️ Admin Moderator]) -->|HTTPS / Web| AdminWeb[Tripline Web Admin Dashboard]

    subgraph Backend & Services
        MobileApp -->|Auth & Database Queries| Supabase[(Supabase PostgreSQL Database)]
        AdminWeb -->|Moderation & Audit Logs| Supabase
        MobileApp -->|AI Prompts / Itinerary Generation| GroqAPI[Groq AI Cloud - Llama 3.3 70B]
        MobileApp -->|Air Quality & Weather| WeatherAPI[Open-Meteo & Air Quality API]
        MobileApp -->|Map Tiles| CartoDB[CartoDB / OpenStreetMap Services]
    end
```

---

### 🔄 Navigation & Route Map

```mermaid
graph TD
    A[Splash Screen] -->|First Run| B[Onboarding]
    A -->|Onboarding Done & Signed Out| C[Login Screen]
    A -->|Authenticated| D[Main Shell / Home Screen]

    B --> C
    C --> E[Signup Screen]
    
    D --> F[Destination Detail Screen]
    D --> G[AI Assistant Chat]
    D --> H[Trip Planner Screen]
    D --> I[Favorites Screen]
    D --> J[Map Screen]
    D --> K[Profile / Settings Screen]

    F --> L[Ask AI for Itinerary]
    F --> M[View Interactive Map]
    F --> N[Write Review / Ask Locals Q&A]
    F --> O[Submit Hidden Gem]

    H --> P[Trip Detail Screen]
    P --> Q[Expense Tracker]
    P --> R[Trip Journal Log]
    P --> S[Generate AI Trip Blueprint]
    P --> T[Trip Buddy Matcher]
    P --> U[Share via QR Code]
```

---

## 🎨 Design System & UI Specifications

The application uses a refined, modern travel color system defined in [app_colors.dart](lib/theme/app_colors.dart):

- **Primary Brand**: Deep Navy (`#0F172A`), Slate Blue (`#1E293B`)
- **Accent & Luxury**: Horizon Gold (`#D97706`), Warm Amber (`#F59E0B`)
- **Card Tint & Surface**: Soft Gray (`#F8FAFC`), Pure White (`#FFFFFF`)
- **Typography**: Playfair Display (Headings) & Nunito / Poppins (Body Text)
- **Gradients**: Custom `darkGradient` and glassmorphism frosted overlays.

---

## 🚀 Local Development Setup

### Prerequisites
- Flutter SDK `^3.3.0` or latest stable version.
- Dart SDK `^3.3.0`.
- Android Studio / VS Code with Flutter extensions.

### Installation Steps

1. **Clone the repository**:
   ```bash
   git clone https://github.com/QaswarSarfrazcodes/tripline-travel-app.git
   cd tripline-travel-app
   ```

2. **Install Flutter dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Environment Variables**:
   Create a `.env` file in the root directory:
   ```env
   SUPABASE_URL=https://<your-supabase-project>.supabase.co
   SUPABASE_ANON_KEY=<your-supabase-anon-key>
   GROQ_API_KEY=<your-groq-api-key>
   ```

4. **Run Unit & Widget Tests**:
   ```bash
   flutter test
   ```

5. **Run the Mobile App**:
   ```bash
   flutter run
   ```

6. **Run the Web Admin Dashboard**:
   ```bash
   cd tripline_admin_dashboard
   flutter pub get
   flutter run -d chrome \
     --dart-define=SUPABASE_URL=https://<your-supabase-project>.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=<your-supabase-anon-key>
   ```

---

## ⚠️ Limitations & Planned Improvements

- **LLM itinerary verification**: AI-generated itineraries are currently unverified against real-world POI coordinates or opening hours; planned work adds an OpenStreetMap verification pass to measure and reduce itinerary hallucinations.
- **Database security**: Ensure Row Level Security (RLS) is enabled on every Supabase table before production deployment.
- 🔄 **Continuous UI/UX Polish**: Ongoing micro-animation refinements and dark mode optimizations across all screens.
- ⚡ **Offline Data Syncing**: Enhancing local caching for offline itinerary edits with automatic cloud sync upon reconnection.
- 🤖 **Advanced AI Features**: Incorporating multi-city travel routing, budget constraint sliders, and voice-assisted itinerary generation.
- 🌐 **Expanded Localization**: Expanding localization support (Urdu, French, Spanish) across all app flows.
- 📊 **Enhanced Admin Analytics**: Introducing engagement visualization charts and automated content moderation tools in the Web Dashboard.

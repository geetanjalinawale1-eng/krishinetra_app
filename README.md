# KrishiNetra — Offline-First Soil Intelligence Platform

KrishiNetra helps farmers scan soil, get crop and fertilizer recommendations, and access agricultural schemes — designed to work in low-connectivity areas, with AI-powered analysis (via Gemini) when a connection is available.

## Features

- **Soil scan & AI analysis** — capture soil/crop images and get recommendations powered by Gemini, with an offline rule-based fallback when there's no connection.
- **Fertilizer history tracking** — log previously used fertilizers to get context-aware, organic/natural alternative suggestions (referenced against NCONF, nconf.dac.gov.in).
- **Multi-language support** — language selection at onboarding.
- **Government schemes** — browse relevant agricultural schemes.
- **Chatbot** — conversational assistant for farmer queries.
- **Auth** — OTP verification, Google sign-in, or continue as guest.

## Tech Stack

- **Flutter** (SDK >= 3.27.0, Dart environment >=3.6.0 <4.0.0)
- Packages: `image_picker`, `http`, `google_fonts`, `intl`
- Gemini API for AI-powered soil/crop analysis

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.27.0 or newer
- A Gemini API key — get one free at [aistudio.google.com/apikey](https://aistudio.google.com/apikey)

### Setup

```bash
git clone https://github.com/samruddhigangane17/Krishinetra_app.git
cd Krishinetra_app
flutter pub get
```

### Run (with AI features enabled)

The Gemini API key is **never hardcoded** — it's passed in at build/run time:

```bash
flutter run --dart-define=GEMINI_API_KEY=your_key_here
```

Without a key, the app still runs using its offline rule-based recommendation engine, just without live Gemini analysis.

### Build for web

```bash
flutter build web --dart-define=GEMINI_API_KEY=your_key_here
```

The output will be in `build/web/`, ready to deploy to any static host (Firebase Hosting, Netlify, GitHub Pages, etc.).

## Project Structure

```
lib/
├── core/               # Shared services, theme, and widgets
├── features/
│   ├── auth/           # Splash, language selection, login
│   ├── landing/        # Landing page
│   ├── chatbot/        # Chatbot screen
│   ├── schemes/        # Government schemes
│   ├── recommendation/ # Soil scan, Gemini service, recommendation report
│   └── dashboard/      # Dashboard shell
assets/                 # Images and static assets
web/                    # Web build config (favicon, manifest, icons)
```

## Notes

- This project does not commit API keys or secrets. Always use `--dart-define` for local runs and CI/CD.
- Generated build artifacts (`build/`, `.dart_tool/`) are excluded via `.gitignore` and should not be committed.

## License

Add your license here (e.g., MIT) if required for your hackathon submission.

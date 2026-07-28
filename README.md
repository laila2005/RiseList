# RiseList 🎙️ — Speak your day, we organize it

🌐 **Landing Page & App Download:** [rise-list.vercel.app](https://rise-list.vercel.app)

A voice-powered to-do app built in **Flutter** for a university student who also works a
job. Every morning you talk through what you need to do; RiseList uses **AI** to turn your
rambling into a clean, **prioritized, time-scheduled** task list — then keeps you on track
with reminders, streaks, and encouragement.

This build uses a **100% free** backend: **Firebase (free Spark plan)** for login + data,
and a tiny **Val Town** endpoint calling **Google Gemini's free API tier** for the voice
parsing. **No credit card required anywhere.**

---

## Architecture

```
Flutter app ──► speech_to_text (on-device) ──► transcript
     │                                              │
     │  HTTPS POST (with shared token) ─────────────┤
     ▼                                              ▼
Firestore  ◄── batch write parsed tasks ◄── Val Town endpoint ──► Gemini API (free tier)
(Spark plan, sync + offline)                 (holds GEMINI_API_KEY)
     │
flutter_local_notifications (reminders + briefing)
```

The Gemini API key lives **only** on the Val Town server — never in the app.

---

## One-time setup

You need: Flutter 3.x, a Google account, and ~10 minutes. **No card, no paid plans.**

### 1. Firebase (free Spark plan — login + data sync)

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure        # pick your project + Android; overwrites lib/firebase_options.dart
```

In the [Firebase console](https://console.firebase.google.com):
- **Build → Authentication → Get started →** enable **Email/Password** and **Anonymous**.
- **Build → Firestore Database → Create database** (production mode).

Deploy the security rules (works on Spark, no billing):

```bash
firebase deploy --only firestore:rules
```

### 2. Get a free Gemini API key

Go to **[aistudio.google.com/apikey](https://aistudio.google.com/apikey)**, sign in with your
Google account, and click **Create API key**. This is on Gemini's free tier — no card needed.
Copy the key.

### 3. Deploy the AI endpoint on Val Town (free)

1. Go to **[val.town](https://www.val.town)** and sign in (you can use your Google account).
2. **New → HTTP val**, then paste the entire contents of
   [valtown/parse_tasks.ts](valtown/parse_tasks.ts).
3. Open the val's **Settings → Environment Variables** and add two:
   - `GEMINI_API_KEY` = the key from step 2
   - `APP_TOKEN` = any random string you make up (e.g. a long password) — this just stops
     strangers from spending your Gemini quota.
4. Copy the val's **HTTP endpoint URL** (looks like `https://yourname-parse_tasks.web.val.run`).

### 4. Point the app at your endpoint

Open [lib/core/app_config.dart](lib/core/app_config.dart) and set:
- `aiEndpoint` default → your Val Town URL
- `aiToken` default → the same `APP_TOKEN` you set on the val

(Or pass them at run time without editing the file:
`flutter run --dart-define=AI_ENDPOINT=<url> --dart-define=AI_TOKEN=<token>`.)

### 5. Run it

```bash
flutter pub get
flutter run            # on a connected Android device or emulator
```

---

## Project layout

```
lib/
  main.dart                  # Firebase init + notifications init + runApp
  app.dart                   # MaterialApp.router, theme, themeMode
  firebase_options.dart      # ⚠️ placeholder — regenerate with flutterfire configure
  core/
    app_config.dart          # AI endpoint URL + shared token
    theme/                   # app_colors, app_theme (vibrant & playful, M3, Poppins)
    routing/app_router.dart  # go_router with auth redirect
    constants/               # motivational_messages
    converters/              # Firestore Timestamp <-> DateTime
    utils/formatting.dart    # time/date/priority helpers
  models/                    # freezed: task, task_category, user_profile,
                             #          app_settings, parsed_task_draft, enums
  services/
    firebase_providers.dart  # auth/firestore providers + currentUid
    auth_service.dart        # sign in/up/anon + user bootstrap + default categories
    firestore_service.dart   # tasks/categories CRUD, streaks (transaction)
    speech_service.dart      # speech_to_text wrapper
    ai_service.dart          # HTTP call to the Val Town / Gemini endpoint
    notification_service.dart# timezone-aware reminders + morning briefing
  providers/app_providers.dart  # derived streams: tasks, today, categories, settings, progress
  features/
    auth/ home/ voice/ review/ task_detail/ calendar/ stats/ settings/ tasks/
  widgets/                   # task_card, category_chip, progress_ring, mic_button, empty_state

valtown/parse_tasks.ts       # the free AI endpoint (Gemini, structured JSON output)

functions/                   # OPTIONAL: a Claude/Firebase-Functions version of the AI
                             # backend (requires the paid Blaze plan + an Anthropic key).
                             # Not used by default — the app calls the Val Town endpoint.
```

---

## How the voice flow works

1. Tap the mic (home FAB) → `speech_to_text` streams a live transcript with a waveform.
2. Tap to finish → the transcript is POSTed to your Val Town endpoint (with the shared token).
3. The endpoint calls **Gemini** with a strict `responseSchema` so it always returns valid
   structured JSON — tasks with title, category, priority, order, scheduled time, duration.
4. The **Review screen** shows editable cards (tweak time/priority/category, reorder, delete).
5. **Confirm** → tasks are batch-written to Firestore and reminders are scheduled.

Gemini's free tier rate limits naturally cap usage; the shared token keeps the endpoint private.

---

## Motivation system

- **Smart reminders** — scheduled `reminderLeadMinutes` before each task's start.
- **Streaks** — completing ≥1 task/day increments your streak (resets on a missed day);
  computed in a Firestore transaction in `firestore_service.dart`.
- **Encouraging messages** — on the home header and on task completion.
- **Daily morning briefing** — a repeating local notification at your chosen time.

All toggleable in **Settings**.

---

## Ship to your phone

```bash
flutter build apk --release
# install build/app/outputs/flutter-apk/app-release.apk on your Android phone
```

For a Play Store launch later: set up app signing (`flutter build appbundle`) and a Play
Console listing. The Val Town + Gemini free tiers are fine for personal use; for many public
users you'd move the AI endpoint to a paid host and verify Firebase Auth tokens server-side.

---

## Switching to Claude instead of Gemini (optional)

The `functions/` folder contains a Claude-based version of the AI backend (Firebase Cloud
Functions). It needs the **Blaze plan** (a card) and an **Anthropic API key**. To use it,
deploy the function and point `ai_service.dart` back at a `cloud_functions` callable. The
default free Gemini/Val Town path needs none of that.

---

## Notes / current limitations

- Voice parsing requires connectivity; viewing/editing tasks works offline (Firestore
  persistence). The voice screen shows a clear error if the endpoint isn't reachable.
- Google sign-in isn't wired yet (email/password + anonymous are) — easy to add later.
- `lib/firebase_options.dart` and `lib/core/app_config.dart` ship with placeholders — fill
  them in during setup (steps 1 and 4).

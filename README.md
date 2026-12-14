# RiseList 🎙️ — Speak your day, we organize it

🌐 **Landing Page & App Download:** [rise-list.vercel.app](https://rise-list.vercel.app)

A voice-powered to-do app built in **Flutter** for a university student who also works a
job. Every morning you talk through what you need to do; RiseList uses **AI** to turn your
rambling into a clean, **prioritized, time-scheduled** task list — then keeps you on track
with reminders, streaks, and encouragement.

The backend is **Firebase** (auth, Firestore, and a Cloud Function that holds the Gemini key
and enforces spend limits) plus **Google Gemini 2.5 Flash** for the voice parsing. Running
cost is roughly **$0.005 per voice plan** — about $0.15 per active user per month.

![RiseList landing page showing the voice-first morning planner](docs/screenshots/landing.png)

---

## Architecture

```
Flutter app ──► record (16 kHz mono AAC) ──► audio clip
     │                                            │
     │  callable + Firebase ID token + App Check ─┤
     ▼                                            ▼
Firestore  ◄── batch write parsed tasks ◄── parseTasks (Cloud Function) ──► Gemini 2.5 Flash
(sync + offline)                            holds GEMINI_API_KEY,                    │
     │                                      meters quota, caps spend  ◄──────────────┘
flutter_local_notifications (reminders + briefing)
```

**There is no on-device speech recognition.** The app records a compressed clip and Gemini
transcribes *and* structures it in a single call — which is what makes mixed Arabic/English
code-switching work.

Nothing sensitive ships in the APK: there is no endpoint URL and no shared token. The
Firebase SDK resolves the function and attaches the caller's ID token plus App Check
attestation, and the Gemini key lives only in Cloud Functions' secret store.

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

### 2. Get a Gemini API key

Go to **[aistudio.google.com/apikey](https://aistudio.google.com/apikey)** and click
**Create API key**.

Use the **paid tier** for anything you distribute. On the free tier Google may use submitted
content to improve its products, and *"human reviewers may read, annotate, and process your
API input and output"* — which, for an app that uploads voice recordings, you cannot honestly
disclose to users. The paid tier states the opposite. It costs roughly **$0.005 per voice
plan** (about $0.15/user/month at one plan a day), and prepaid credits cap your exposure
without putting a card on file.

The free tier is also **not permitted at all** for users in the EEA, Switzerland or the UK.

### 3. Deploy the AI backend

The parser runs as a Firebase callable function, `parseTasks`, in [functions/](functions/).
This needs the **Blaze** plan — its free allowance (2M invocations/month) is far above what
this app uses, and it buys per-user identity, App Check attestation and a hard concurrency
ceiling.

```bash
cd functions && npm install && cd ..
firebase functions:secrets:set GEMINI_API_KEY     # paste the key from step 2
firebase deploy --only functions,firestore:rules
```

Then register App Check with **Play Integrity** in the Firebase console
(*Build → App Check*) — the function runs with `enforceAppCheck: true`, and without it
requests are rejected. For local development, register a debug token.

Spend controls are enforced server-side and configured at the top of
[functions/src/quota.ts](functions/src/quota.ts): per-user daily allowance in audio seconds,
a global daily budget circuit breaker, burst limiting, and request idempotency.

### 4. Run it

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

1. Tap the mic (home FAB) → the clip records as 16 kHz mono AAC with a live waveform, capped
   at 8 minutes. An 8-minute capture is ~1.9 MB; the same audio as WAV was ~15.4 MB, and
   Gemini charges by *duration* not bytes, so the compression is free.
2. Tap to finish → the clip goes to the `parseTasks` callable, which verifies the caller,
   meters their quota in audio seconds, and checks the global spend breaker before spending
   anything.
3. The function calls **Gemini** with a strict `responseSchema`, so it always returns valid
   structured JSON — title, category, priority, order, scheduled time, duration, subtasks.
   Gemini transcribes and structures in one pass, which is how mixed Arabic/English survives.
4. The **Review screen** shows editable cards (tweak time/priority/category, reorder, delete).
5. **Confirm** → tasks are batch-written to Firestore and reminders are scheduled.

Quota is metered server-side in audio seconds — counting *calls* would let one 8-minute note
cost four times a 2-minute one for the same credit.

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

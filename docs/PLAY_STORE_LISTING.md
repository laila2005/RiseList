# RiseList — Google Play Store listing kit

## App title (max 30 chars)
`RiseList: Voice to To-Do List`

## Short description (max 80 chars)
`Speak your day. RiseList turns your voice into a smart, scheduled to-do list.`

## Full description (max 4000 chars)
Wake up, speak your day, and let RiseList do the planning.

RiseList is a voice-first to-do app for busy students and professionals. Instead of typing,
just talk — “Finish my report by 5, gym at 6, call mom tonight” — and RiseList instantly turns
it into a clean, prioritized, time-scheduled task list.

WHY RISELIST
• 🎤 Talk, don't type — a morning brain-dump becomes an organized plan in seconds
• 🌍 English, Arabic, or a mix — it detects the language automatically
• 🧠 Smart parsing — it sets times, durations, priorities, and categories for you
• ✅ Break big tasks into subtasks with one tap
• 🔁 Recurring tasks — daily and weekly routines
• 🔔 Morning briefing + reminders so nothing slips
• 🔥 Streaks and progress to keep you motivated
• 🧘 Focus mode — a calm pomodoro timer to actually get things done
• 📅 Daily journal and weekly review to see your wins
• 🏠 Home-screen widget — record or check tasks without opening the app
• ☁️ Syncs across your devices; works offline

Completely free. Every feature is included — no subscription and nothing held back.
Voice planning has a daily allowance (10 minutes of audio), which is what keeps the
app free to run for everyone.

Start every morning in control. Rise. Speak. Done.

## Category
Productivity

## Tags / keywords
voice to-do, voice tasks, speech to text tasks, AI planner, daily planner, task manager,
voice notes, Arabic to-do, morning planner

## Screenshots plan (phone, min 2 — provide 5–8)
1. Home / Today — greeting, progress ring, streak, task list  → caption: "Your day, organized"
2. Voice recording screen with timer  → caption: "Just speak — English, Arabic, or both"
3. Review screen with parsed tasks  → caption: "AI turns speech into scheduled tasks"
4. Task detail with AI subtasks  → caption: "Break big tasks down in one tap"
5. Focus / Zen mode  → caption: "Deep-focus timer"
6. Stats / weekly review  → caption: "See your progress"
7. Home-screen widget  → caption: "Plan from your home screen"

Also required: Feature graphic 1024×500 (brand gradient + logo + tagline "Rise. Speak. Done.").

## Data Safety form answers
- Collects: Email address (account; optional — guest sign-in collects none), App activity
  (your tasks/settings), Audio (voice clip, processed to create tasks), Crash logs and
  diagnostics (Firebase Crashlytics).
- Purpose: App functionality, account management, crash diagnostics.
- Shared with third parties: Processing providers (Google Firebase, Google Gemini, Val Town)
  for the feature to work — not sold, not for ads.
- Encrypted in transit: Yes.
- Users can delete their data: Yes — in-app (Settings → Delete account) and by email.

⚠️ Do NOT tick "data is not used to train AI models" while the app runs on Gemini's FREE
tier. Google may use free-tier content to improve its products, and human reviewers may
read it. Either move to the paid tier before submitting, or answer accordingly.

## Content rating
Everyone (questionnaire: no violence, no user-to-user sharing, etc.).

## Required URLs
- Privacy policy: https://rise-list.vercel.app/privacy.html  (docs/landing/privacy.html)
- Terms of service: https://rise-list.vercel.app/terms.html  (docs/landing/terms.html)
- Account deletion (required by Play for apps with accounts — must be reachable
  without installing the app): host a page describing Settings → Delete account,
  plus the support email as a fallback.
- Support email: support@lm-tech-solutions.com

NOTE: Play requires a stable, publicly reachable privacy URL. Do not use a
claude.ai artifact link — it is not a durable hosting location.

## Build to upload
Android App Bundle (.aab), signed with Play App Signing:
`flutter build appbundle --release`  → build/app/outputs/bundle/release/app-release.aab

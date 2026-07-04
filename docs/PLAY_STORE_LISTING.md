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

Free to use. Bring your own free API key for unlimited voice planning, or upgrade to Pro
for hosted unlimited AI and premium features.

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
- Collects: Email address (account), App activity (your tasks/settings), Audio (voice clip,
  processed to create tasks).
- Purpose: App functionality, account management.
- Shared with third parties: Processing providers (Google Firebase, Google Gemini) for the
  feature to work — not sold, not for ads.
- Encrypted in transit: Yes.
- Users can request deletion: Yes (email support@lm-tech-solutions.com).

## Content rating
Everyone (questionnaire: no violence, no user-to-user sharing, etc.).

## Required URLs
- Privacy policy (live now): https://claude.ai/code/artifact/327d9181-5aeb-4edc-8350-c1025b586b45
- Privacy policy (on your domain): https://lm-tech-solutions.com/riselist/privacy  (host docs/landing/privacy.html)
- Support email: support@lm-tech-solutions.com

## Build to upload
Android App Bundle (.aab), signed with Play App Signing:
`flutter build appbundle --release`  → build/app/outputs/bundle/release/app-release.aab

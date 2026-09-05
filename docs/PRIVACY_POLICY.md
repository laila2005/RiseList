# Privacy Policy — RiseList

**Last updated:** 5 September 2026
**Provider:** LM Smart Solutions ("we", "us")
**Contact:** support@lm-tech-solutions.com

RiseList ("the app") turns your spoken notes into organized tasks. This policy explains what
we collect, why, and your choices. We do **not** sell your data or use it for advertising.

## Information we collect

- **Account information.** When you sign up we store your email address and a display name
  via Firebase Authentication (Google LLC) to secure your account. You may instead continue
  as a **guest**, which creates an anonymous account with no email address attached.
- **Your tasks and settings.** Task titles, notes, categories, schedules, subtasks, streaks,
  and app preferences are stored in Firebase Cloud Firestore so they sync across your devices.
- **Voice recordings.** When you tap the microphone, the app records a short audio clip on
  your device and sends it to our processing endpoint, which forwards it to Google's Gemini
  API to transcribe your speech and extract tasks. We do not store the clip on our servers
  after the tasks are generated. The resulting tasks are saved to your account. See
  *AI processing* below for what Google may do with it.
- **Usage counters.** We record how many seconds of audio you send each day, so we can apply
  a fair daily limit. This is a count only — it contains none of your task content.
- **Crash diagnostics.** If the app crashes we send a report to Firebase Crashlytics
  containing the error, a stack trace, and basic device information (model, OS version). This
  helps us fix faults. It does not include your tasks or recordings.
- **Device permissions.** Microphone (to record), notifications (to send reminders and your
  morning briefing). You can revoke these in your device settings at any time.

## AI processing — please read this

Your voice clip is transcribed by **Google's Gemini API**. What Google may do with it depends
on which tier of that service the app is running on, and we want to be direct about it:

- On Google's **free tier**, Google may use submitted content and the generated responses to
  improve its products, and **human reviewers may read and annotate that content**.
- On Google's **paid tier**, Google states it does not use submitted content to improve its
  products.

**RiseList currently uses the free tier.** That means your recordings — which may contain
personal details about your work, studies, health or relationships — could be read by a human
reviewer at Google. If that is not acceptable to you, please do not use the voice feature; you
can add tasks by typing instead, though the same applies to typed text sent for parsing.

We will update this section and the "Last updated" date if we move to the paid tier.

## How we use your information

- To provide the core feature: converting speech into scheduled, prioritized tasks.
- To sync your tasks across your devices and back them up.
- To send reminders, the morning briefing, and the weekly review you enable.
- To apply daily usage limits and prevent abuse of the service.
- To diagnose crashes and improve reliability.

We do **not** use your data for advertising, and we do **not** sell or rent it.

## Third-party services

- **Google Firebase** (Authentication, Cloud Firestore, Crashlytics) — accounts, data storage
  and crash reporting. https://policies.google.com/privacy
- **Google Gemini API** — transcription and task extraction. See *AI processing* above.
- **Val Town** — hosts the small server that holds our Gemini credentials and applies usage
  limits. Your request passes through it; we do not store your content there.

## Data retention and deletion

Your tasks and account data remain until you delete them.

- **In the app:** Settings → Delete account. This permanently removes your account and all of
  your tasks, categories and settings.
- **By email:** write to **support@lm-tech-solutions.com** and we will remove your data within
  30 days.

Usage counters are retained for up to 30 days and are not linked to your task content.

## Children's privacy

RiseList is not directed to children under 13, and we do not knowingly collect their data.

## Security

Data in transit is encrypted (HTTPS/TLS). Requests to our processing endpoint are
authenticated with a short-lived token issued to your account, so no one else can make
requests on your behalf. Your task data is protected by Firebase security rules so only you
can read or write it.

## Changes

We may update this policy; the "Last updated" date reflects the latest version.

## Contact

Questions? Email **support@lm-tech-solutions.com**.

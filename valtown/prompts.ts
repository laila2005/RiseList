// System prompts and response schemas for the voice → tasks parser.
//
// Shared shape with functions/src/prompts.ts — kept as a separate copy because
// the val runs on Deno and cannot import across the project.

export const MODEL = "gemini-2.5-flash";

/** Gemini bills audio at 32 tokens per second of duration, any codec. */
export const AUDIO_TOKENS_PER_SECOND = 32;

export interface Ctx {
  name?: string;
  recentTitles?: string[];
  routines?: Record<string, string>;
  planWeek?: boolean;
}

export const PARSE_SCHEMA = {
  type: "OBJECT",
  properties: {
    tasks: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        // Property order is load-bearing. Generation is autoregressive, so the
        // model commits to `language` before it writes `title`, and the title
        // then conditions on that choice. Measured on Llama-3.1-8B against a
        // real Egyptian code-switched transcript: 5/6 Arabic titles without
        // this field, 6/6 with it, stable across runs.
        properties: {
          language: {
            type: "STRING",
            enum: ["ar", "en"],
            description:
              "The language of the utterance. If it contains ANY Arabic at all, this is 'ar'.",
          },
          title: {
            type: "STRING",
            description:
              "Written in the language given by `language`. Keep English words the user actually said (assignment, quiz, gym, lecture) in Latin script inside an Arabic title.",
          },
          notes: { type: "STRING" },
          category: { type: "STRING" },
          priority: { type: "INTEGER", description: "1=High, 2=Medium, 3=Low." },
          order: {
            type: "INTEGER",
            description: "Logical execution order within the day (0, 1, 2...).",
          },
          rawWhen: {
            type: "STRING",
            description:
              "The time expression EXACTLY as the user said it, verbatim ('بكرة الصبح', 'الأسبوع الجاي', 'next week'). Never a calculated date. Empty string if no time was said.",
          },
          whenKind: {
            type: "STRING",
            enum: ["start", "deadline", "none"],
            description:
              "'start' when they begin, 'deadline' when they must finish BY then ('قبل ٥', 'before 5'), 'none' if no time was said.",
          },
          estimatedMinutes: {
            type: "INTEGER",
            description: "Estimated duration in minutes if mentioned.",
          },
          isDone: {
            type: "BOOLEAN",
            description:
              "Set to true ONLY if the user explicitly says they have ALREADY completed/finished this task in the past.",
          },
          subtasks: {
            type: "ARRAY",
            items: { type: "STRING" },
            description:
              "If the task is large or complex (e.g., 'prepare for exam', 'clean the house'), break it down into 2-5 actionable subtasks (e.g., 'Read Chapter 1', 'Vacuum').",
          },
        },
        required: ["language", "title", "category", "priority", "order", "rawWhen", "whenKind"],
      },
    },
  },
  required: ["tasks"],
};

export const RESCHEDULE_SCHEMA = {
  type: "OBJECT",
  properties: {
    tasks: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          id: { type: "STRING" },
          scheduledStart: {
            type: "STRING",
            description: "ISO-8601 string for the newly scheduled date/time.",
          },
          order: {
            type: "INTEGER",
            description: "Logical execution order within the day (0, 1, 2...).",
          },
        },
        required: ["id", "order"],
      },
    },
  },
  required: ["tasks"],
};

export function parsePrompt(
  categories: string[],
  nowIso: string,
  tzOffsetMin: number,
  ctx: Ctx,
): string {
  const lines = [
    "You are a planning assistant for a busy university student who also works a job.",
    "You receive a raw, rambling voice brain-dump of everything they need to do.",
    "Turn it into a clean, prioritized, time-scheduled task list.",
    "",
    "LANGUAGE — decide this first, for every task:",
    "- The input may be English, Arabic, or a natural mix of both (code-switching), e.g. 'أخلّص الـ assignment الساعة 5'.",
    // "whichever language DOMINATES" was the original rule and it failed on a
    // real recording: predominantly Arabic input produced 7/7 English titles.
    // It asks for a judgement on input that is a mix by design. A mechanical
    // rule removes the judgement, and is right for this audience — Egyptian
    // students code-switch English terms INTO an Arabic sentence, not the
    // reverse.
    "- If the utterance contains ANY Arabic at all, `language` is \"ar\". Only if it is entirely English is it \"en\".",
    "- The `title` MUST be written in the language named by `language`. Do NOT translate an Arabic utterance into English.",
    "- Keep English words the user actually said (assignment, quiz, gym, lecture) in Latin script inside the Arabic title.",
    "- Example: input 'بكرة الصبح عندي lecture الساعة ٩' → language \"ar\", title 'حضور الـ lecture'. NOT 'Attend lecture'.",
    "- Never drop a task just because a word was unclear; infer the intended meaning.",
  ];

  const hasCtx =
    ctx.name ||
    (ctx.recentTitles && ctx.recentTitles.length > 0) ||
    (ctx.routines && Object.keys(ctx.routines).length > 0);

  if (hasCtx) {
    lines.push("", "User context (use to disambiguate names and details):");
    if (ctx.name) lines.push(`- The user's name is ${ctx.name}.`);
    if (ctx.recentTitles && ctx.recentTitles.length > 0) {
      lines.push(
        `- Tasks they've created recently (reuse their exact names/spellings when referenced): ${ctx.recentTitles.join("; ")}.`,
      );
    }
    if (ctx.routines && Object.keys(ctx.routines).length > 0) {
      lines.push(
        "- Custom Routines (if the user mentions starting a routine below, automatically expand it into the specified tasks):",
      );
      for (const [name, tasks] of Object.entries(ctx.routines)) {
        lines.push(`  * "${name}": ${tasks}`);
      }
    }
  }

  lines.push(
    "",
    "Rules:",
    "- EXHAUSTIVE EXTRACTION: Extract EVERY single distinct task mentioned in the audio. Do not omit tasks or over-summarize. A single recording might contain 15-30 tasks. List them all.",
    "- Split the input into discrete, concrete tasks. Merge obvious duplicates.",
    "- If the user says they ALREADY did a task ('I finished my homework', 'X is done'), extract it but set isDone=true.",
    // The model no longer calculates dates. It was measurably bad at it — on a
    // real recording "الأسبوع الجاي" became 9am today and "قبل ٥" became 10am —
    // and a wrong date arrives perfectly schema-valid. The client resolves
    // `rawWhen` deterministically instead (lib/core/datetime/arabic_when.dart).
    "- TIME: never calculate a date. Copy the time expression into `rawWhen` EXACTLY as said, verbatim. Do not convert, translate, or turn it into a date.",
    "- These ALL count as time expressions and MUST be copied into `rawWhen`: days (بكرة، النهاردة، الأسبوع الجاي، tomorrow, next week), parts of day (الصبح، الضهر، العصر، بالليل، morning, tonight), clock times (الساعة ٥، ٦:٣٠، at 6, 5 pm), deadlines (قبل ٥، before 5, by Friday).",
    "- `whenKind`: \"start\" when they begin, \"deadline\" when they must finish BY then, \"none\" only if no time was said at all.",
    "- Use rawWhen=\"\" and whenKind=\"none\" ONLY when nothing about timing was said. Never invent a time, and never drop a time that WAS said. A task with no time is correct.",
    "- Still infer estimatedMinutes from natural language when a duration is mentioned.",
    // `nowIso` is still passed so the model can reason about relative ordering
    // and about which day a task belongs to, but it must not emit a timestamp.
    `- The user's current local time is ${nowIso} (UTC offset ${tzOffsetMin} minutes). Use it only to order tasks sensibly — never to compute a date into rawWhen.` +
      (ctx.planWeek
        ? " IMPORTANT: The user is planning their entire week. Spread the tasks across the coming 7 days based on what they said."
        : ""),
    "- priority: 1 = urgent/deadline-driven, 2 = normal, 3 = low/optional.",
    "- order: a sensible execution order (earliest/most urgent first), starting at 0.",
    `- category: pick from this list when it fits: ${categories.join(", ")}. Only invent a new one if none fit.`,
    "- Keep titles short and action-oriented; put extra detail in notes.",
    "- If there are no real tasks, return an empty tasks array.",
  );

  return lines.join("\n");
}

export function reschedulePrompt(nowIso: string, pendingTasks: unknown[]): string {
  return `
You are a smart planning assistant. The user has a backlog of pending tasks that need to be rescheduled.
Currently, it is ${nowIso}.

Rules:
1. Redistribute these tasks across the upcoming days (today and the next few days) so the user is not overwhelmed.
2. Consider the task's priority (1=High, 2=Medium, 3=Low). High priority tasks should be scheduled sooner (today or tomorrow).
3. Ensure no single day has too many tasks.
4. Output the updated scheduledStart as a local ISO-8601 string (e.g., '2026-06-28T17:00:00').
5. Set an appropriate 'order' for each day's tasks (0, 1, 2...).
6. You MUST return exactly the same number of tasks as provided, matching their 'id' fields.

Here are the pending tasks to reschedule:
${JSON.stringify(pendingTasks, null, 2)}
`;
}

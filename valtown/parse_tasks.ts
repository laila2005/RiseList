// Voca — voice → tasks parser, powered by Google Gemini (free tier).
//
// Handles English / Arabic / mixed speech, sent inline as audio (tested up to
// ~9 minutes / ~18 MB). The app also passes light personal context (name +
// recent task titles) so Gemini disambiguates names and details.
// The Gemini key never leaves this server.

const MODEL = "gemini-2.5-flash";

const RESPONSE_SCHEMA = {
  type: "OBJECT",
  properties: {
    tasks: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          title: { type: "STRING" },
          notes: { type: "STRING" },
          category: { type: "STRING" },
          priority: { type: "integer", description: "1=High, 2=Medium, 3=Low." },
          order: { type: "integer", description: "Logical execution order within the day (0, 1, 2...)." },
          scheduledStart: { type: "string", description: "ISO-8601 string if a specific date/time was mentioned (e.g. '2026-06-28T17:00:00')." },
          estimatedMinutes: { type: "integer", description: "Estimated duration in minutes if mentioned." },
          isDone: { type: "boolean", description: "Set to true ONLY if the user explicitly says they have ALREADY completed/finished this task in the past." },
          subtasks: {
            type: "array",
            items: { type: "string" },
            description: "If the task is large or complex (e.g., 'prepare for exam', 'clean the house'), break it down into 2-5 actionable subtasks (e.g., 'Read Chapter 1', 'Vacuum')."
          }
        },
        required: ["title", "category", "priority", "order"],
      },
    },
  },
  required: ["tasks"],
};

interface Ctx {
  name?: string;
  recentTitles?: string[];
  routines?: Record<string, string>;
  planWeek?: boolean;
}

function systemPrompt(
  categories: string[],
  nowIso: string,
  tzOffsetMin: number,
  ctx: Ctx,
) {
  const lines = [
    "You are a planning assistant for a busy university student who also works a job.",
    "You receive a raw, rambling voice brain-dump of everything they need to do.",
    "Turn it into a clean, prioritized, time-scheduled task list.",
    "",
    "Language rule:",
    "- The input may be English, Arabic, or a natural mix of both (code-switching), e.g. 'أخلّص الـ assignment الساعة 5'.",
    "- Write task titles and notes in whichever language DOMINATES the input.",
    "- Preserve embedded foreign words in a mixed sentence (keep 'assignment', 'gym', 'email' as-is inside an Arabic task if that is how it was said).",
    "- Never drop a task just because a word was unclear; infer the intended meaning.",
  ];

  if (ctx.name || (ctx.recentTitles && ctx.recentTitles.length > 0) || (ctx.routines && Object.keys(ctx.routines).length > 0)) {
    lines.push("", "User context (use to disambiguate names and details):");
    if (ctx.name) lines.push(`- The user's name is ${ctx.name}.`);
    if (ctx.recentTitles && ctx.recentTitles.length > 0) {
      lines.push(
        `- Tasks they've created recently (reuse their exact names/spellings when referenced): ${ctx.recentTitles.slice(0, 20).join("; ")}.`,
      );
    }
    if (ctx.routines && Object.keys(ctx.routines).length > 0) {
      lines.push("- Custom Routines (if the user mentions starting a routine below, automatically expand it into the specified tasks):");
      for (const [rName, rTasks] of Object.entries(ctx.routines)) {
        lines.push(`  * "${rName}": ${rTasks}`);
      }
    }
  }

  lines.push(
    "",
    "Rules:",
    "- EXHAUSTIVE EXTRACTION: Extract EVERY single distinct task mentioned in the audio. Do not omit tasks or over-summarize. A single recording might contain 15-30 tasks. List them all.",
    "- Split the input into discrete, concrete tasks. Merge obvious duplicates.",
    "- If the user says they ALREADY did a task ('I finished my homework', 'X is done'), extract it but set isDone=true.",
    '- Infer scheduledStart and estimatedMinutes from natural language ("after my 10am lecture", "tonight", "before 5", "next Monday", "بعد المحاضرة", "الساعة 6").',
    `- Resolve all relative times against the user's current local time: ${nowIso} (UTC offset ${tzOffsetMin} minutes). Output scheduledStart as a LOCAL ISO-8601 datetime with no timezone suffix, or null.` + 
    (ctx.planWeek ? " IMPORTANT: The user is planning their entire week. Distribute the tasks across the upcoming 7 days based on their input, rather than assuming tasks are all for today." : " Dates may be days ahead if the user specifies, otherwise default to today."),
    "- priority: 1 = urgent/deadline-driven, 2 = normal, 3 = low/optional.",
    "- order: a sensible execution order (earliest/most urgent first), starting at 0.",
    `- category: pick from this list when it fits: ${categories.join(", ")}. Only invent a new one if none fit.`,
    "- Keep titles short and action-oriented; put extra detail in notes.",
    "- If there are no real tasks, return an empty tasks array.",
  );

  return lines.join("\n");
}

export default async function (req: Request): Promise<Response> {
  if (req.method !== "POST") {
    return Response.json({ error: "Use POST" }, { status: 405 });
  }

  const appToken = Deno.env.get("APP_TOKEN");
  const auth = req.headers.get("authorization") ?? "";
  if (!appToken || auth !== `Bearer ${appToken}`) {
    return Response.json({ error: "Unauthorized" }, { status: 401 });
  }

  const defaultGeminiKey = Deno.env.get("GEMINI_API_KEY");

  let body: {
    action?: string;
    tasks?: any[];
    transcript?: string;
    categories?: string[];
    now?: string;
    timezoneOffsetMinutes?: number;
    audio?: string;
    audioMimeType?: string;
    customGeminiKey?: string;
    context?: Ctx;
  };
  try {
    body = await req.json();
  } catch {
    return Response.json({ error: "Invalid JSON" }, { status: 400 });
  }

  const geminiKey = body.customGeminiKey || defaultGeminiKey;
  if (!geminiKey) {
    return Response.json({ error: "GEMINI_API_KEY not set and no custom key provided" }, { status: 500 });
  }

  const transcript = (body.transcript ?? "").trim();
  const audio = body.audio;
  if (!transcript && !audio) {
    return Response.json(
      { error: "transcript or audio is required" },
      { status: 400 },
    );
  }

  const categories =
    body.categories && body.categories.length > 0
      ? body.categories
      : ["University", "Work", "Personal"];
  const nowIso = body.now ?? new Date().toISOString();
  const tzOffset = body.timezoneOffsetMinutes ?? 0;
  const ctx: Ctx = body.context ?? {};

  let systemInstruction = "";
  let userParts: any[] = [];
  let responseSchema: any = RESPONSE_SCHEMA;

  if (body.action === "reschedule") {
    const pendingTasks = body.tasks ?? [];
    if (pendingTasks.length === 0) return Response.json({ tasks: [] });
    
    responseSchema = {
      type: "OBJECT",
      properties: {
        tasks: {
          type: "ARRAY",
          items: {
            type: "OBJECT",
            properties: {
              id: { type: "STRING" },
              scheduledStart: { type: "STRING", description: "ISO-8601 string for the newly scheduled date/time." },
              order: { type: "INTEGER", description: "Logical execution order within the day (0, 1, 2...)." },
            },
            required: ["id", "order"],
          },
        },
      },
      required: ["tasks"],
    };

    systemInstruction = `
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
    userParts = [{ text: "Please reschedule my tasks." }];
  } else {
    // Normal parsing logic
    const transcript = (body.transcript ?? "").trim();
    const audio = body.audio;
    if (!transcript && !audio) {
      return Response.json(
        { error: "transcript or audio is required" },
        { status: 400 },
      );
    }

    systemInstruction = systemPrompt(categories, nowIso, tzOffset, ctx);
    userParts = audio
      ? [
        {
          text:
            "Here is my spoken brain-dump as an audio clip. Transcribe it (it may be English, Arabic, or a natural mix) and turn it into the task list following the rules.",
        },
        {
          inline_data: {
            mime_type: body.audioMimeType ?? "audio/wav",
            data: audio,
          },
        },
      ]
      : [{ text: transcript }];
  }

  const url =
    `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${geminiKey}`;

  const geminiResp = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      system_instruction: {
        parts: [{ text: systemInstruction }],
      },
      contents: [{ role: "user", parts: userParts }],
      generationConfig: {
        responseMimeType: "application/json",
        responseSchema: responseSchema,
        temperature: 0.2,
      },
    }),
  });

  if (!geminiResp.ok) {
    const detail = await geminiResp.text();
    return Response.json(
      { error: "Gemini request failed", status: geminiResp.status, detail },
      { status: 502 },
    );
  }

  const gemini = await geminiResp.json();
  const text: string | undefined =
    gemini?.candidates?.[0]?.content?.parts?.[0]?.text;

  if (!text) return Response.json({ tasks: [] });

  try {
    const parsed = JSON.parse(text);
    return Response.json({ tasks: parsed.tasks ?? [] });
  } catch {
    return Response.json({ tasks: [] });
  }
}

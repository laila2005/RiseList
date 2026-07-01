import Anthropic from "@anthropic-ai/sdk";
import { initializeApp } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import { defineSecret } from "firebase-functions/params";
import { HttpsError, onCall } from "firebase-functions/v2/https";

initializeApp();

const ANTHROPIC_API_KEY = defineSecret("ANTHROPIC_API_KEY");

// Simple per-user daily call cap to bound cost.
const DAILY_CALL_CAP = 50;

/**
 * Tool schema Claude must fill — guarantees we always get back validated,
 * structured tasks rather than free-form prose.
 */
const EMIT_TASKS_TOOL: Anthropic.Tool = {
  name: "emit_tasks",
  description:
    "Return the structured list of tasks extracted from the user's spoken input.",
  input_schema: {
    type: "object",
    additionalProperties: false,
    properties: {
      tasks: {
        type: "array",
        items: {
          type: "object",
          additionalProperties: false,
          properties: {
            title: { type: "string", description: "Short, action-oriented task title" },
            notes: { type: "string", description: "Any extra detail mentioned" },
            category: {
              type: "string",
              description:
                "Best-fit category from the provided list, or a sensible new one",
            },
            priority: {
              type: "integer",
              description: "1 = high/urgent, 2 = medium, 3 = low",
            },
            order: {
              type: "integer",
              description: "Suggested execution order for today, starting at 0",
            },
            scheduledStart: {
              type: ["string", "null"],
              description:
                "ISO-8601 local datetime if a time was implied, else null",
            },
            estimatedMinutes: {
              type: ["integer", "null"],
              description: "Rough duration estimate in minutes, else null",
            },
          },
          required: ["title", "category", "priority", "order"],
        },
      },
    },
    required: ["tasks"],
  },
};

function buildSystemPrompt(
  categories: string[],
  nowIso: string,
  tzOffsetMin: number,
): string {
  return [
    "You are a planning assistant for a busy university student who also works a job.",
    "You receive a raw, rambling voice transcript of everything they need to do.",
    "Turn it into a clean, prioritized, time-scheduled task list.",
    "",
    "Rules:",
    "- Split the transcript into discrete, concrete tasks. Merge obvious duplicates.",
    "- Infer a scheduled start time and duration from natural language (\"after my 10am lecture\", \"tonight\", \"before 5\").",
    `- Resolve all relative times against the user's current local time: ${nowIso} (UTC offset ${tzOffsetMin} minutes). Output scheduledStart as a local ISO-8601 datetime with no timezone suffix.`,
    "- Assign priority: 1 for urgent/deadline-driven, 2 for normal, 3 for low/optional.",
    "- Assign a sensible execution order for the day (earliest/most urgent first), starting at 0.",
    `- Choose category from this list when it fits: ${categories.join(", ")}. Only invent a new category if none fit.`,
    "- Keep titles short and action-oriented. Put extra detail in notes.",
    "- If the transcript contains no real tasks, return an empty tasks array.",
    "",
    "Always respond by calling the emit_tasks tool. Never write prose.",
  ].join("\n");
}

interface ParseRequest {
  transcript?: string;
  categories?: string[];
  now?: string;
  timezoneOffsetMinutes?: number;
  highAccuracy?: boolean;
}

export const parseTasks = onCall(
  { secrets: [ANTHROPIC_API_KEY], timeoutSeconds: 60, region: "us-central1" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }
    const uid = request.auth.uid;
    const data = (request.data ?? {}) as ParseRequest;

    const transcript = (data.transcript ?? "").trim();
    if (!transcript) {
      throw new HttpsError("invalid-argument", "transcript is required.");
    }

    // Enforce a soft daily cap per user.
    const db = getFirestore();
    const today = new Date().toISOString().slice(0, 10);
    const usageRef = db
      .collection("users")
      .doc(uid)
      .collection("aiUsage")
      .doc(today);
    const usageSnap = await usageRef.get();
    const count = (usageSnap.data()?.count as number | undefined) ?? 0;
    if (count >= DAILY_CALL_CAP) {
      throw new HttpsError(
        "resource-exhausted",
        "Daily voice-parsing limit reached. Try again tomorrow.",
      );
    }

    const categories =
      data.categories && data.categories.length > 0
        ? data.categories
        : ["University", "Work", "Personal"];
    const nowIso = data.now ?? new Date().toISOString();
    const tzOffset = data.timezoneOffsetMinutes ?? 0;
    const model = data.highAccuracy ? "claude-opus-4-8" : "claude-haiku-4-5";

    const client = new Anthropic({ apiKey: ANTHROPIC_API_KEY.value() });

    const message = await client.messages.create({
      model,
      max_tokens: 2048,
      system: buildSystemPrompt(categories, nowIso, tzOffset),
      tools: [EMIT_TASKS_TOOL],
      tool_choice: { type: "tool", name: "emit_tasks" },
      messages: [{ role: "user", content: transcript }],
    });

    const toolUse = message.content.find((b) => b.type === "tool_use");
    const result =
      toolUse && toolUse.type === "tool_use"
        ? (toolUse.input as { tasks?: unknown[] })
        : { tasks: [] };

    // Record usage (best-effort).
    await usageRef.set(
      { count: count + 1, updatedAt: new Date() },
      { merge: true },
    );

    return { tasks: result.tasks ?? [] };
  },
);

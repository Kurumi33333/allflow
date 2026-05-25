import { loadAiProviderConfig } from '../_shared/ai_provider_config.ts';

declare const Deno: {
  env: {
    get(name: string): string | undefined;
  };
  serve(
    handler: (req: Request) => Response | Promise<Response>,
  ): void;
};

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

interface ParseRequest {
  text: string;
  imageBase64?: string;
}

interface TaskDraft {
  title: string;
  due_at: string | null;
  course_name: string | null;
  is_important: boolean;
  note: string | null;
  confidence: {
    title: number;
    due_at: number;
    course_name: number;
  };
}

interface ParseResult {
  tasks: TaskDraft[];
  invalid_tasks: { text: string; reason: string }[];
  source_summary: string;
}

const SYSTEM_PROMPT = `You are a task parser for a campus todo app. Extract tasks from the given text.

Return ONLY valid JSON in this exact format:
{
  "tasks": [
    {
      "title": "string",
      "due_at": "ISO8601 or null",
      "course_name": "string or null",
      "is_important": boolean,
      "note": "string or null",
      "confidence": {
        "title": 0.0-1.0,
        "due_at": 0.0-1.0,
        "course_name": 0.0-1.0
      }
    }
  ],
  "invalid_tasks": [
    { "text": "original text", "reason": "why invalid" }
  ],
  "source_summary": "one sentence summary of the source"
}

Rules:
- Extract all tasks mentioned in the text
- If no clear due date, set due_at to null with low confidence
- If source text contains explicit time (for example "17:00", "下午五点"), include that time in due_at
- If only date is known but no time, set due_at to that date at 23:59:00+08:00
- Use Asia/Shanghai timezone and ISO8601 format when due_at is not null
- If no course mentioned, set course_name to null
- Mark as important if deadline is within 2 days or text says urgent/important
- Use zh_CN locale for course names if source is Chinese
- Return empty tasks array if text contains no actionable tasks`;

function getShanghaiNowIso(): string {
  const now = new Date();
  const shanghaiMs = now.getTime() + 8 * 60 * 60 * 1000;
  return new Date(shanghaiMs).toISOString().replace('Z', '+08:00');
}

function hasRelativeDatePhrase(text: string): boolean {
  return /今天|明天|后天|今晚|明晚|下周/.test(text);
}

function toShanghaiIso(date: Date): string {
  const shanghaiMs = date.getTime() + 8 * 60 * 60 * 1000;
  return new Date(shanghaiMs).toISOString().replace('Z', '+08:00');
}

function parseHourMinuteFromText(text: string): { hour: number; minute: number } | null {
  const normalized = text.replaceAll('：', ':');

  const hhmm = normalized.match(/(\d{1,2})\s*:\s*(\d{2})/);
  if (hhmm) {
    const h = Number(hhmm[1]);
    const m = Number(hhmm[2]);
    if (!Number.isNaN(h) && !Number.isNaN(m)) {
      return { hour: to24Hour(h, normalized), minute: Math.max(0, Math.min(59, m)) };
    }
  }

  const half = normalized.match(/(\d{1,2})\s*点半/);
  if (half) {
    const h = Number(half[1]);
    if (!Number.isNaN(h)) return { hour: to24Hour(h, normalized), minute: 30 };
  }

  const dotMinute = normalized.match(/(\d{1,2})\s*点\s*(\d{1,2})\s*分?/);
  if (dotMinute) {
    const h = Number(dotMinute[1]);
    const m = Number(dotMinute[2]);
    if (!Number.isNaN(h) && !Number.isNaN(m)) {
      return { hour: to24Hour(h, normalized), minute: Math.max(0, Math.min(59, m)) };
    }
  }

  const dotOnly = normalized.match(/(\d{1,2})\s*点/);
  if (dotOnly) {
    const h = Number(dotOnly[1]);
    if (!Number.isNaN(h)) return { hour: to24Hour(h, normalized), minute: 0 };
  }
  return null;
}

function to24Hour(hour: number, text: string): number {
  let h = Math.max(0, Math.min(23, hour));
  const hasPm = /下午|晚上|傍晚|晚间/.test(text);
  const hasNoon = /中午/.test(text);
  const hasAm = /上午|早上|清晨|凌晨/.test(text);
  if (hasPm || hasNoon) {
    if (h < 12) h += 12;
  } else if (hasAm && h === 12) {
    h = 0;
  }
  return h;
}

function inferRelativeDueAt(text: string, referenceNow: Date): string | null {
  const normalized = text.trim();
  let dayOffset: number | null = null;
  if (/后天/.test(normalized)) dayOffset = 2;
  else if (/明天|明晚/.test(normalized)) dayOffset = 1;
  else if (/今天|今晚/.test(normalized)) dayOffset = 0;
  if (dayOffset === null) return null;

  const time = parseHourMinuteFromText(normalized) ?? { hour: 23, minute: 59 };
  const inferred = new Date(
    referenceNow.getFullYear(),
    referenceNow.getMonth(),
    referenceNow.getDate() + dayOffset,
    time.hour,
    time.minute,
    0,
    0,
  );
  return toShanghaiIso(inferred);
}

function sanitizeDueAt(task: TaskDraft, sourceText: string, referenceNow: Date): TaskDraft {
  if (!hasRelativeDatePhrase(sourceText)) return task;

  const inferred = inferRelativeDueAt(sourceText, referenceNow);
  if (!inferred) return task;

  if (!task.due_at) {
    return { ...task, due_at: inferred };
  }

  const parsed = new Date(task.due_at);
  if (Number.isNaN(parsed.getTime())) {
    return { ...task, due_at: inferred };
  }

  const diffDays = Math.abs(
    Math.round((parsed.getTime() - referenceNow.getTime()) / (24 * 60 * 60 * 1000)),
  );
  if (diffDays > 45) {
    return { ...task, due_at: inferred };
  }
  return task;
}

function sanitizeParseResult(result: ParseResult, sourceText: string, referenceNow: Date): ParseResult {
  return {
    ...result,
    tasks: result.tasks.map((task) => sanitizeDueAt(task, sourceText, referenceNow)),
  };
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const providerConfig = loadAiProviderConfig((name) => Deno.env.get(name));
    if (!providerConfig) {
      return new Response(
        JSON.stringify({ error: 'AI service not configured' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const body: ParseRequest = await req.json();
    if (!body.text || body.text.trim().length === 0) {
      return new Response(
        JSON.stringify({ error: 'Text is required' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const userContent = body.imageBase64
      ? [
          { type: 'text', text: body.text },
          { type: 'image_url', image_url: { url: `data:image/jpeg;base64,${body.imageBase64}` } },
        ]
      : body.text;
    const referenceNowIso = getShanghaiNowIso();
    const referenceNow = new Date(referenceNowIso);
    const runtimeHint = `Current reference datetime (Asia/Shanghai): ${referenceNowIso}
Use this reference time to resolve all relative date phrases such as 今天/明天/后天/今晚/下周.`;

    const response = await fetch(providerConfig.chatCompletionsUrl, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${providerConfig.apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: providerConfig.model,
        messages: [
          { role: 'system', content: SYSTEM_PROMPT },
          { role: 'system', content: runtimeHint },
          { role: 'user', content: userContent },
        ],
        temperature: 0.1,
        max_tokens: 2048,
      }),
    });

    if (!response.ok) {
      const errText = await response.text();
      console.error('DeepSeek API error:', response.status, errText);
      return new Response(
        JSON.stringify({ error: 'AI parsing failed' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const data = await response.json();
    const content = data.choices?.[0]?.message?.content ?? '';

    let result: ParseResult;
    try {
      const jsonMatch = content.match(/\{[\s\S]*\}/);
      if (!jsonMatch) throw new Error('No JSON found in response');
      result = JSON.parse(jsonMatch[0]);
    } catch (e) {
      console.error('JSON parse error:', e, 'Raw content:', content);
      return new Response(
        JSON.stringify({ error: 'Failed to parse AI response' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    return new Response(
      JSON.stringify(sanitizeParseResult(result, body.text, referenceNow)),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    console.error('Edge Function error:', err);
    return new Response(
      JSON.stringify({ error: 'Internal server error' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }
});

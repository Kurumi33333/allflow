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
  time_parse_source?: 'rule' | 'llm' | 'corrected';
  time_text_removed?: boolean;
  time_text?: string | null;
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

const SYSTEM_PROMPT = `You are a task parser for a student-oriented todo app. Extract tasks from the given text.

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
- Treat both campus tasks and everyday personal tasks as valid if they are actionable
- Do NOT reject a task only because it is personal/private/embarrassing content
- Use invalid_tasks only when content is truly non-actionable, illegal, dangerous, or missing enough intent to form a task
- If no clear due date, set due_at to null with low confidence
- If source text contains explicit time (for example "17:00", "下午五点"), include that time in due_at
- If only date is known but no time, set due_at to that date at 23:59:00+08:00
- Use Asia/Shanghai timezone and ISO8601 format when due_at is not null
- If no course mentioned, set course_name to null
- Mark as important if deadline is within 2 days or text says urgent/important
- Use zh_CN locale for course names if source is Chinese
- Return empty tasks array if text contains no actionable tasks`;

const SHANGHAI_TZ = 'Asia/Shanghai';
const SHANGHAI_OFFSET = '+08:00';

export function getShanghaiNowIso(): string {
  return toShanghaiIso(new Date());
}

function hasDatePhrase(text: string): boolean {
  return /今天|明天|后天|今晚|明晚|下周|本周|周[一二三四五六日天]/.test(text);
}

function shanghaiDateParts(date: Date): { year: number; month: number; day: number; weekday: number } {
  const formatter = new Intl.DateTimeFormat('en-CA', {
    timeZone: SHANGHAI_TZ,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    weekday: 'short',
  });
  const parts = formatter.formatToParts(date);
  const map = new Map(parts.map((p) => [p.type, p.value]));
  const weekdayToken = map.get('weekday') ?? 'Mon';
  const weekdayMap: Record<string, number> = {
    Mon: 1,
    Tue: 2,
    Wed: 3,
    Thu: 4,
    Fri: 5,
    Sat: 6,
    Sun: 7,
  };
  return {
    year: Number(map.get('year')),
    month: Number(map.get('month')),
    day: Number(map.get('day')),
    weekday: weekdayMap[weekdayToken] ?? 1,
  };
}

function buildShanghaiIso(year: number, month: number, day: number, hour: number, minute: number): string {
  const y = String(year).padStart(4, '0');
  const m = String(month).padStart(2, '0');
  const d = String(day).padStart(2, '0');
  const hh = String(hour).padStart(2, '0');
  const mm = String(minute).padStart(2, '0');
  return `${y}-${m}-${d}T${hh}:${mm}:00${SHANGHAI_OFFSET}`;
}

export function toShanghaiIso(date: Date): string {
  const p = shanghaiDateParts(date);
  return buildShanghaiIso(p.year, p.month, p.day, date.getHours(), date.getMinutes());
}

function cnDigitsToInt(raw: string): number | null {
  const s = raw.trim();
  if (!s) return null;
  if (/^\d+$/.test(s)) return Number(s);
  const digitMap: Record<string, number> = {
    零: 0, 一: 1, 二: 2, 两: 2, 三: 3, 四: 4, 五: 5, 六: 6, 七: 7, 八: 8, 九: 9,
  };
  if (s === '十') return 10;
  if (s.includes('十')) {
    const [left, right] = s.split('十');
    const leftNum = left ? (digitMap[left] ?? NaN) : 1;
    const rightNum = right ? (digitMap[right] ?? NaN) : 0;
    if (Number.isNaN(leftNum) || Number.isNaN(rightNum)) return null;
    return leftNum * 10 + rightNum;
  }
  return digitMap[s] ?? null;
}

export function parseHourMinuteFromText(text: string): { hour: number; minute: number } | null {
  const normalized = text.replaceAll('：', ':');

  const cnHalf = normalized.match(/([零一二两三四五六七八九十\d]{1,3})\s*点半/);
  if (cnHalf) {
    const h = cnDigitsToInt(cnHalf[1]);
    if (h !== null) return { hour: to24Hour(h, normalized), minute: 30 };
  }

  const cnDot = normalized.match(/([零一二两三四五六七八九十\d]{1,3})\s*点/);
  if (cnDot) {
    const h = cnDigitsToInt(cnDot[1]);
    if (h !== null) return { hour: to24Hour(h, normalized), minute: 0 };
  }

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
  if (/凌晨\s*12点|午夜\s*12点/.test(text)) return 0;
  if (/中午\s*12点/.test(text)) return 12;
  if (/晚上\s*12点|今晚\s*12点/.test(text)) return 23;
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

function weekdayFromText(text: string): number | null {
  const match = text.match(/(?:本周|下周)?周([一二三四五六日天])/);
  if (!match) return null;
  const map: Record<string, number> = { 一: 1, 二: 2, 三: 3, 四: 4, 五: 5, 六: 6, 日: 7, 天: 7 };
  return map[match[1]] ?? null;
}

function addDaysInShanghai(referenceNow: Date, plusDays: number): { year: number; month: number; day: number } {
  const p = shanghaiDateParts(referenceNow);
  const utc = new Date(Date.UTC(p.year, p.month - 1, p.day + plusDays, 0, 0, 0));
  return { year: utc.getUTCFullYear(), month: utc.getUTCMonth() + 1, day: utc.getUTCDate() };
}

export interface TimeParseResult {
  dueAt: string;
  timeText: string;
}

function extractTimeText(normalized: string): string {
  const match = normalized.match(
    /(今天|明天|后天|今晚|明晚|(?:本周|下周)?周[一二三四五六日天])\s*(上午|中午|下午|晚上|凌晨|早上|傍晚|晚间)?\s*([零一二两三四五六七八九十\d]{1,3}(?:点半|点(?:\s*[零一二两三四五六七八九十\d]{1,2}\s*分?)?)|\d{1,2}\s*:\s*\d{2})?/,
  );
  return match?.[0]?.trim() || normalized;
}

export function inferRelativeDueAt(text: string, referenceNow: Date): TimeParseResult | null {
  const normalized = text.trim();
  let dayOffset: number | null = null;
  if (/后天/.test(normalized)) dayOffset = 2;
  else if (/明天|明晚/.test(normalized)) dayOffset = 1;
  else if (/今天|今晚/.test(normalized)) dayOffset = 0;
  if (dayOffset === null) {
    const targetWeekday = weekdayFromText(normalized);
    if (targetWeekday !== null) {
      const todayWeekday = shanghaiDateParts(referenceNow).weekday;
      let offset = (targetWeekday - todayWeekday + 7) % 7;
      if (/下周/.test(normalized)) offset += 7;
      dayOffset = offset;
    }
  }
  if (dayOffset === null) return null;

  const time = parseHourMinuteFromText(normalized) ?? { hour: 23, minute: 59 };
  const targetDate = addDaysInShanghai(referenceNow, dayOffset);
  const dueAt = buildShanghaiIso(targetDate.year, targetDate.month, targetDate.day, time.hour, time.minute);
  return { dueAt, timeText: extractTimeText(normalized) };
}

function splitByClause(text: string): string[] {
  return text
    .split(/[，,。；;！!？?\n]/)
    .map((item) => item.trim())
    .filter(Boolean);
}

function cleanTitleAfterTimeRemoval(title: string): string {
  return title
    .replace(/^(在|于|到|要|请)\s*/, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function removeTimeFromTitle(title: string, timeText: string): { title: string; removed: boolean } {
  const removed = title.replace(timeText, '').trim();
  const cleaned = cleanTitleAfterTimeRemoval(removed);
  if (cleaned.length < 2) return { title, removed: false };
  return { title: cleaned, removed: cleaned !== title };
}

function similarity(a: string, b: string): number {
  if (!a || !b) return 0;
  let hit = 0;
  for (const ch of a) {
    if (b.includes(ch)) hit++;
  }
  return hit / Math.max(a.length, b.length);
}

function pickClauseForTask(task: TaskDraft, sourceText: string): string {
  const clauses = splitByClause(sourceText);
  if (clauses.length <= 1) return sourceText;
  let best = clauses[0];
  let bestScore = -1;
  for (const clause of clauses) {
    const score = similarity(task.title ?? '', clause);
    if (score > bestScore) {
      bestScore = score;
      best = clause;
    }
  }
  return best;
}

function sanitizeDueAt(task: TaskDraft, sourceText: string, referenceNow: Date): TaskDraft {
  const scopedText = pickClauseForTask(task, sourceText);
  if (!hasDatePhrase(scopedText)) return task;

  const inferred = inferRelativeDueAt(scopedText, referenceNow);
  if (!inferred) return task;

  if (!task.due_at) {
    const titleAdjusted = removeTimeFromTitle(task.title ?? '', inferred.timeText);
    return {
      ...task,
      title: titleAdjusted.title,
      due_at: inferred.dueAt,
      time_parse_source: 'rule',
      time_text_removed: titleAdjusted.removed,
      time_text: titleAdjusted.removed ? inferred.timeText : null,
      confidence: { ...task.confidence, due_at: Math.max(0.6, task.confidence?.due_at ?? 0.6) },
    };
  }

  const parsed = new Date(task.due_at);
  if (Number.isNaN(parsed.getTime())) {
    const titleAdjusted = removeTimeFromTitle(task.title ?? '', inferred.timeText);
    return {
      ...task,
      title: titleAdjusted.title,
      due_at: inferred.dueAt,
      time_parse_source: 'corrected',
      time_text_removed: titleAdjusted.removed,
      time_text: titleAdjusted.removed ? inferred.timeText : null,
      confidence: { ...task.confidence, due_at: Math.max(0.55, task.confidence?.due_at ?? 0.55) },
    };
  }

  const inferredParsed = new Date(inferred.dueAt);
  const hasExplicitTime = parseHourMinuteFromText(scopedText) !== null;
  const sameDate =
    parsed.getFullYear() === inferredParsed.getFullYear() &&
    parsed.getMonth() === inferredParsed.getMonth() &&
    parsed.getDate() === inferredParsed.getDate();
  const timeConflict =
    parsed.getHours() !== inferredParsed.getHours() ||
    parsed.getMinutes() !== inferredParsed.getMinutes();

  if (hasExplicitTime && sameDate && timeConflict) {
    const titleAdjusted = removeTimeFromTitle(task.title ?? '', inferred.timeText);
    return {
      ...task,
      title: titleAdjusted.title,
      due_at: inferred.dueAt,
      time_parse_source: 'corrected',
      time_text_removed: titleAdjusted.removed,
      time_text: titleAdjusted.removed ? inferred.timeText : null,
      confidence: { ...task.confidence, due_at: Math.max(0.65, task.confidence?.due_at ?? 0.65) },
    };
  }

  if (task.title && inferred.timeText) {
    const titleAdjusted = removeTimeFromTitle(task.title, inferred.timeText);
    if (titleAdjusted.removed) {
      return {
        ...task,
        title: titleAdjusted.title,
        time_parse_source: task.time_parse_source ?? 'llm',
        time_text_removed: true,
        time_text: inferred.timeText,
      };
    }
  }
  return { ...task, time_parse_source: task.time_parse_source ?? 'llm', time_text_removed: false, time_text: null };
}

export function sanitizeParseResult(result: ParseResult, sourceText: string, referenceNow: Date): ParseResult {
  return {
    ...result,
    tasks: result.tasks.map((task) => sanitizeDueAt(task, sourceText, referenceNow)),
  };
}

async function handler(req: Request): Promise<Response> {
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
        temperature: 0,
        max_tokens: 1024,
        thinking: { type: 'disabled' },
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
}

if (import.meta.main) {
  Deno.serve(handler);
}

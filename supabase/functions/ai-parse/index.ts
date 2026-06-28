import { loadAiProviderConfig } from "../_shared/ai_provider_config.ts";

declare const Deno: {
  env: {
    get(name: string): string | undefined;
  };
  serve(
    handler: (req: Request) => Response | Promise<Response>,
  ): void;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

interface ParseRequest {
  mode?: "parse";
  text: string;
  imageBase64?: string;
}

interface CategoryRequest {
  mode: "category";
  title?: string;
  note?: string | null;
  sourceText?: string | null;
  due_at?: string | null;
}

type AiParseRequest = ParseRequest | CategoryRequest;

interface TaskDraft {
  title: string;
  due_at: string | null;
  category_key?: string | null;
  category_name?: string | null;
  category_confidence?: number;
  course_name: string | null;
  is_important: boolean;
  note: string | null;
  time_parse_source?: "rule" | "llm" | "corrected";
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

interface CategoryResult {
  category_key?: string | null;
  category_name?: string | null;
  category_confidence?: number;
  course_name?: string | null;
}

interface NormalizedCategoryResult {
  category_key: string;
  category_name: string;
  category_confidence: number;
  course_name: string;
}

const SYSTEM_PROMPT =
  `You are a task parser for a student-oriented todo app. Extract tasks from the given text.

Preset task categories:
- study: 学习
- work: 工作
- life: 生活
- health: 健康
- shopping: 购物
- travel: 出行
- finance: 财务
- other: 其他

Return ONLY valid JSON in this exact format:
{
  "tasks": [
    {
      "title": "string",
      "due_at": "ISO8601 or null",
      "category_key": "study|work|life|health|shopping|travel|finance|other",
      "category_name": "学习|工作|生活|健康|购物|出行|财务|其他",
      "category_confidence": 0.0-1.0,
      "course_name": "same value as category_name for legacy clients",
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
- Always choose exactly one preset category for each task
- Use other/其他 when the category is unclear or confidence is low
- Do not invent categories outside the preset list
- Set course_name to the same value as category_name for legacy clients
- If source text contains explicit time (for example "17:00", "下午五点"), include that time in due_at
- If only date is known but no time, set due_at to that date at 23:59:00+08:00
- For recurring weekly phrases like "每周日晚20:00" or "每周日22:00", keep the weekly wording in the title/note and set due_at to the next occurrence using the current reference time
- Do not rewrite "每周日晚" as "每晚"; preserve the weekday
- Use Asia/Shanghai timezone and ISO8601 format when due_at is not null
- Mark as important if deadline is within 2 days or text says urgent/important
- Use zh_CN locale for course names if source is Chinese
- Return empty tasks array if text contains no actionable tasks`;

const CATEGORY_CLASSIFICATION_PROMPT =
  `You classify one existing todo task for a todo app.

Preset task categories:
- study: 学习
- work: 工作
- life: 生活
- health: 健康
- shopping: 购物
- travel: 出行
- finance: 财务
- other: 其他

Return ONLY valid JSON in this exact format:
{
  "category_key": "study|work|life|health|shopping|travel|finance|other",
  "category_name": "学习|工作|生活|健康|购物|出行|财务|其他",
  "category_confidence": 0.0-1.0,
  "course_name": "same value as category_name for legacy clients"
}

Rules:
- Choose exactly one preset category
- Never create a new category
- Use the title as primary evidence; use note, source_text, and due_at only as secondary evidence
- If the task is clearly school/course/homework/exam related, choose study/学习
- If the task is clearly job/project/meeting/client related, choose work/工作
- If the task is personal chores/family/general life admin, choose life/生活
- If the task is exercise/medical/sleep/diet related, choose health/健康
- If the task is buying/order/pickup/package related, choose shopping/购物
- If the task is commute/trip/ticket/hotel/navigation related, choose travel/出行
- If the task is bill/payment/budget/tax/banking related, choose finance/财务
- If unclear, mixed, or confidence would be below 0.5, choose other/其他
- Set course_name to the same value as category_name`;

const SHANGHAI_TZ = "Asia/Shanghai";
const SHANGHAI_OFFSET = "+08:00";
const MIN_TRUSTED_CATEGORY_CONFIDENCE = 0.5;
const CATEGORY_PRESETS = [
  { key: "study", name: "学习" },
  { key: "work", name: "工作" },
  { key: "life", name: "生活" },
  { key: "health", name: "健康" },
  { key: "shopping", name: "购物" },
  { key: "travel", name: "出行" },
  { key: "finance", name: "财务" },
  { key: "other", name: "其他" },
] as const;

export function getShanghaiNowIso(): string {
  return toShanghaiIso(new Date());
}

function hasDatePhrase(text: string): boolean {
  return /今天|明天|后天|今晚|明晚|下周|本周|周[一二三四五六日天]|\d{1,2}\s*月\s*\d{1,2}\s*(?:日|号)?/
    .test(text);
}

function shanghaiDateParts(
  date: Date,
): { year: number; month: number; day: number; weekday: number } {
  const formatter = new Intl.DateTimeFormat("en-CA", {
    timeZone: SHANGHAI_TZ,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    weekday: "short",
  });
  const parts = formatter.formatToParts(date);
  const map = new Map(parts.map((p) => [p.type, p.value]));
  const weekdayToken = map.get("weekday") ?? "Mon";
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
    year: Number(map.get("year")),
    month: Number(map.get("month")),
    day: Number(map.get("day")),
    weekday: weekdayMap[weekdayToken] ?? 1,
  };
}

function buildShanghaiIso(
  year: number,
  month: number,
  day: number,
  hour: number,
  minute: number,
): string {
  const y = String(year).padStart(4, "0");
  const m = String(month).padStart(2, "0");
  const d = String(day).padStart(2, "0");
  const hh = String(hour).padStart(2, "0");
  const mm = String(minute).padStart(2, "0");
  return `${y}-${m}-${d}T${hh}:${mm}:00${SHANGHAI_OFFSET}`;
}

export function toShanghaiIso(date: Date): string {
  const p = shanghaiDateParts(date);
  return buildShanghaiIso(
    p.year,
    p.month,
    p.day,
    date.getHours(),
    date.getMinutes(),
  );
}

function cnDigitsToInt(raw: string): number | null {
  const s = raw.trim();
  if (!s) return null;
  if (/^\d+$/.test(s)) return Number(s);
  const digitMap: Record<string, number> = {
    零: 0,
    一: 1,
    二: 2,
    两: 2,
    三: 3,
    四: 4,
    五: 5,
    六: 6,
    七: 7,
    八: 8,
    九: 9,
  };
  if (s === "十") return 10;
  if (s.includes("十")) {
    const [left, right] = s.split("十");
    const leftNum = left ? (digitMap[left] ?? NaN) : 1;
    const rightNum = right ? (digitMap[right] ?? NaN) : 0;
    if (Number.isNaN(leftNum) || Number.isNaN(rightNum)) return null;
    return leftNum * 10 + rightNum;
  }
  return digitMap[s] ?? null;
}

export function parseHourMinuteFromText(
  text: string,
): { hour: number; minute: number } | null {
  const normalized = text.replaceAll("：", ":");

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
      return {
        hour: to24Hour(h, normalized),
        minute: Math.max(0, Math.min(59, m)),
      };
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
      return {
        hour: to24Hour(h, normalized),
        minute: Math.max(0, Math.min(59, m)),
      };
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
  const map: Record<string, number> = {
    一: 1,
    二: 2,
    三: 3,
    四: 4,
    五: 5,
    六: 6,
    日: 7,
    天: 7,
  };
  return map[match[1]] ?? null;
}

function weeklyWeekdayFromText(text: string): number | null {
  const match = text.match(/每周([一二三四五六日天])/);
  if (!match) return null;
  const map: Record<string, number> = {
    一: 1,
    二: 2,
    三: 3,
    四: 4,
    五: 5,
    六: 6,
    日: 7,
    天: 7,
  };
  return map[match[1]] ?? null;
}

function addDaysInShanghai(
  referenceNow: Date,
  plusDays: number,
): { year: number; month: number; day: number } {
  const p = shanghaiDateParts(referenceNow);
  const utc = new Date(
    Date.UTC(p.year, p.month - 1, p.day + plusDays, 0, 0, 0),
  );
  return {
    year: utc.getUTCFullYear(),
    month: utc.getUTCMonth() + 1,
    day: utc.getUTCDate(),
  };
}

function shanghaiIsoDateParts(
  iso: string,
): { year: number; month: number; day: number } | null {
  const match = iso.match(/^(\d{4})-(\d{2})-(\d{2})T/);
  if (!match) return null;
  return {
    year: Number(match[1]),
    month: Number(match[2]),
    day: Number(match[3]),
  };
}

function shanghaiTimePartsFromIso(
  iso: string,
): { hour: number; minute: number } | null {
  const match = iso.match(/^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})/);
  if (!match) return null;
  return { hour: Number(match[4]), minute: Number(match[5]) };
}

function addDaysToShanghaiIsoDate(
  iso: string,
  plusDays: number,
): { year: number; month: number; day: number } | null {
  const parts = shanghaiIsoDateParts(iso);
  if (!parts) return null;
  const utc = new Date(
    Date.UTC(parts.year, parts.month - 1, parts.day + plusDays, 0, 0, 0),
  );
  return {
    year: utc.getUTCFullYear(),
    month: utc.getUTCMonth() + 1,
    day: utc.getUTCDate(),
  };
}

function mergeShanghaiDateWithExistingTime(
  dateIso: string,
  timeIso: string | null,
): string | null {
  if (!timeIso) return null;
  const date = shanghaiIsoDateParts(dateIso);
  const time = shanghaiTimePartsFromIso(timeIso);
  if (!date || !time) return null;
  return buildShanghaiIso(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
}

export interface TimeParseResult {
  dueAt: string;
  timeText: string;
}

interface ScheduleEntry {
  courseName: string;
  dueAt: string;
}

function normalizeCourseKey(value: string | null | undefined): string {
  return (value ?? "").replace(/\s+/g, "").toLowerCase();
}

function normalizeCategoryName(value: string | null | undefined): string {
  return (value ?? "").replace(/\s+/g, "");
}

function resolvePresetCategory(
  task: TaskDraft,
): typeof CATEGORY_PRESETS[number] {
  const confidence = Number.isFinite(task.category_confidence)
    ? task.category_confidence!
    : task.confidence?.course_name ?? 0;
  if (confidence < MIN_TRUSTED_CATEGORY_CONFIDENCE) {
    return CATEGORY_PRESETS[CATEGORY_PRESETS.length - 1];
  }

  const key = (task.category_key ?? "").trim().toLowerCase();
  return CATEGORY_PRESETS.find((category) => category.key === key) ??
    CATEGORY_PRESETS.find((category) =>
      normalizeCategoryName(category.name) ===
        normalizeCategoryName(task.category_name)
    ) ??
    CATEGORY_PRESETS.find((category) =>
      normalizeCategoryName(category.name) ===
        normalizeCategoryName(task.course_name)
    ) ??
    CATEGORY_PRESETS[CATEGORY_PRESETS.length - 1];
}

function normalizeTaskCategory(task: TaskDraft): TaskDraft {
  const category = resolvePresetCategory(task);
  const rawConfidence = Number.isFinite(task.category_confidence)
    ? task.category_confidence!
    : task.confidence?.course_name ?? 0;
  const categoryConfidence = category.key === "other"
    ? Math.min(rawConfidence, MIN_TRUSTED_CATEGORY_CONFIDENCE)
    : rawConfidence;
  return {
    ...task,
    category_key: category.key,
    category_name: category.name,
    category_confidence: categoryConfidence,
    course_name: category.name,
    confidence: {
      ...task.confidence,
      course_name: categoryConfidence,
    },
  };
}

export function normalizeCategoryResult(
  result: CategoryResult,
): NormalizedCategoryResult {
  const rawConfidence = Number.isFinite(result.category_confidence)
    ? result.category_confidence!
    : 0;
  const category = resolvePresetCategory({
    title: "",
    due_at: null,
    category_key: result.category_key,
    category_name: result.category_name,
    category_confidence: rawConfidence,
    course_name: result.course_name ?? null,
    is_important: false,
    note: null,
    confidence: { title: 0, due_at: 0, course_name: rawConfidence },
  });
  const categoryConfidence = category.key === "other"
    ? Math.min(rawConfidence, MIN_TRUSTED_CATEGORY_CONFIDENCE)
    : rawConfidence;
  return {
    category_key: category.key,
    category_name: category.name,
    category_confidence: categoryConfidence,
    course_name: category.name,
  };
}

function parseScheduleEntries(
  sourceText: string,
  referenceNow: Date,
): ScheduleEntry[] {
  const reference = shanghaiDateParts(referenceNow);
  return sourceText
    .split(/\n/)
    .map((line) =>
      line.replace(/^.*?(?:考试预排表|考试安排|考试时间表)\s*[:：]\s*/, "")
        .trim()
    )
    .map((line) => {
      const match = line.match(
        /^\s*(?:[-*•]\s*)?([A-Za-z0-9+#\u4e00-\u9fa5][A-Za-z0-9+#\u4e00-\u9fa5\s]*?)\s+(\d{1,2})\s*(?:[.．/-]|月)\s*(\d{1,2})\s*(?:日|号)?[\s\S]*?(\d{1,2})\s*[:：]\s*(\d{2})/,
      );
      if (!match) return null;
      const courseName = match[1].replace(/\s+/g, " ").trim();
      const month = Number(match[2]);
      const day = Number(match[3]);
      const hour = Number(match[4]);
      const minute = Number(match[5]);
      if (
        !courseName ||
        month < 1 ||
        month > 12 ||
        day < 1 ||
        day > 31 ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59
      ) {
        return null;
      }
      return {
        courseName,
        dueAt: buildShanghaiIso(reference.year, month, day, hour, minute),
      };
    })
    .filter((entry): entry is ScheduleEntry => entry !== null);
}

function extractTimeText(normalized: string): string {
  const match = normalized.match(
    /((?:今天|明天|后天|今晚|明晚|(?:本周|下周)?周[一二三四五六日天]|\d{1,2}\s*月\s*\d{1,2}\s*(?:日|号)?)\s*(?:上午|中午|下午|晚上|凌晨|早上|傍晚|晚间)?\s*(?:[零一二两三四五六七八九十\d]{1,3}(?:点半|点(?:\s*[零一二两三四五六七八九十\d]{1,2}\s*分?)?)|\d{1,2}\s*:\s*\d{2})?)/,
  );
  return match?.[0]?.trim() || normalized;
}

function implicitDaypartTime(
  text: string,
): { hour: number; minute: number } | null {
  if (/上午/.test(text)) return { hour: 12, minute: 0 };
  if (/中午/.test(text)) return { hour: 12, minute: 0 };
  if (/下午/.test(text)) return { hour: 18, minute: 0 };
  if (/晚上|今晚|明晚|傍晚|晚间/.test(text)) return { hour: 23, minute: 59 };
  return null;
}

function dueTimeFromText(
  text: string,
): { hour: number; minute: number; hasTimeHint: boolean } {
  const explicit = parseHourMinuteFromText(text);
  if (explicit) return { ...explicit, hasTimeHint: true };
  const implicit = implicitDaypartTime(text);
  if (implicit) return { ...implicit, hasTimeHint: true };
  return { hour: 23, minute: 59, hasTimeHint: false };
}

export function inferRelativeDueAt(
  text: string,
  referenceNow: Date,
): TimeParseResult | null {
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
      if (/下周/.test(normalized)) {
        offset = todayWeekday === 7
          ? 7 + targetWeekday
          : (8 - todayWeekday) + (targetWeekday - 1);
      }
      dayOffset = offset;
    }
  }
  if (dayOffset === null) return null;

  const time = dueTimeFromText(normalized);
  const targetDate = addDaysInShanghai(referenceNow, dayOffset);
  const dueAt = buildShanghaiIso(
    targetDate.year,
    targetDate.month,
    targetDate.day,
    time.hour,
    time.minute,
  );
  return { dueAt, timeText: extractTimeText(normalized) };
}

function inferWeeklyDueAt(
  text: string,
  referenceNow: Date,
): TimeParseResult | null {
  const normalized = text.trim();
  const targetWeekday = weeklyWeekdayFromText(normalized);
  if (targetWeekday === null) return null;

  const today = shanghaiDateParts(referenceNow);
  let offset = (targetWeekday - today.weekday + 7) % 7;
  const time = dueTimeFromText(normalized);
  let targetDate = addDaysInShanghai(referenceNow, offset);
  let dueAt = buildShanghaiIso(
    targetDate.year,
    targetDate.month,
    targetDate.day,
    time.hour,
    time.minute,
  );
  if (new Date(dueAt).getTime() <= referenceNow.getTime()) {
    offset += 7;
    targetDate = addDaysInShanghai(referenceNow, offset);
    dueAt = buildShanghaiIso(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      time.hour,
      time.minute,
    );
  }
  return { dueAt, timeText: extractTimeText(normalized) };
}

function inferAbsoluteDueAt(
  text: string,
  referenceNow: Date,
): TimeParseResult | null {
  const normalized = text.trim();
  const match = normalized.match(/(\d{1,2})\s*月\s*(\d{1,2})\s*(?:日|号)?/);
  if (!match) return null;
  const reference = shanghaiDateParts(referenceNow);
  const month = Number(match[1]);
  const day = Number(match[2]);
  if (Number.isNaN(month) || Number.isNaN(day)) return null;
  let year = reference.year;
  if (
    month < reference.month ||
    (month === reference.month && day < reference.day)
  ) {
    year += 1;
  }
  const time = dueTimeFromText(normalized);
  return {
    dueAt: buildShanghaiIso(year, month, day, time.hour, time.minute),
    timeText: extractTimeText(normalized),
  };
}

function splitByClause(text: string): string[] {
  return text
    .split(/[，,。；;！!？?\n]/)
    .map((item) => item.trim())
    .filter(Boolean);
}

function hasRelativeDatePhrase(text: string): boolean {
  return /今天|明天|后天|今晚|明晚|(?:本周|下周)?周[一二三四五六日天]/.test(
    text,
  );
}

function taskMatchesScheduleEntry(
  task: TaskDraft,
  entry: ScheduleEntry,
): boolean {
  const courseKey = normalizeCourseKey(entry.courseName);
  if (!courseKey) return false;
  const taskText = `${task.title} ${task.course_name ?? ""} ${task.note ?? ""}`;
  if (!/考|考试/.test(taskText)) return false;
  return normalizeCourseKey(taskText).includes(courseKey);
}

function correctScheduledExamTasks(
  tasks: TaskDraft[],
  scheduleEntries: ScheduleEntry[],
): TaskDraft[] {
  if (scheduleEntries.length === 0) return tasks;
  return tasks.map((task) => {
    const entry = scheduleEntries.find((item) =>
      taskMatchesScheduleEntry(task, item)
    );
    if (!entry || task.due_at === entry.dueAt) return task;
    return {
      ...task,
      due_at: entry.dueAt,
      time_parse_source: "corrected",
      confidence: {
        ...task.confidence,
        due_at: Math.max(0.9, task.confidence?.due_at ?? 0.9),
      },
    };
  });
}

function cleanTitleAfterTimeRemoval(title: string): string {
  return title
    .replace(/^(在|于|到|要)\s*/, "")
    .replace(/\s+/g, " ")
    .trim();
}

function removeTimeFromTitle(
  title: string,
  timeText: string,
): { title: string; removed: boolean } {
  let removed = title.replace(timeText, "").trim();
  if (removed === title) {
    const looseTimeText = timeText
      .replace(
        /\s*[零一二两三四五六七八九十\d]{1,3}(?:点半|点(?:\s*[零一二两三四五六七八九十\d]{1,2}\s*分?)?)\s*$/,
        "",
      )
      .replace(/\s*\d{1,2}\s*:\s*\d{2}\s*$/, "")
      .trim();
    if (looseTimeText && looseTimeText !== timeText) {
      removed = title.replace(looseTimeText, "").trim();
    }
  }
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
    const score = similarity(task.title ?? "", clause);
    if (score > bestScore) {
      bestScore = score;
      best = clause;
    }
  }
  return best;
}

function sanitizeDueAt(
  task: TaskDraft,
  sourceText: string,
  referenceNow: Date,
): TaskDraft {
  const scopedText = pickClauseForTask(task, sourceText);
  if (!hasDatePhrase(scopedText)) return task;

  const inferred = inferRelativeDueAt(scopedText, referenceNow) ??
    inferAbsoluteDueAt(scopedText, referenceNow);
  if (!inferred) return task;

  if (!task.due_at) {
    const titleAdjusted = removeTimeFromTitle(
      task.title ?? "",
      inferred.timeText,
    );
    return {
      ...task,
      title: titleAdjusted.title,
      due_at: inferred.dueAt,
      time_parse_source: "rule",
      time_text_removed: titleAdjusted.removed,
      time_text: titleAdjusted.removed ? inferred.timeText : null,
      confidence: {
        ...task.confidence,
        due_at: Math.max(0.6, task.confidence?.due_at ?? 0.6),
      },
    };
  }

  const parsed = new Date(task.due_at);
  if (Number.isNaN(parsed.getTime())) {
    const titleAdjusted = removeTimeFromTitle(
      task.title ?? "",
      inferred.timeText,
    );
    return {
      ...task,
      title: titleAdjusted.title,
      due_at: inferred.dueAt,
      time_parse_source: "corrected",
      time_text_removed: titleAdjusted.removed,
      time_text: titleAdjusted.removed ? inferred.timeText : null,
      confidence: {
        ...task.confidence,
        due_at: Math.max(0.55, task.confidence?.due_at ?? 0.55),
      },
    };
  }

  const inferredParsed = new Date(inferred.dueAt);
  const hasTimeHint = dueTimeFromText(scopedText).hasTimeHint;
  const sameDate = parsed.getFullYear() === inferredParsed.getFullYear() &&
    parsed.getMonth() === inferredParsed.getMonth() &&
    parsed.getDate() === inferredParsed.getDate();
  const dateConflict = !sameDate;
  const timeConflict = parsed.getHours() !== inferredParsed.getHours() ||
    parsed.getMinutes() !== inferredParsed.getMinutes();

  if (hasRelativeDatePhrase(scopedText) && dateConflict) {
    const titleAdjusted = removeTimeFromTitle(
      task.title ?? "",
      inferred.timeText,
    );
    const correctedDueAt = hasTimeHint
      ? inferred.dueAt
      : mergeShanghaiDateWithExistingTime(inferred.dueAt, task.due_at) ??
        inferred.dueAt;
    return {
      ...task,
      title: titleAdjusted.title,
      due_at: correctedDueAt,
      time_parse_source: "corrected",
      time_text_removed: titleAdjusted.removed,
      time_text: titleAdjusted.removed ? inferred.timeText : null,
      confidence: {
        ...task.confidence,
        due_at: Math.max(0.65, task.confidence?.due_at ?? 0.65),
      },
    };
  }

  if (hasTimeHint && sameDate && timeConflict) {
    const titleAdjusted = removeTimeFromTitle(
      task.title ?? "",
      inferred.timeText,
    );
    return {
      ...task,
      title: titleAdjusted.title,
      due_at: inferred.dueAt,
      time_parse_source: "corrected",
      time_text_removed: titleAdjusted.removed,
      time_text: titleAdjusted.removed ? inferred.timeText : null,
      confidence: {
        ...task.confidence,
        due_at: Math.max(0.65, task.confidence?.due_at ?? 0.65),
      },
    };
  }

  if (task.title && inferred.timeText) {
    const titleAdjusted = removeTimeFromTitle(task.title, inferred.timeText);
    if (titleAdjusted.removed) {
      return {
        ...task,
        title: titleAdjusted.title,
        time_parse_source: task.time_parse_source ?? "llm",
        time_text_removed: true,
        time_text: inferred.timeText,
      };
    }
  }
  return {
    ...task,
    time_parse_source: task.time_parse_source ?? "llm",
    time_text_removed: false,
    time_text: null,
  };
}

function correctPreviousDayDependencies(
  tasks: TaskDraft[],
  sourceText: string,
): TaskDraft[] {
  const anchor = tasks.find((task) =>
    task.due_at &&
    /验收/.test(`${task.title} ${task.note ?? ""}`) &&
    !/报告|提交|发到|学习通/.test(task.title)
  );
  if (!anchor?.due_at) return tasks;
  const anchorDueAt = anchor.due_at;
  return tasks.map((task) => {
    const text = `${task.title} ${task.note ?? ""}`;
    if (!/验收前一天/.test(text) && !/验收前一天/.test(sourceText)) return task;
    if (!/报告|提交|发到|学习通/.test(text)) return task;
    if (
      task.course_name && anchor.course_name &&
      task.course_name !== anchor.course_name
    ) return task;
    if (
      !task.due_at ||
      new Date(task.due_at).getTime() < new Date(anchorDueAt).getTime()
    ) return task;

    const previous = addDaysToShanghaiIsoDate(anchorDueAt, -1);
    if (!previous) return task;
    const dependencyIndex = sourceText.indexOf("验收前一天");
    const dependencyText = dependencyIndex >= 0
      ? sourceText.slice(dependencyIndex, dependencyIndex + 120)
      : text;
    const time = parseHourMinuteFromText(`${text} ${dependencyText}`) ??
      { hour: 23, minute: 59 };
    return {
      ...task,
      due_at: buildShanghaiIso(
        previous.year,
        previous.month,
        previous.day,
        time.hour,
        time.minute,
      ),
      time_parse_source: "corrected",
      confidence: {
        ...task.confidence,
        due_at: Math.min(task.confidence?.due_at ?? 0.7, 0.7),
      },
    };
  });
}

function addMissingProgressChecks(
  tasks: TaskDraft[],
  sourceText: string,
  referenceNow: Date,
): TaskDraft[] {
  if (tasks.some((task) => /抽查/.test(`${task.title} ${task.note ?? ""}`))) {
    return tasks;
  }
  const clause = splitByClause(sourceText).find((item) => /抽查/.test(item));
  if (!clause) return tasks;
  const inferred = inferAbsoluteDueAt(clause, referenceNow) ??
    inferRelativeDueAt(clause, referenceNow);
  if (!inferred) return tasks;
  const courseName = /软件工程/.test(
      sourceText.slice(0, sourceText.indexOf(clause) + clause.length),
    )
    ? "软件工程"
    : null;
  return [
    ...tasks,
    {
      title: courseName ? `${courseName}项目进度抽查` : "准备项目进度抽查",
      due_at: inferred.dueAt,
      course_name: courseName,
      is_important: false,
      note: clause,
      time_parse_source: "rule",
      time_text_removed: false,
      time_text: null,
      confidence: {
        title: 0.85,
        due_at: 0.85,
        course_name: courseName ? 0.8 : 0,
      },
    },
  ];
}

function weeklyClauseForTask(
  task: TaskDraft,
  sourceText: string,
): string | null {
  const taskText = `${task.title} ${task.note ?? ""}`;
  const clauses = splitByClause(sourceText);
  if (/周报/.test(taskText) && /提醒/.test(taskText)) {
    return clauses.find((item) =>
      /每周[一二三四五六日天]/.test(item) && /提醒/.test(item) &&
      /周报/.test(item)
    ) ?? null;
  }
  if (/周报/.test(taskText) && (/提交|截止/.test(taskText) || !task.due_at)) {
    return clauses.find((item) =>
      /每周[一二三四五六日天]/.test(item) && /截止/.test(item) &&
      /周报/.test(item)
    ) ??
      clauses.find((item) =>
        /每周[一二三四五六日天]/.test(item) && /周报/.test(item)
      ) ??
      null;
  }
  return clauses.find((item) =>
    /每周[一二三四五六日天]/.test(item) &&
    similarity(task.title ?? "", item) >= 0.25
  ) ?? null;
}

function correctWeeklyTasks(
  tasks: TaskDraft[],
  sourceText: string,
  referenceNow: Date,
): TaskDraft[] {
  return tasks.map((task) => {
    const weeklyClause = weeklyClauseForTask(task, sourceText);
    if (!weeklyClause) return task;
    const inferred = inferWeeklyDueAt(weeklyClause, referenceNow);
    let title = task.title;
    if (/每晚/.test(title)) {
      const weekday = weeklyClause.match(/每周([一二三四五六日天])/);
      if (weekday) {
        title = title.replace(/每晚/g, `每周${weekday[1]}晚`);
      }
    }
    if (!inferred) {
      return title === task.title ? task : { ...task, title };
    }
    const shouldCorrectDueAt = !task.due_at ||
      (/周报/.test(`${task.title} ${task.note ?? ""}`) &&
        /截止/.test(weeklyClause));
    return {
      ...task,
      title,
      due_at: shouldCorrectDueAt ? inferred.dueAt : task.due_at,
      time_parse_source: shouldCorrectDueAt
        ? "corrected"
        : task.time_parse_source,
      confidence: shouldCorrectDueAt
        ? {
          ...task.confidence,
          due_at: Math.max(0.75, task.confidence?.due_at ?? 0.75),
        }
        : task.confidence,
    };
  });
}

function cancellationClausesFromSource(sourceText: string): string[] {
  return splitByClause(sourceText).filter((clause) => /取消/.test(clause));
}

function taskMatchesCancelledClause(
  task: TaskDraft,
  cancelledClause: string,
): boolean {
  const taskText = `${task.title} ${task.note ?? ""}`;
  if (/班会/.test(taskText) && /班会/.test(cancelledClause)) return true;
  if (/补课/.test(taskText) && /补课/.test(cancelledClause)) return true;
  if (/会议/.test(taskText) && /会议/.test(cancelledClause)) return true;
  return similarity(taskText, cancelledClause) >= 0.25 &&
    /班会|补课|会议|课程|课/.test(taskText);
}

function addMissingCancelledInvalidTasks(
  invalidTasks: ParseResult["invalid_tasks"],
  sourceText: string,
): ParseResult["invalid_tasks"] {
  const existingText = invalidTasks.map((item) => item.text).join("\n");
  const missing = cancellationClausesFromSource(sourceText)
    .filter((clause) => !existingText.includes(clause))
    .map((clause) => ({
      text: clause,
      reason: "原文明确取消，不生成待办任务",
    }));
  return [...invalidTasks, ...missing];
}

function removeCancelledTasks(
  tasks: TaskDraft[],
  sourceText: string,
): TaskDraft[] {
  const cancelledClauses = cancellationClausesFromSource(sourceText);
  if (cancelledClauses.length === 0) return tasks;
  return tasks.filter((task) =>
    !cancelledClauses.some((clause) => taskMatchesCancelledClause(task, clause))
  );
}

export function sanitizeParseResult(
  result: ParseResult,
  sourceText: string,
  referenceNow: Date,
): ParseResult {
  const scheduleEntries = parseScheduleEntries(sourceText, referenceNow);
  const sanitizedTasks = result.tasks.map((task) =>
    sanitizeDueAt(task, sourceText, referenceNow)
  );
  const scheduleCorrected = correctScheduledExamTasks(
    sanitizedTasks,
    scheduleEntries,
  );
  const dependencyCorrected = correctPreviousDayDependencies(
    scheduleCorrected,
    sourceText,
  );
  const progressChecked = addMissingProgressChecks(
    dependencyCorrected,
    sourceText,
    referenceNow,
  );
  const weeklyCorrected = correctWeeklyTasks(
    progressChecked,
    sourceText,
    referenceNow,
  );
  return {
    ...result,
    tasks: removeCancelledTasks(weeklyCorrected, sourceText)
      .map((task) => normalizeTaskCategory(task)),
    invalid_tasks: addMissingCancelledInvalidTasks(
      result.invalid_tasks,
      sourceText,
    ),
  };
}

async function handler(req: Request): Promise<Response> {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const providerConfig = loadAiProviderConfig((name) => Deno.env.get(name));
    if (!providerConfig) {
      return new Response(
        JSON.stringify({ error: "AI service not configured" }),
        {
          status: 500,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const body: AiParseRequest = await req.json();
    if (body.mode === "category") {
      const title = body.title?.trim() ?? "";
      const sourceText = body.sourceText?.trim() ?? "";
      if (!title && !sourceText) {
        return new Response(
          JSON.stringify({ error: "Task title is required" }),
          {
            status: 400,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      }

      const response = await fetch(providerConfig.chatCompletionsUrl, {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${providerConfig.apiKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          model: providerConfig.model,
          messages: [
            { role: "system", content: CATEGORY_CLASSIFICATION_PROMPT },
            {
              role: "user",
              content: JSON.stringify({
                title,
                note: body.note?.trim() || null,
                source_text: sourceText || null,
                due_at: body.due_at ?? null,
              }),
            },
          ],
          temperature: 0,
          max_tokens: providerConfig.maxTokens,
          thinking: { type: "disabled" },
        }),
      });

      if (!response.ok) {
        const errText = await response.text();
        console.error("DeepSeek category API error:", response.status, errText);
        return new Response(
          JSON.stringify({
            error: "AI category classification failed",
            provider_status: response.status,
            provider_body: errText,
          }),
          {
            status: 502,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      }

      const data = await response.json();
      const content = data.choices?.[0]?.message?.content ?? "";

      try {
        const jsonMatch = content.match(/\{[\s\S]*\}/);
        if (!jsonMatch) throw new Error("No JSON found in response");
        const result = normalizeCategoryResult(JSON.parse(jsonMatch[0]));
        return new Response(
          JSON.stringify(result),
          {
            status: 200,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      } catch (e) {
        console.error("Category JSON parse error:", e, "Raw content:", content);
        return new Response(
          JSON.stringify({
            error: "Failed to parse AI category response",
            raw_content: content,
          }),
          {
            status: 502,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          },
        );
      }
    }

    const parseBody = body as ParseRequest;
    if (!parseBody.text || parseBody.text.trim().length === 0) {
      return new Response(
        JSON.stringify({ error: "Text is required" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const userContent = parseBody.imageBase64
      ? [
        { type: "text", text: parseBody.text },
        {
          type: "image_url",
          image_url: { url: `data:image/jpeg;base64,${parseBody.imageBase64}` },
        },
      ]
      : parseBody.text;
    const referenceNowIso = getShanghaiNowIso();
    const referenceNow = new Date(referenceNowIso);
    const runtimeHint =
      `Current reference datetime (Asia/Shanghai): ${referenceNowIso}
Use this reference time to resolve all relative date phrases such as 今天/明天/后天/今晚/下周.`;

    const response = await fetch(providerConfig.chatCompletionsUrl, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${providerConfig.apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: providerConfig.model,
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "system", content: runtimeHint },
          { role: "user", content: userContent },
        ],
        temperature: 0,
        max_tokens: providerConfig.maxTokens,
        thinking: { type: "disabled" },
      }),
    });

    if (!response.ok) {
      const errText = await response.text();
      console.error("DeepSeek API error:", response.status, errText);
      return new Response(
        JSON.stringify({
          error: "AI parsing failed",
          provider_status: response.status,
          provider_body: errText,
        }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    const data = await response.json();
    const content = data.choices?.[0]?.message?.content ?? "";

    let result: ParseResult;
    try {
      const jsonMatch = content.match(/\{[\s\S]*\}/);
      if (!jsonMatch) throw new Error("No JSON found in response");
      result = JSON.parse(jsonMatch[0]);
    } catch (e) {
      console.error("JSON parse error:", e, "Raw content:", content);
      return new Response(
        JSON.stringify({
          error: "Failed to parse AI response",
          raw_content: content,
        }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        },
      );
    }

    return new Response(
      JSON.stringify(sanitizeParseResult(result, parseBody.text, referenceNow)),
      {
        status: 200,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  } catch (err) {
    console.error("Edge Function error:", err);
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      },
    );
  }
}

if (import.meta.main) {
  Deno.serve(handler);
}

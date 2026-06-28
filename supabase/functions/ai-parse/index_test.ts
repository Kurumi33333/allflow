import {
  inferRelativeDueAt,
  normalizeCategoryResult,
  parseHourMinuteFromText,
  sanitizeParseResult,
} from "./index.ts";

declare const Deno: {
  test(name: string, fn: () => void | Promise<void>): void;
};

Deno.test("parse 明天下午六点 => 18:00", () => {
  const result = parseHourMinuteFromText("明天下午六点交实验报告");
  if (!result) throw new Error("time should be parsed");
  if (result.hour !== 18 || result.minute !== 0) {
    throw new Error(`unexpected time ${result.hour}:${result.minute}`);
  }
});

Deno.test("infer 明天 without time => 23:59", () => {
  const now = new Date("2026-05-25T09:00:00+08:00");
  const result = inferRelativeDueAt("明天交实验报告", now);
  if (!result) throw new Error("should infer");
  if (!result.dueAt.startsWith("2026-05-26T23:59:00+08:00")) {
    throw new Error(`unexpected dueAt ${result.dueAt}`);
  }
});

Deno.test("infer 下周一上午 without hour => noon deadline", () => {
  const now = new Date("2026-06-11T09:00:00+08:00");
  const result = inferRelativeDueAt("下周一上午进行实验验收", now);
  if (!result) throw new Error("should infer");
  if (!result.dueAt.startsWith("2026-06-15T12:00:00+08:00")) {
    throw new Error(`unexpected dueAt ${result.dueAt}`);
  }
});

Deno.test("infer 下周一 on Sunday skips tomorrow when 明天 is separate", () => {
  const now = new Date("2026-06-14T09:00:00+08:00");
  const result = inferRelativeDueAt("下周一上午10:00进行Java阶段测试", now);
  if (!result) throw new Error("should infer");
  if (!result.dueAt.startsWith("2026-06-22T10:00:00+08:00")) {
    throw new Error(`unexpected dueAt ${result.dueAt}`);
  }
});

Deno.test("infer 下周三晚上8点 => next week wed 20:00", () => {
  const now = new Date("2026-05-25T09:00:00+08:00");
  const result = inferRelativeDueAt("下周三晚上8点开会", now);
  if (!result) throw new Error("should infer");
  if (!result.dueAt.startsWith("2026-06-03T20:00:00+08:00")) {
    throw new Error(`unexpected dueAt ${result.dueAt}`);
  }
});

Deno.test("edge: 今晚12点 and 凌晨12点", () => {
  const tonight = parseHourMinuteFromText("今晚12点提交");
  const dawn = parseHourMinuteFromText("凌晨12点提交");
  if (!tonight || !dawn) throw new Error("both should parse");
  if (tonight.hour !== 23) {
    throw new Error(`今晚12点 should be 23, got ${tonight.hour}`);
  }
  if (dawn.hour !== 0) {
    throw new Error(`凌晨12点 should be 0, got ${dawn.hour}`);
  }
});

Deno.test("title cleanup removes time phrase", () => {
  const now = new Date("2026-05-25T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "明天下午六点交实验报告",
          due_at: null,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.2, course_name: 0.1 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "明天下午六点交实验报告",
    now,
  );
  const task = result.tasks[0];
  if (task.title !== "交实验报告") {
    throw new Error(`unexpected title ${task.title}`);
  }
  if (task.time_text_removed !== true) {
    throw new Error("time should be removed");
  }
});

Deno.test("multi-task binding should not cross-contaminate", () => {
  const now = new Date("2026-05-25T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "明天18点交实验报告",
          due_at: null,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.2, course_name: 0.1 },
        },
        {
          title: "后天早上交英语作业",
          due_at: null,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.2, course_name: 0.1 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "明天18点交实验报告，后天早上交英语作业",
    now,
  );
  const t1 = result.tasks[0].due_at ?? "";
  const t2 = result.tasks[1].due_at ?? "";
  if (!t1.startsWith("2026-05-26T18:00:00+08:00")) {
    throw new Error(`unexpected t1 ${t1}`);
  }
  if (!t2.startsWith("2026-05-27T23:59:00+08:00")) {
    throw new Error(`unexpected t2 ${t2}`);
  }
});

Deno.test("explicit morning time should correct llm pm conflict", () => {
  const now = new Date("2026-05-25T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "明天早上八点交作业",
          due_at: "2026-05-26T18:00:00+08:00",
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.8, course_name: 0.1 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "明天早上八点交作业",
    now,
  );
  const task = result.tasks[0];
  if (task.due_at !== "2026-05-26T08:00:00+08:00") {
    throw new Error(`unexpected corrected due_at ${task.due_at}`);
  }
  if (task.time_parse_source !== "corrected") {
    throw new Error(`unexpected source ${task.time_parse_source}`);
  }
});

Deno.test("sanitize corrects Sunday 下周一 date conflict from llm", () => {
  const now = new Date("2026-06-14T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "下周一上午10:00进行Java阶段测试",
          due_at: "2026-06-15T10:00:00+08:00",
          course_name: "Java",
          is_important: true,
          note: null,
          confidence: { title: 1, due_at: 0.9, course_name: 0.8 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "下周一上午10:00进行Java阶段测试。",
    now,
  );
  const task = result.tasks[0];
  if (task.due_at !== "2026-06-22T10:00:00+08:00") {
    throw new Error(`unexpected corrected due_at ${task.due_at}`);
  }
  if (task.time_parse_source !== "corrected") {
    throw new Error(`unexpected source ${task.time_parse_source}`);
  }
});

Deno.test("sanitize preserves 请假 title after time removal", () => {
  const now = new Date("2026-06-11T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "周六中午请假同学提前发原因给班长",
          due_at: null,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.4, course_name: 0 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "如果有请假的同学，需要提前在周六中午12点前把请假原因发给班长。",
    now,
  );
  const task = result.tasks[0];
  if (!task.title.startsWith("请假")) {
    throw new Error(`unexpected title ${task.title}`);
  }
});

Deno.test("sanitize adds missed software engineering progress check", () => {
  const now = new Date("2026-06-11T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "完成软件工程需求分析文档初稿",
          due_at: "2026-06-20T23:59:00+08:00",
          course_name: "软件工程",
          is_important: false,
          note: null,
          confidence: { title: 1, due_at: 1, course_name: 1 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "还有软件工程小组项目，需求分析文档需要在 6 月 20 日前完成初稿。老师说 6 月 21 日晚上会随机抽查几个小组的进度。",
    now,
  );
  const task = result.tasks.find((item) => item.title.includes("抽查"));
  if (!task) throw new Error("progress check task should be added");
  if (task.due_at !== "2026-06-21T23:59:00+08:00") {
    throw new Error(`unexpected dueAt ${task.due_at}`);
  }
});

Deno.test("sanitize keeps previous-day report before its acceptance anchor", () => {
  const now = new Date("2026-06-11T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "计算机网络实验验收",
          due_at: "2026-06-15T23:59:00+08:00",
          course_name: "计算机网络",
          is_important: false,
          note: "下周一上午进行实验验收",
          confidence: { title: 1, due_at: 0.8, course_name: 1 },
        },
        {
          title: "组长提交计算机网络实验报告至学习通",
          due_at: "2026-06-16T20:00:00+08:00",
          course_name: "计算机网络",
          is_important: false,
          note: "验收前一天，组长把最终实验报告发到学习通",
          confidence: { title: 1, due_at: 1, course_name: 1 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "计算机网络课程下周一上午要进行实验验收。验收前一天，也就是 6 月 16 日晚上 8 点前，请组长把最终实验报告发到学习通。",
    now,
  );
  const acceptance = result.tasks[0];
  const report = result.tasks[1];
  if (acceptance.due_at !== "2026-06-15T12:00:00+08:00") {
    throw new Error(`unexpected acceptance dueAt ${acceptance.due_at}`);
  }
  if (report.due_at !== "2026-06-14T20:00:00+08:00") {
    throw new Error(`unexpected report dueAt ${report.due_at}`);
  }
});

Deno.test("sanitize corrects weekly report reminder and deadline", () => {
  const now = new Date("2026-06-14T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "学习委员每晚20:00提醒大家提交周报",
          due_at: "2026-06-14T20:00:00+08:00",
          course_name: null,
          is_important: false,
          note: "周报截止时间是每周日22:00",
          confidence: { title: 1, due_at: 0.6, course_name: 0 },
        },
        {
          title: "提交周报",
          due_at: null,
          course_name: null,
          is_important: false,
          note: "每周日22:00前提交",
          confidence: { title: 1, due_at: 0, course_name: 0 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "从本周开始，每周日晚20:00学习委员在群里提醒大家提交周报，周报截止时间是每周日22:00。",
    now,
  );

  const reminder = result.tasks[0];
  const deadline = result.tasks[1];
  if (reminder.title !== "学习委员每周日晚20:00提醒大家提交周报") {
    throw new Error(`unexpected reminder title ${reminder.title}`);
  }
  if (reminder.due_at !== "2026-06-14T20:00:00+08:00") {
    throw new Error(`unexpected reminder dueAt ${reminder.due_at}`);
  }
  if (deadline.due_at !== "2026-06-14T22:00:00+08:00") {
    throw new Error(`unexpected deadline dueAt ${deadline.due_at}`);
  }
});

Deno.test("sanitize uses exam table date only for matching exam task", () => {
  const now = new Date("2026-06-26T09:00:00+08:00");
  const source = `@全体成员 明天考习思，请同学们带好学生证和身份证。

明天第四节下课收单片机的报告，网络报告没交的也可以一起拿过来。

📢考试预排表：
习思  6.22（第17周 周一）  18：30—20：30  2-401
单片机 6.26 （第17周 周五）18：30—20：30
操作系统 7.1（第18周 周三） 18：30—20：30
python 7.6（第19周 周一）  14：30—16：30
计算机网络 7.7 （第19周 周二）9：30—11：30`;
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "参加习思考试",
          due_at: "2026-06-27T18:30:00+08:00",
          course_name: "习思",
          is_important: true,
          note: "带好学生证和身份证。考试时间18:30-20:30，地点2-401。",
          confidence: { title: 0.95, due_at: 0.9, course_name: 0.95 },
        },
        {
          title: "交单片机报告",
          due_at: "2026-06-27T12:00:00+08:00",
          course_name: "单片机",
          is_important: true,
          note: "明天第四节下课收。网络报告没交的也可以一起拿过来。",
          confidence: { title: 0.9, due_at: 0.7, course_name: 0.9 },
        },
        {
          title: "参加单片机考试",
          due_at: "2026-06-26T18:30:00+08:00",
          course_name: "单片机",
          is_important: true,
          note: "考试时间18:30-20:30。",
          confidence: { title: 0.95, due_at: 0.95, course_name: 0.95 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    source,
    now,
  );

  const thinking = result.tasks[0];
  const report = result.tasks[1];
  const mcuExam = result.tasks[2];
  if (thinking.due_at !== "2026-06-22T18:30:00+08:00") {
    throw new Error(`unexpected thinking exam dueAt ${thinking.due_at}`);
  }
  if (report.due_at !== "2026-06-27T12:00:00+08:00") {
    throw new Error(`unexpected report dueAt ${report.due_at}`);
  }
  if (mcuExam.due_at !== "2026-06-26T18:30:00+08:00") {
    throw new Error(`unexpected MCU exam dueAt ${mcuExam.due_at}`);
  }
});

Deno.test("sanitize keeps cancelled notices in invalid tasks", () => {
  const now = new Date("2026-06-14T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "参加6月17日班会",
          due_at: "2026-06-17T23:59:00+08:00",
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 1, due_at: 1, course_name: 0 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "之前说过的6月17日班会取消，不需要到教室集合。原定周六上午的补课也取消，大家不用来学校。",
    now,
  );

  if (result.tasks.some((task) => /班会|补课/.test(task.title))) {
    throw new Error("cancelled notices should not stay in tasks");
  }
  const invalidText = result.invalid_tasks.map((item) => item.text).join("\n");
  if (!invalidText.includes("6月17日班会取消")) {
    throw new Error(
      `missing cancelled class meeting invalid task: ${invalidText}`,
    );
  }
  if (!invalidText.includes("原定周六上午的补课也取消")) {
    throw new Error(
      `missing cancelled make-up class invalid task: ${invalidText}`,
    );
  }
});

Deno.test("sanitize normalizes structured category fields to presets", () => {
  const now = new Date("2026-06-14T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "准备周会",
          due_at: null,
          category_key: "work",
          category_name: "工作",
          category_confidence: 0.95,
          course_name: "软件工程",
          is_important: false,
          note: null,
          confidence: { title: 1, due_at: 0, course_name: 1 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "准备周会",
    now,
  );

  const task = result.tasks[0];
  if (task.category_key !== "work") {
    throw new Error(`unexpected category key ${task.category_key}`);
  }
  if (task.category_name !== "工作") {
    throw new Error(`unexpected category name ${task.category_name}`);
  }
  if (task.course_name !== "工作") {
    throw new Error(`unexpected legacy course_name ${task.course_name}`);
  }
});

Deno.test("sanitize falls back to other for low confidence category", () => {
  const now = new Date("2026-06-14T09:00:00+08:00");
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: "整理东西",
          due_at: null,
          category_key: "life",
          category_name: "生活",
          category_confidence: 0.1,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 1, due_at: 0, course_name: 0.1 },
        },
      ],
      invalid_tasks: [],
      source_summary: "",
    },
    "整理东西",
    now,
  );

  const task = result.tasks[0];
  if (task.category_key !== "other") {
    throw new Error(`unexpected category key ${task.category_key}`);
  }
  if (task.category_name !== "其他") {
    throw new Error(`unexpected category name ${task.category_name}`);
  }
});

Deno.test("category mode normalizes valid preset result", () => {
  const result = normalizeCategoryResult({
    category_key: "health",
    category_name: "健康",
    category_confidence: 0.91,
    course_name: "健康",
  });

  if (result.category_key !== "health") {
    throw new Error(`unexpected category key ${result.category_key}`);
  }
  if (result.category_name !== "健康") {
    throw new Error(`unexpected category name ${result.category_name}`);
  }
  if (result.course_name !== "健康") {
    throw new Error(`unexpected course_name ${result.course_name}`);
  }
});

Deno.test("category mode falls back to other for unknown or low confidence", () => {
  const unknown = normalizeCategoryResult({
    category_key: "random",
    category_name: "随机",
    category_confidence: 0.92,
    course_name: "随机",
  });
  const lowConfidence = normalizeCategoryResult({
    category_key: "work",
    category_name: "工作",
    category_confidence: 0.1,
    course_name: "工作",
  });

  if (unknown.category_key !== "other") {
    throw new Error(`unexpected unknown category key ${unknown.category_key}`);
  }
  if (lowConfidence.category_key !== "other") {
    throw new Error(
      `unexpected low confidence category key ${lowConfidence.category_key}`,
    );
  }
});

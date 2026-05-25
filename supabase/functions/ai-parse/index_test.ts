import {
  inferRelativeDueAt,
  parseHourMinuteFromText,
  sanitizeParseResult,
} from './index.ts';

declare const Deno: {
  test(name: string, fn: () => void | Promise<void>): void;
};

Deno.test('parse 明天下午六点 => 18:00', () => {
  const result = parseHourMinuteFromText('明天下午六点交实验报告');
  if (!result) throw new Error('time should be parsed');
  if (result.hour !== 18 || result.minute !== 0) {
    throw new Error(`unexpected time ${result.hour}:${result.minute}`);
  }
});

Deno.test('infer 明天 without time => 23:59', () => {
  const now = new Date('2026-05-25T09:00:00+08:00');
  const result = inferRelativeDueAt('明天交实验报告', now);
  if (!result) throw new Error('should infer');
  if (!result.dueAt.startsWith('2026-05-26T23:59:00+08:00')) {
    throw new Error(`unexpected dueAt ${result.dueAt}`);
  }
});

Deno.test('infer 下周三晚上8点 => next week wed 20:00', () => {
  const now = new Date('2026-05-25T09:00:00+08:00');
  const result = inferRelativeDueAt('下周三晚上8点开会', now);
  if (!result) throw new Error('should infer');
  if (!result.dueAt.startsWith('2026-06-03T20:00:00+08:00')) {
    throw new Error(`unexpected dueAt ${result.dueAt}`);
  }
});

Deno.test('edge: 今晚12点 and 凌晨12点', () => {
  const tonight = parseHourMinuteFromText('今晚12点提交');
  const dawn = parseHourMinuteFromText('凌晨12点提交');
  if (!tonight || !dawn) throw new Error('both should parse');
  if (tonight.hour !== 23) throw new Error(`今晚12点 should be 23, got ${tonight.hour}`);
  if (dawn.hour !== 0) throw new Error(`凌晨12点 should be 0, got ${dawn.hour}`);
});

Deno.test('title cleanup removes time phrase', () => {
  const now = new Date('2026-05-25T09:00:00+08:00');
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: '明天下午六点交实验报告',
          due_at: null,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.2, course_name: 0.1 },
        },
      ],
      invalid_tasks: [],
      source_summary: '',
    },
    '明天下午六点交实验报告',
    now,
  );
  const task = result.tasks[0];
  if (task.title !== '交实验报告') throw new Error(`unexpected title ${task.title}`);
  if (task.time_text_removed !== true) throw new Error('time should be removed');
});

Deno.test('multi-task binding should not cross-contaminate', () => {
  const now = new Date('2026-05-25T09:00:00+08:00');
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: '明天18点交实验报告',
          due_at: null,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.2, course_name: 0.1 },
        },
        {
          title: '后天早上交英语作业',
          due_at: null,
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.2, course_name: 0.1 },
        },
      ],
      invalid_tasks: [],
      source_summary: '',
    },
    '明天18点交实验报告，后天早上交英语作业',
    now,
  );
  const t1 = result.tasks[0].due_at ?? '';
  const t2 = result.tasks[1].due_at ?? '';
  if (!t1.startsWith('2026-05-26T18:00:00+08:00')) throw new Error(`unexpected t1 ${t1}`);
  if (!t2.startsWith('2026-05-27T23:59:00+08:00')) throw new Error(`unexpected t2 ${t2}`);
});

Deno.test('explicit morning time should correct llm pm conflict', () => {
  const now = new Date('2026-05-25T09:00:00+08:00');
  const result = sanitizeParseResult(
    {
      tasks: [
        {
          title: '明天早上八点交作业',
          due_at: '2026-05-26T18:00:00+08:00',
          course_name: null,
          is_important: false,
          note: null,
          confidence: { title: 0.9, due_at: 0.8, course_name: 0.1 },
        },
      ],
      invalid_tasks: [],
      source_summary: '',
    },
    '明天早上八点交作业',
    now,
  );
  const task = result.tasks[0];
  if (task.due_at !== '2026-05-26T08:00:00+08:00') {
    throw new Error(`unexpected corrected due_at ${task.due_at}`);
  }
  if (task.time_parse_source !== 'corrected') {
    throw new Error(`unexpected source ${task.time_parse_source}`);
  }
});

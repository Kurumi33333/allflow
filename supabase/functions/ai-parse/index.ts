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
      JSON.stringify(result),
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

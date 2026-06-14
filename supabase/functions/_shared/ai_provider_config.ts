export interface AiProviderConfig {
  baseUrl: string;
  apiKey: string;
  model: string;
  maxTokens: number;
  chatCompletionsUrl: string;
}

export const AI_PROVIDER_ENV = {
  baseUrl: 'AI_BASE_URL',
  apiKey: 'DEEPSEEK_API_KEY',
  model: 'AI_MODEL',
  maxTokens: 'AI_MAX_TOKENS',
} as const;

export const AI_PROVIDER_DEFAULTS = {
  baseUrl: 'https://api.deepseek.com',
  model: 'deepseek-v4-flash',
  maxTokens: 8192,
} as const;

function toChatCompletionsUrl(baseUrl: string): string {
  const normalized = baseUrl.replace(/\/+$/, '');
  if (normalized.endsWith('/chat/completions')) {
    return normalized;
  }
  if (normalized.endsWith('/v1')) {
    return `${normalized.slice(0, -3)}/chat/completions`;
  }
  return `${normalized}/chat/completions`;
}

export function loadAiProviderConfig(
  readEnv: (name: string) => string | undefined,
): AiProviderConfig | null {
  const apiKey = readEnv(AI_PROVIDER_ENV.apiKey)?.trim() ?? '';
  if (!apiKey) {
    return null;
  }

  const baseUrl =
    readEnv(AI_PROVIDER_ENV.baseUrl)?.trim() || AI_PROVIDER_DEFAULTS.baseUrl;
  const model =
    readEnv(AI_PROVIDER_ENV.model)?.trim() || AI_PROVIDER_DEFAULTS.model;
  const maxTokens = readPositiveInt(
    readEnv(AI_PROVIDER_ENV.maxTokens),
    AI_PROVIDER_DEFAULTS.maxTokens,
  );
  const chatCompletionsUrl = toChatCompletionsUrl(baseUrl);

  return { baseUrl, apiKey, model, maxTokens, chatCompletionsUrl };
}

function readPositiveInt(raw: string | undefined, fallback: number): number {
  const parsed = Number.parseInt(raw?.trim() ?? '', 10);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

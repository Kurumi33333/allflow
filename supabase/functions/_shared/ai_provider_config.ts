export interface AiProviderConfig {
  baseUrl: string;
  apiKey: string;
  model: string;
  chatCompletionsUrl: string;
}

export const AI_PROVIDER_ENV = {
  baseUrl: 'AI_BASE_URL',
  apiKey: 'DEEPSEEK_API_KEY',
  model: 'AI_MODEL',
} as const;

export const AI_PROVIDER_DEFAULTS = {
  baseUrl: 'https://api.deepseek.com/v1/chat/completions',
  model: 'deepseek-chat',
} as const;

function toChatCompletionsUrl(baseUrl: string): string {
  const normalized = baseUrl.replace(/\/+$/, '');
  if (normalized.endsWith('/chat/completions')) {
    return normalized;
  }
  if (normalized.endsWith('/v1')) {
    return `${normalized}/chat/completions`;
  }
  return `${normalized}/v1/chat/completions`;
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
  const chatCompletionsUrl = toChatCompletionsUrl(baseUrl);

  return { baseUrl, apiKey, model, chatCompletionsUrl };
}

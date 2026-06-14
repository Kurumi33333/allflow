import {
  AI_PROVIDER_DEFAULTS,
  loadAiProviderConfig,
} from './ai_provider_config.ts';

declare const Deno: {
  test(name: string, fn: () => void | Promise<void>): void;
};

Deno.test('DeepSeek base URL resolves to non-v1 chat completions endpoint', () => {
  const config = loadAiProviderConfig((name) => {
    const env: Record<string, string> = {
      DEEPSEEK_API_KEY: 'test-key',
      AI_BASE_URL: 'https://api.deepseek.com',
    };
    return env[name];
  });
  if (!config) throw new Error('config should load');
  if (config.chatCompletionsUrl !== 'https://api.deepseek.com/chat/completions') {
    throw new Error(`unexpected URL ${config.chatCompletionsUrl}`);
  }
});

Deno.test('default model is DeepSeek v4 flash for speed', () => {
  if (AI_PROVIDER_DEFAULTS.model !== 'deepseek-v4-flash') {
    throw new Error(`unexpected default model ${AI_PROVIDER_DEFAULTS.model}`);
  }
});

Deno.test('max tokens are configurable for long task extraction', () => {
  const config = loadAiProviderConfig((name) => {
    const env: Record<string, string> = {
      DEEPSEEK_API_KEY: 'test-key',
      AI_MAX_TOKENS: '8192',
    };
    return env[name];
  });
  if (!config) throw new Error('config should load');
  if (config.maxTokens !== 8192) {
    throw new Error(`unexpected max tokens ${config.maxTokens}`);
  }
});

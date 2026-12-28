interface Model {
  /** Its name on OpenRouter. */
  name: string;
  /** Its MIDSCENE_MODEL_FAMILY, see https://www.midscenejs.com/model-api-setup */
  family: string;
}

/**
 * The only list of the models that may run a case. The key is what a tag says, such as `@web-ai:helium`.
 * How to try another one, and what we measured: docs/decisions/ai-tests.md
 */
export const models: Record<string, Model> = {
  luna: { name: "openai/gpt-6-luna", family: "gpt-6" },
  helium: { name: "google/gemini-helium", family: "gemini" },
};

/** Runs every case whose tag names no model. */
export const defaultModel = "luna";

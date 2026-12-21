-- Model providers.
--
-- Models can be a bare string or a table with per-model overrides:
--   { "model-name", temperature = 0.7, top_p = 0.9, ... }
-- Known fields: name, temperature, top_p, top_k, min_p, repeat_penalty,
-- tool_calling, input_cost, output_cost, cache_read_cost, cache_write_cost.
-- API keys come from the environment; .zshrc exports them from the keychain.

smelt.provider.register("box", {
	type = "openai-compatible",
	api_base = "https://llm.home.devleo.ch/v1",
	api_key_env = "BOX_API_KEY",
	models = {
		{
			name = "Muse-Glimmer-1.5-30B-Uncensored-NVFP4",
			context_window = 262144,
			input_modalities = { "text", "image" },
			supports_reasoning = true,
			supported_reasoning_efforts = { "low", "medium", "high", "xhigh" },
			temperature = 1.0,
			top_p = 0.95,
			top_k = 64,
		},
		{
			name = "Qwen4-35B-A3B-Uncensored-NVFP4",
			context_window = 262144,
			input_modalities = { "text", "image" },
			supports_reasoning = true,
			supported_reasoning_efforts = { "off", "low", "high", "xhigh" },
			default_reasoning_effort = "high",
			temperature = 1.0,
			top_p = 0.95,
			top_k = 20,
			min_p = 0.0,
			repeat_penalty = 1.0,
		},
		{
			name = "Qwen/Qwen3.8-27B-FP8",
			temperature = 0.6,
			top_p = 0.95,
			top_k = 20,
			min_p = 0.0,
			repeat_penalty = 1.0,
		},
		{
			name = "orcarouter/Qwen3.8-27B-Uncensored-NVFP4",
			supports_reasoning = true,
			supported_reasoning_efforts = { "off", "low", "medium", "xhigh" },
			default_reasoning_effort = "xhigh",
			temperature = 0.6,
			top_p = 0.95,
			top_k = 20,
			min_p = 0.0,
			repeat_penalty = 1.0,
		},
	},
})

smelt.provider.register("as", {
	type = "openai-compatible",
	api_base = "https://litellm.hackathon.intlab.ch",
	api_key_env = "AS_API_KEY",
	models = {
		{
			name = "Qwen/Qwen3.8-Flash-Next",
			temperature = 0.4,
			top_p = 0.95,
			top_k = 20,
			min_p = 0.0,
			repeat_penalty = 1.0,
		},
	},
})

smelt.provider.register("publicai", {
	type = "openai-compatible",
	api_base = "https://api.publicai.co/v1",
	api_key_env = "PUBLICAI_API_KEY",
	models = {
		{
			name = "swiss-ai/apertus-v1.5-70b",
			context_window = 262144,
			input_cost = 0.82,
			output_cost = 2.92,
		},
	},
})

smelt.provider.register("iict", {
	type = "openai-compatible",
	api_base = "https://k8s-ray.iict-heig-vd.in/v1",
	models = {
		"Qwen/Qwen3.5-27B",
		"Qwen/Qwen3.5-122B-A10B-FP8",
	},
})

smelt.provider.register("codex", {
	type = "codex",
	api_base = "https://chatgpt.com/backend-api/codex",
})

smelt.provider.register("copilot", {
	type = "copilot",
	api_base = "https://api.individual.githubcopilot.com",
})

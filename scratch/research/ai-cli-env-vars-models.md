# Research: AI CLI Tools - Environment Variables & Default Models

## Summary

Common AI CLI tools use standard environment variables for API keys and have different approaches to default models and provider auto-detection.

## Findings

### 1. LLM (Simon Willison's CLI)

**Source**: [GitHub - simonw/llm](https://github.com/simonw/llm)

**Environment Variables**:
- Does NOT use `OPENAI_API_KEY` environment variable directly by default
- Uses custom key storage: `llm keys set openai` stores keys in `~/.config/llm/keys.json`
- Keys CAN be passed via environment variables for specific plugins

**Default Model**:
- Default: `gpt-4o-mini` (hardcoded in `llm/__init__.py`)
- Can be customized via config file
- Supports plugin-based model providers (Anthropic, Gemini, etc. via separate plugins)

**Provider Auto-Detection**:
- NO automatic provider detection
- Uses plugin system - must explicitly install plugins like `llm-anthropic`, `llm-gemini`
- Each plugin manages its own API key independently

**Key Insight**: Most sophisticated abstraction layer - unified interface with plugin architecture

---

### 2. shell-gpt (sgpt)

**Source**: [GitHub - TheR1D/shell_gpt](https://github.com/TheR1D/shell_gpt)

**Environment Variables**:
- `OPENAI_API_KEY` - Primary API key (can be env var or in config file)
- `DEFAULT_MODEL` - Specify default model via environment variable
- Config file: `~/.config/shell_gpt/.sgptrc`

**Default Model**:
- Default: `gpt-4o` (can be overridden via `DEFAULT_MODEL` env var)
- Hardcoded in `sgpt/config.py`: `DEFAULT_MODEL = os.getenv("DEFAULT_MODEL", "gpt-4o")`

**Provider Auto-Detection**:
- NO - OpenAI only by default
- Can use other providers via LiteLLM (`USE_LITELLM=true`)
- Supports local models through Ollama when using LiteLLM

**Key Insight**: OpenAI-first approach with optional LiteLLM integration for other providers

---

### 3. mods (Charm Bracelet)

**Source**: [GitHub - charmbracelet/mods](https://github.com/charmbracelet/mods)

**Environment Variables**:
- `OPENAI_API_KEY` - OpenAI authentication
- `COHERE_API_KEY` - Cohere authentication
- `GROQ_API_KEY` - Groq authentication
- `GOOGLE_API_KEY` - Gemini authentication
- `ANTHROPIC_API_KEY` - Anthropic authentication
- `AZURE_OPENAI_KEY` - Azure OpenAI authentication
- `PERPLEXITY_API_KEY` - Perplexity authentication
- Plus many more provider-specific keys

**Default Model**:
- Default: `gpt-4o` (in `config_template.yml`)
- Configured via YAML: `default-model: gpt-4o`
- Each API provider defines multiple models with aliases

**Provider Auto-Detection**:
- Partial - checks for API keys and suggests providers
- Uses `default-api: openai` in config
- Rich configuration file with all providers pre-configured

**Key Insight**: Most comprehensive multi-provider support with extensive pre-configured providers

---

### 4. aichat

**Source**: [GitHub - sigoden/aichat](https://github.com/sigoden/aichat)

**Environment Variables**:
- Supports provider-specific env vars (inferred from Argcfile.sh):
  - `OPENAI_API_KEY`
  - `CLAUDE_API_KEY` (Anthropic)
  - `GEMINI_API_KEY`
  - `COHERE_API_KEY`
  - Plus 20+ other providers
- Can also configure via YAML config file

**Default Model**:
- Default: `openai:gpt-4o` (in `config.example.yaml`)
- Format: `provider:model-name`
- Configured via: `model: openai:gpt-4o`

**Provider Auto-Detection**:
- YES - Auto-detects based on model prefix (e.g., `openai:`, `claude:`)
- Rich configuration with 20+ providers pre-configured
- Can pull model lists from provider APIs

**Key Insight**: Best provider auto-detection with prefix-based model selection

---

## Comparison Table

| Tool | Primary Env Var | Default Model | Provider Auto-Detect | Multi-Provider Support |
|------|----------------|---------------|---------------------|----------------------|
| **llm** | Custom (keys.json) | `gpt-4o-mini` | No (plugin-based) | Via plugins |
| **shell-gpt** | `OPENAI_API_KEY` | `gpt-4o` | No (OpenAI-first) | Via LiteLLM |
| **mods** | Multiple provider keys | `gpt-4o` | Partial | Excellent (native) |
| **aichat** | Multiple provider keys | `openai:gpt-4o` | Yes (prefix-based) | Excellent (native) |

---

## Official CLI Tools

### OpenAI CLI

**Source**: [OpenAI Developer Platform](https://platform.openai.com/docs)

- Official Python SDK uses `OPENAI_API_KEY`
- No dedicated CLI tool with default model
- SDK requires model to be specified in each API call

### Anthropic CLI (Claude Code)

**Source**: [Claude Code Docs](https://docs.anthropic.com/en/docs/claude-code/model-config)

**Environment Variables**:
- `ANTHROPIC_API_KEY` - Primary API key
- `ANTHROPIC_MODEL` - Set default model
- `ANTHROPIC_DEFAULT_HAIKU_MODEL` - Haiku tier default
- `ANTHROPIC_DEFAULT_SONNET_MODEL` - Sonnet tier default
- `ANTHROPIC_DEFAULT_OPUS_MODEL` - Opus tier default

**Default Model**:
- Uses model aliases: `haiku`, `sonnet`, `opus`
- Behavior depends on account type
- Can fallback from Opus to Sonnet for certain users

**Key Insight**: Most sophisticated model tier system with automatic fallbacks

---

## Recommendations for terminal-ai

Based on this research, here are recommendations for handling environment variables and default models:

### 1. Environment Variable Strategy

**Use standard provider-specific env vars**:
- `OPENAI_API_KEY`
- `ANTHROPIC_API_KEY`
- `GOOGLE_API_KEY` (Gemini)
- `GROQ_API_KEY`
- etc.

**Why**: Industry standard, matches user expectations, works with existing tools

### 2. Default Model Strategy

**Option A: Provider-first (like aichat)**
- Format: `provider:model-name`
- Example: `openai:gpt-4o`, `anthropic:claude-sonnet-4`
- Auto-detect provider from prefix
- Single env var: `TERMINAL_AI_MODEL` or `AI_MODEL`

**Option B: Provider + Model separate**
- `TERMINAL_AI_PROVIDER` (default: `openai`)
- `TERMINAL_AI_MODEL` (default: model per provider)
- Falls back based on available API keys

**Option C: Auto-detect from available keys**
- Check which `*_API_KEY` env vars are set
- Use first available with sensible default model
- Priority order: OpenAI > Anthropic > Gemini > Groq

**Recommended**: Option A (provider:model) for clarity and explicitness

### 3. Default Model Per Provider

Suggested defaults when no model specified:

- **OpenAI**: `gpt-4o-mini` (cost-effective, capable)
- **Anthropic**: `claude-sonnet-4` (balanced performance)
- **Gemini**: `gemini-2.0-flash-001` (fast, capable)
- **Groq**: `llama-3.3-70b-versatile` (open source, fast)

### 4. Configuration Priority

1. Command-line flag: `--model provider:model-name`
2. Environment variable: `TERMINAL_AI_MODEL`
3. Config file: `~/.config/terminal-ai/config.yaml`
4. Auto-detect from available API keys
5. Fallback to `openai:gpt-4o-mini`

---

## Evidence Summary

**3+ datapoints per tool**:

1. **llm**: README, source code (`llm/__init__.py`), tests
2. **shell-gpt**: README, source code (`sgpt/config.py`), Docker examples
3. **mods**: README, config template, source code
4. **aichat**: README, config example, Argcfile
5. **Claude Code**: Official docs, environment variable reference

All tools examined from cloned repositories at `/tmp/ai-cli-research/`

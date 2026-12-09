#!/bin/zsh

# https://opencode.ai/es
if [ ! -x "$(command -v opencode)" ]; then
    echo "🔥 OpenCode CLI not installed (npm i -g opencode-ai)"
fi

# https://docs.claude.com/en/docs/claude-code
if [ ! -x "$(command -v claude)" ]; then
    echo "🔥 Claude Code not installed (curl -fsSL https://claude.ai/install.sh | bash)"
else
    alias claude-work='CLAUDE_CONFIG_DIR=~/.claude claude'
    alias claude-personal='CLAUDE_CONFIG_DIR=~/.claude-personal claude'
fi

# https://github.com/features/copilot/cli/
if [ ! -x "$(command -v copilot)" ]; then
    echo "🔥 GitHub Copilot CLI not installed (npm install -g @github/copilot)"
fi

# https://openai.com/es-ES/codex/
if [ ! -x "$(command -v codex)" ]; then
    echo "🔥 OpenAI Codex CLI not installed (npm install -g @openai/codex)"
fi


# https://google-gemini.github.io/gemini-cli/
if [ ! -x "$(command -v gemini)" ]; then
    echo "🔥 Gemini not installed (npm install -g @google/gemini-cli)"
fi

# https://grokcli.io/
if [ ! -x "$(command -v grok)" ]; then
    echo "🔥 Grok not installed (npm install -g @vibe-kit/grok-cli)"
fi

# https://github.com/QwenLM/qwen-code
if [ ! -x "$(command -v qwen)" ]; then
    echo "🔥 Qwen Code not installed (npm install -g @qwen-code/qwen-code@latest)"
fi

# https://github.com/charmbracelet/crush
if [ ! -x "$(command -v crush)" ]; then
    echo "🔥 Crush not installed (npm install -g @charmland/crush)"
fi

export RTK_HOOK_AUDIT=1
#!/bin/zsh

if (( $+commands[claude] )); then
    alias claude-work='CLAUDE_CONFIG_DIR=~/.claude claude'
    alias claude-personal='CLAUDE_CONFIG_DIR=~/.claude-personal claude'
fi

export RTK_HOOK_AUDIT=1

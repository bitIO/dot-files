#!/usr/bin/env bash
# ~/.claude/statusline.sh

input=$(cat)

model=$(jq -r '.model.display_name // .model.id // "?"' <<< "$input")
effort=$(jq -r '.reasoning_effort.level // .reasoning_effort // .effort.level // .effort // empty' <<< "$input")
cost=$(jq -r '.cost.total_cost_usd // .cost.total_cost // empty' <<< "$input")
duration_ms=$(jq -r '.cost.total_duration_ms // empty' <<< "$input")
tokens_in=$(jq -r '.cost.total_input_tokens // .usage.input_tokens // empty' <<< "$input")
tokens_out=$(jq -r '.cost.total_output_tokens // .usage.output_tokens // empty' <<< "$input")
cwd=$(jq -r '.workspace.current_dir // .cwd // "."' <<< "$input")

fmt_tokens() {
  local n=$1
  if [ "$n" -ge 1000000 ]; then printf '%.1fM' "$(bc -l <<< "$n/1000000")"
  elif [ "$n" -ge 1000 ]; then printf '%.1fk' "$(bc -l <<< "$n/1000")"
  else echo "$n"
  fi
}

parts=("🤖 $model")
[ -n "$effort" ] && parts+=("🧠 $effort")
if [ -n "$cost" ]; then
  color=$(awk -v v="$cost" 'BEGIN{if(v>10)print"31";else if(v>8)print"38;5;208";else if(v>5)print"33";else print"32"}')
  parts+=("$(printf '\033[%sm💰 $%.4f\033[0m' "$color" "$cost")")
fi
[ -n "$duration_ms" ] && parts+=("⏱  $((duration_ms/1000))s")
[ -n "$tokens_in" ] && parts+=("⬇ $(fmt_tokens "$tokens_in")")
[ -n "$tokens_out" ] && parts+=("⬆ $(fmt_tokens "$tokens_out")")
parts+=("📁 $(basename "$cwd")")

if branch=$(git -C "$cwd" --no-optional-locks rev-parse --abbrev-ref HEAD 2>/dev/null); then
  git -C "$cwd" --no-optional-locks diff-index --quiet HEAD -- 2>/dev/null || branch="$branch*"
  parts+=("🌿 $branch")
fi

(IFS=' | '; echo "${parts[*]}")
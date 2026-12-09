# Reports missing tools. Runs by itself once a day; run `dotfiles-doctor` any time.
dotfiles-doctor() {
  local -A tools=(
    bat         "brew install bat"
    btop        "brew install btop"
    claude      "curl -fsSL https://claude.ai/install.sh | bash"
    codex       "npm install -g @openai/codex"
    copilot     "npm install -g @github/copilot"
    crush       "npm install -g @charmland/crush"
    direnv      "brew install direnv"
    eza         "brew install eza"
    fastfetch   "brew install fastfetch"
    fnm         "brew install fnm"
    fzf         "brew install fzf"
    gemini      "npm install -g @google/gemini-cli"
    glow        "brew install glow"
    grok        "npm install -g @vibe-kit/grok-cli"
    kondo       "brew install kondo"
    lazydocker  "brew install lazydocker"
    lazygit     "brew install lazygit"
    nvim        "brew install neovim"
    opencode    "npm install -g opencode-ai"
    qwen        "npm install -g @qwen-code/qwen-code@latest"
    zoxide      "brew install zoxide"
  )
  local cmd pkg installed
  for cmd in ${(ko)tools}; do
    (( $+commands[$cmd] )) || echo "🔥 $cmd not installed (${tools[$cmd]})"
  done
  if (( $+commands[npm] )); then
    installed=$(npm list -g --depth=0 -p 2>/dev/null)
    for pkg in http-server npm-check-updates ntl; do
      [[ $installed == *"/node_modules/$pkg"* ]] || echo "🔥 [NPM] $pkg not installed (npm install -g $pkg)"
    done
  else
    echo "🔥 npm not found"
  fi
}

_doctor_stamp=${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles-doctor
if [[ ! -f $_doctor_stamp || $(stat -f %Sm -t %F $_doctor_stamp) != $(date +%F) ]]; then
  mkdir -p ${_doctor_stamp:h} && touch $_doctor_stamp
  dotfiles-doctor
fi
unset _doctor_stamp

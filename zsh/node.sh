# Node versions: switches on cd when a .nvmrc/.node-version is found (also in parent dirs)
(( $+commands[fnm] )) && eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

if [ "$(command -v ntl)" ]; then
  if [ "$(command -v yarn)" ]; then
    export NTL_RUNNER=yarn
  fi
  alias ntl="ntl -A"
fi

if [ "$(command -v ncu)" ]; then
  alias ncu="ncu --interactive --format group"
fi

export COREPACK_ENABLE_AUTO_PIN=0
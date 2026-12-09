#!/bin/zsh
# Sets up a machine from this repo. Safe to re-run: existing real files are moved to *.bak.
set -e
D=${0:A:h}

link() {
  mkdir -p "${2:h}"
  [[ -e $2 && ! -L $2 ]] && mv "$2" "$2.bak" && echo "moved $2 -> $2.bak"
  ln -sfn "$1" "$2"
}

# Homebrew packages
command -v brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
[[ -f $D/Brewfile ]] && brew bundle --file="$D/Brewfile"

# oh-my-zsh and the custom plugins/theme zshrc expects
[[ -d ~/.oh-my-zsh ]] || RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
C=~/.oh-my-zsh/custom
clone() { [[ -d $2 ]] || git clone -q --depth 1 "$1" "$2"; }
clone https://github.com/romkatv/powerlevel10k         $C/themes/powerlevel10k
clone https://github.com/Aloxaf/fzf-tab                 $C/plugins/fzf-tab
clone https://github.com/zsh-users/zsh-autosuggestions  $C/plugins/zsh-autosuggestions
clone https://github.com/zsh-users/zsh-syntax-highlighting $C/plugins/zsh-syntax-highlighting
clone https://github.com/mattmc3/zsh-safe-rm            $C/plugins/zsh-safe-rm

# Config files
link $D/zsh/zshrc               ~/.zshrc
link $D/zsh/p10k.zsh            ~/.p10k.zsh
link $D/git/.gitconfig          ~/.gitconfig
link $D/git/.gitignore_global   ~/.gitignore_global
link $D/ssh/config              ~/.ssh/config
link $D/vim/nvim                ~/.config/nvim
$D/herdr/install.sh

[[ -f ~/.ssh/config.local ]] || { touch ~/.ssh/config.local; chmod 600 ~/.ssh/config.local; echo "created empty ~/.ssh/config.local: add private SSH hosts there"; }
echo "done: open a new terminal"

# My dot-files

You know, everyone has his own ones 😅👴🏼

Live config is symlinked from `$HOME` into this repo:

| Repo | Linked as |
|---|---|
| `zsh/zshrc` | `~/.zshrc` (loads `zsh/zshrc.local` and the rest of `zsh/`) |
| `zsh/p10k.zsh` | `~/.p10k.zsh` |
| `git/.gitconfig`, `git/.gitignore_global` | `~/.gitconfig`, `~/.gitignore_global` |
| `ssh/config` | `~/.ssh/config` |
| `vim/nvim` | `~/.config/nvim` (LazyVim) |
| `herdr/` | `~/.config/herdr*` — run `herdr/install.sh` |

This repo is public. Private bits stay out of it:

- `~/.ssh/config.local`: homelab and work SSH hosts, pulled in by `Include`.
- `~/.zshrc.notrack`: machine-only shell settings.
- `~/.npmrc`: npm tokens.

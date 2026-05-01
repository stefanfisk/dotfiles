# dotfiles

Personal shell config for macOS and Linux.

## What's inside

| File | Purpose |
|------|---------|
| `shell/.zshrc` | Zsh config — history, completions, plugins, fzf |
| `shell/.bashrc` | Bash fallback (Ubuntu VMs without zsh) |
| `shell/.exports` | `$PATH`, tool config, language runtime hooks |
| `shell/.aliases` | Cross-platform aliases, OS-specific variants |
| `shell/.functions` | Shell functions (git shortcuts, `mkcd`, `extract`, etc.) |
| `git/.gitconfig` | Global git config (delta, sane defaults, aliases) |
| `git/.gitignore_global` | Global gitignore (macOS, editors, .env files) |
| `starship/starship.toml` | Starship prompt (git, language version, duration) |
| `install.sh` | Bootstrap script |

## Machine-local overrides

Anything you don't want committed goes in these files (not tracked by the repo):
- `~/.zshrc.local` — extra zsh config for this machine
- `~/.bashrc.local` — extra bash config
- `~/.gitconfig.local` — git identity, signing key

## Fresh machine setup

```bash
git clone https://github.com/stefanfisk/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && ./install.sh
```

## Keeping it up to date

```bash
cd ~/.dotfiles
git pull
./install.sh   # re-runs symlinks + plugin updates, safe to re-run
```

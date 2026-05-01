# CLAUDE.md

Guidelines for working on this dotfiles repo.

## Purpose

This is a personal dotfiles repo for macOS and Linux machines. It manages shell
config, git config, and the prompt. The goal is to be able to clone this repo on
a new machine, run install.sh, and have a basic working shell environment with
sane defaults using minimal manual steps.

## Scope

The dotfiles should just cover basic things like the prompt, common aliases,
default editor, git user, etc.

These dotfiles are NOT intended to create an extensively customized setup.

## Philosophy

**install.sh is for setup, not recovery.** It should do exactly what it says
and nothing else. No automatic backups, no partial installs, no silent
overwrites. If something unexpected is in the way, fail loudly with a clear
message and let the user sort it out manually. A failed install that leaves
the system untouched is always better than a partial install that leaves it
in an unknown state.

**RC files are lenient by design.** Unlike install.sh, the shell RC files
(.zshrc, .bashrc, etc.) use defensive sourcing — every `source` call checks
whether the file exists before loading it. This is intentional. A missing
optional file should never break the user's login shell. However, RC files
should still emit a warning when something expected is missing, as long as
the warning is appropriate to the file's context — for example, warning that
a plugin wasn't found is fine, but warning about a missing .local file is not
since those are deliberately absent on fresh installs.

## Security

This repo is public. Never commit anything sensitive. This includes:

- Credentials, tokens, or API keys of any kind
- SSH private keys or anything from ~/.ssh other than a config template
- GPG key IDs or signing configuration
- Any email address other than contact@stefanfisk.com
- Hostnames that are not your own (e.g. custom hostnames in SSH config)

The author's own machine hostnames are not considered sensitive and may appear
in config files if needed.

All identity and machine-specific config belongs in `.local` files — see
below.

## The .local Pattern

Every config file that touches identity, credentials, or machine-specific
settings must support a `.local` override that is:

- Sourced at the end of the base config
- Not tracked by this repo (covered by .gitignore)
- Documented with a template or comment in the base config

Current examples:
- `~/.zshrc` sources `~/.zshrc.local` if present
- `~/.bashrc` sources `~/.bashrc.local` if present
- `~/.gitconfig` includes `~/.gitconfig.local` (where name/email/signingkey live)

Follow this pattern for every new config file added to the repo. For example,
if `.ssh/config` is added it must end with:

```
Include ~/.ssh/config.local
```

## Adding Files to install.sh

When adding a new file to the repo that needs symlinking, add it to the
`SYMLINKS` array in `install.sh`. The preflight check and install loop are
driven by that array — there is no separate function to update.

## What Not To Do

- Do not add a plugin manager (oh-my-zsh, zinit, etc.) — the three plugins
  in use are stable and rarely updated. install.sh's clone_or_pull is
  sufficient. A plugin manager adds startup overhead and indirection without
  solving a real problem at this scale.
- Do not add package install logic to install.sh without explicit discussion
- Do not add aliases, exports, or functions speculatively — only add things
  that have been asked for.

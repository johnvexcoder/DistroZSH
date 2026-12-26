# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.2.0] - 2026-12-27

Speed and context: DistroZSH now adds about 8 ms before the first prompt
(down from about 60 ms), command-not-found suggestions take about 4 ms instead
of up to 1.5 s, and the prompt shows git branch, virtualenv, SSH host, exit
code, background jobs and slow-command duration only when they apply. Plus a
startup benchmark enforced in CI, and fixes for long-standing prompt and
history issues.

Upgrading from 2.1.0: the layout toggle moved from `Ctrl+P` to
`Ctrl+X Ctrl+P` (set `DISTROZSH_TOGGLE_KEY='^P'` to keep the old key), the
plugins now load just after the first prompt (`DISTROZSH_DEFER_PLUGINS=no`
to opt out), and context segments are on by default (`DISTROZSH_SEGMENTS=""`
to turn them off). Re-run `./install.sh` to get the pre-compiled engine.

### Changed

- Built-in command-not-found suggestions went from 0.8-1.5 s to about 4 ms
  on a ~2,700-command `$PATH` (worst case with thousands of look-alike
  commands: ~17 s to ~8 ms), with identical suggestions. No subshell per
  candidate any more; candidates are narrowed by zsh's own pattern matching
  (same first letter, and an unchanged third of the typo must appear, since
  up to two edits can touch at most two thirds); and the exact Levenshtein
  table is replaced by a bounded "within 1 or 2 edits" check that compares
  whole remaining strings. Suggestions are now sorted.
- `compinit` runs its full permission audit at most once a day (`compinit -C`
  otherwise) and the dump is compiled to `zcompdump.zwc`, removing roughly
  30-40 ms from every shell start. The dump honours `$XDG_CACHE_HOME`.
- History: `HISTSIZE=50000`, `SAVEHIST=20000` (in-memory history must exceed
  the on-disk size for `hist_expire_dups_first` to work), plus
  `extended_history` and `hist_reduce_blanks`.
- The layout toggle moved from `Ctrl+P` to `Ctrl+X Ctrl+P` so emacs-mode
  "previous history line" works again. Configurable with
  `DISTROZSH_TOGGLE_KEY` (`'^P'` restores the old key, `none` disables it).

- zsh-autosuggestions and zsh-syntax-highlighting now load just after the
  first prompt is drawn (`zle -F` on `/dev/null`, no external loader), so
  the prompt no longer waits for them: time to first prompt dropped from
  ~200 ms to ~135 ms in a real terminal. `DISTROZSH_DEFER_PLUGINS=no`
  restores loading before the prompt.
- Less work per keystroke: syntax highlighting uses only the `main` and
  `brackets` highlighters (`pattern` had no patterns), with
  `ZSH_HIGHLIGHT_MAXLENGTH=300`, `ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40` and
  `ZSH_AUTOSUGGEST_MANUAL_REBIND=1`. All can be overridden in `config.zsh`.
- `install.sh` pre-compiles the engine, themes and layouts with `zcompile`
  (~10 ms faster startup). A file edited later is newer than its `.zwc`, so
  zsh falls back to the source automatically.
- `dircolors` output is cached per terminal type in
  `~/.cache/distrozsh/` and regenerated only when `~/.dircolors` or the
  `dircolors` binary changes: DistroZSH no longer starts any external
  program at shell startup. `uninstall.sh` removes the cache.

### Added

- `scripts/bench.zsh` / `make bench`: time from launch to the first prompt in
  real interactive shells on a pseudo-terminal, DistroZSH vs plain zsh, with
  `--max-overhead` to enforce a budget and `--engine` to compare versions.
  Currently ~8 ms over plain zsh (v2.1.0: ~60 ms). A new CI job fails if
  DistroZSH adds more than 60 ms.
- Command-not-found tests: suggestions are checked against an independent
  brute-force Levenshtein reference on 200 random typos, and the worst-case
  scan (3,000 look-alike commands) must finish within 300 ms.
- README: measured Performance section, Credits (zsh, zsh-users plugins,
  Kali's zshrc, distribution trademarks, contributors) and a Ko-fi support
  button; `.github/FUNDING.yml` adds GitHub's Sponsor button.
- Context segments that appear only when they apply, set with
  `DISTROZSH_SEGMENTS` (default `venv git ssh status jobs duration`):
  - `git`: current branch (or short commit id when detached), read from
    `.git/HEAD` with the `read` builtin after a walk up from `$PWD`; works in
    subdirectories, worktrees and submodules. No `git` process per prompt.
    `DISTROZSH_GIT_DIRTY=yes` (off by default) adds `*` for uncommitted
    changes, at the cost of one `git diff` per prompt. That call runs with
    `--no-pager`, `core.fsmonitor=false`, `--no-ext-diff` and
    `--no-textconv`, and is skipped in repositories whose own config
    defines filter drivers or include/includeIf, so entering a cloned or
    unpacked repository cannot make the prompt run commands from it.
  - `venv`: active Python virtualenv; an in-project `.venv` is shown under
    the project's name.
  - `ssh`: `user@host` instead of `user` when logged in over SSH.
  - right prompt: last exit code when non-zero (`× 1`), background job count
    (`bg:2`), and the run time of commands slower than
    `DISTROZSH_DURATION_MIN` seconds (default 3), measured with
    `$EPOCHREALTIME`.
  All four layouts place them; custom layouts opt in with
  `${_distrozsh_seg_venv}` / `${_distrozsh_seg_git}` and
  `DISTROZSH_FMT_VENV` / `DISTROZSH_FMT_GIT` (see the comments in layouts/kali.zsh). Themes may
  set the optional `DISTROZSH_THEME_GIT_COLOR`. Plain glyphs only, no Nerd
  Fonts. Cost: about 0.2 ms per prompt.
- `tests/t-segments.zsh`: git HEAD detection (branch, subdirectory, detached,
  worktree, no repository), duration format, `%` escaping, venv naming, and
  live checks in an interactive shell.
- `tests/t-startup.zsh`: starts a real interactive shell on a pseudo-terminal
  and checks the prompt, deferred and immediate plugin loading, the precmd
  hook, key bindings, the compiled completion dump and the dircolors cache.
  CI now installs both plugins so these checks run there.

### Fixed

- Interactive tests no longer hang on hosts whose `$fpath` has
  group-writable directories (GitHub's Ubuntu runners): compinit's
  "insecure directories" question is answered as a user would, and a test
  that never sees its prompt now prints what the shell showed.
- `make help` listed only the first 3 targets.
- The prompt no longer overwrites a user-defined `precmd()`; DistroZSH now
  registers `_distrozsh_precmd` through `add-zsh-hook`.
- `DISTROZSH_THEME_ROOT_COLOR` is now applied to the username when running as
  root in the `kali`, `oneline` and `compact` layouts (it was defined by every
  theme but never used).

## [2.1.0] - 2026-09-06

Native command-not-found handling and a first-class developer workflow.

### Added

- `zsh/26-command-not-found.zsh` built-in command-not-found fallback with a
  native Levenshtein-distance engine, adjacent-transposition detection, "did
  you mean?" suggestions and per-distribution package-manager install hints.
- `DISTROZSH_COMMAND_NOT_FOUND` (`auto`|`distro`|`builtin`|`off`, default
  `auto`) to choose between the distribution's native handler and the built-in
  fallback.
- `DISTROZSH_COMMAND_CORRECTION` (`yes`|`no`, default `yes`) enabling ZSH's
  interactive spell correction (`setopt correct`).
- Test suite under `tests/` (`tests/run.sh`) covering detection, distro-detect,
  command-not-found, preview matrix and syntax checks.
- `Makefile` with `make check`, `make lint`, `make test`, `make preview`,
  `make screenshots` and `make install`/`uninstall`.
- `.editorconfig` for consistent formatting.
- CI badge in the README; CI now runs the full test suite.

### Changed

- `DISTROZSH_VERSION` bumped to `2.1.0`.
- Release workflow now builds a `distrozsh-<version>/` top-level tarball with a
  SHA256 checksum, and marks pre-release builds.
- CI runs are cancelled when a newer push lands on the same branch/PR
  (concurrency group), and the trigger paths now include `tests/**`.

### Fixed

- Distribution detection tolerates a missing/unreadable `/etc/os-release`
  without printing an error.
- `exec zsh` no longer drops the most recent commands: history is now shared
  (`setopt share_history`), so every command is appended to `HISTFILE`
  immediately instead of only on a clean exit.

## [2.0.0] - 2026-08-04

DistroZSH v2 is a complete generalization of the Fedora-only v1 project
("fedora-zsh") into a cross-distribution ZSH experience.

### Added

- Cross-distribution engine with automatic detection from `/etc/os-release`
  (`ID`, `ID_LIKE`, `NAME`, `PRETTY_NAME`).
- Modular engine architecture under `zsh/` (config, detect, theme, layout,
  prompt, options, history, completion, keybindings, aliases, plugins).
- Per-distribution color themes for all officially supported distributions:
  Fedora, Ubuntu, Linux Mint, Debian, Kali Linux, Arch Linux, Manjaro,
  EndeavourOS, openSUSE, Pop!_OS, elementary OS, Zorin OS, Rocky Linux,
  AlmaLinux, plus community themes and a neutral `generic` fallback.
- Four prompt layouts: `kali` (default), `oneline`, `minimal`, `compact`.
- User configuration via `~/.config/distrozsh/config.zsh` (never overwritten
  on reinstall).
- Theme engine separated from the prompt engine; custom themes can be added
  by dropping a file into `~/.config/distrozsh/themes/`.
- Multi-package-manager installer: `dnf`, `apt`, `pacman`, `zypper`.
- Automatic EPEL repository enablement for RHEL-family distributions.
- Automatic OBS `shells:zsh-users` repository setup for openSUSE.
- Fully reversible uninstaller that restores the previous `~/.zshrc`, the
  previous default shell, and preserves the user `config.zsh`.
- `scripts/distro-detect.sh` standalone detection helper.
- `scripts/preview.sh` prompt preview renderer and `scripts/make-screenshots.sh`
  screenshot pipeline (`scripts/ansi_to_png.py`).
- GitHub-ready project files: README, LICENSE, CONTRIBUTING, CODE_OF_CONDUCT,
  SECURITY, ROADMAP, docs/, screenshots/, .github/ workflows and templates.

### Changed

- Project renamed from "fedora-zsh" to "DistroZSH".
- Tagline: "A lightweight, framework-free, cross-distribution ZSH experience
  inspired by native Linux distributions."
- `~/.zshrc` is now a thin launcher; all logic moved into the engine.
- Prompt identity separator changed to **◉** (never Kali's `㉿`).
- Install state moved to `~/.config/distrozsh/.install-state`.

### Removed

- Fedora-only hardcoded package handling (now distribution-aware).
- Dependency on the v1 single `.zshrc` monolith.

### Fixed

- Plugin loading now scans all distribution-specific install paths
  (`/usr/share/`, `/usr/share/zsh/plugins/`, `/usr/share/zsh/site-contrib/`).
- Truecolor theme rendering in the screenshot pipeline.

## [1.0.0] - 2026-08-01

Version 1: "fedora-zsh" — Kali-style ZSH for Fedora (retired, superseded by
DistroZSH v2).

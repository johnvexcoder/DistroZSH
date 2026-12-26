<p align="center">
  <img src="assets/logo.svg" width="110" alt="DistroZSH logo" />
</p>

<h1 align="center">DistroZSH</h1>

<p align="center">
  <em>A lightweight, framework-free, cross-distribution ZSH experience inspired by native Linux distributions.</em>
</p>

<p align="center">
  The ZSH prompt every Linux distribution <strong>should</strong> have shipped.
</p>

<p align="center">
  <a href="#supported-distributions">Distributions</a> ·
  <a href="#features">Features</a> ·
  <a href="#quick-start">Quick Start</a> ·
  <a href="#configuration">Configuration</a> ·
  <a href="#layouts">Layouts</a> ·
  <a href="#credits">Credits</a> ·
  <a href="#support-distrozsh">Support</a> ·
  <a href="LICENSE">License</a>
</p>

<p align="center">
  <a href="https://github.com/johnvexcoder/DistroZSH/actions/workflows/ci.yml"><img src="https://github.com/johnvexcoder/DistroZSH/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License" />
  <img src="https://img.shields.io/badge/zsh-5.9%2B-brightgreen.svg" alt="ZSH 5.9+" />
  <img src="https://img.shields.io/badge/version-2.2.0-blue.svg" alt="Version" />
  <img src="https://img.shields.io/badge/shellcheck-passing-brightgreen.svg" alt="ShellCheck" />
  <img src="https://img.shields.io/badge/framework-free-brightgreen.svg" alt="Framework Free" />
</p>

---

## Preview

<div align="center">

| | |
|:---:|:---:|
| **Fedora** <br/> <img src="screenshots/fedora-kali.png" width="480" /> | **Ubuntu** <br/> <img src="screenshots/ubuntu-kali.png" width="480" /> |
| **Kali Linux** <br/> <img src="screenshots/kali-kali.png" width="480" /> | **Arch Linux** <br/> <img src="screenshots/arch-kali.png" width="480" /> |
| **Debian** <br/> <img src="screenshots/debian-kali.png" width="480" /> | **openSUSE** <br/> <img src="screenshots/opensuse-kali.png" width="480" /> |
| **Rocky Linux** <br/> <img src="screenshots/rocky-kali.png" width="480" /> | **AlmaLinux** <br/> <img src="screenshots/almalinux-kali.png" width="480" /> |

</div>

The prompt automatically adopts the color of your distribution while keeping one consistent layout. The **◉** separator is DistroZSH's identity — it is *not* Kali's `㉿`.

> All screenshots are generated from the real prompt engine by `scripts/preview.sh`.

---

## Supported Distributions

### Official Support

<div align="center">

| | | | | |
|:---:|:---:|:---:|:---:|:---:|
| <img src="img/official/fedora.jpg" width="72" height="72" alt="Fedora" /> | <img src="img/official/ubuntu.jpg" width="72" height="72" alt="Ubuntu" /> | <img src="img/official/linux-mint.jpg" width="72" height="72" alt="Linux Mint" /> | <img src="img/official/debian.jpg" width="72" height="72" alt="Debian" /> | <img src="img/official/kali.jpg" width="72" height="72" alt="Kali Linux" /> |
| **Fedora** | **Ubuntu** | **Linux Mint** | **Debian** | **Kali Linux** |
| Supported | Supported | Supported | Supported | Supported |
| <img src="img/official/arch.jpg" width="72" height="72" alt="Arch Linux" /> | <img src="img/official/manjaro.jpg" width="72" height="72" alt="Manjaro" /> | <img src="img/official/opensuse.jpg" width="72" height="72" alt="openSUSE" /> | <img src="img/official/pop.jpg" width="72" height="72" alt="Pop!_OS" /> | <img src="img/official/elementary.jpg" width="72" height="72" alt="elementary OS" /> |
| **Arch Linux** | **Manjaro** | **openSUSE** | **Pop!_OS** | **elementary OS** |
| Supported | Supported | Supported | Supported | Supported |
| <img src="img/official/zorin.jpg" width="72" height="72" alt="Zorin OS" /> | <img src="img/official/rocky.jpg" width="72" height="72" alt="Rocky Linux" /> | <img src="img/official/alma.jpg" width="72" height="72" alt="AlmaLinux" /> | | |
| **Zorin OS** | **Rocky Linux** | **AlmaLinux** | | |
| Supported | Supported | Supported | | |

</div>

### Community Support

<div align="center">

| | | | | |
|:---:|:---:|:---:|:---:|:---:|
| <img src="img/community/nobara.jpg" width="72" height="72" alt="Nobara" /> | <img src="img/community/ultramarine.jpg" width="72" height="72" alt="Ultramarine" /> | <img src="img/community/bazzite.jpg" width="72" height="72" alt="Bazzite" /> | <img src="img/community/centos07.jpg" width="72" height="72" alt="CentOS Stream" /> | <img src="img/community/oracle.jpg" width="72" height="72" alt="Oracle Linux" /> |
| **Nobara** | **Ultramarine** | **Bazzite** | **CentOS Stream** | **Oracle Linux** |
| Supported | Supported | Supported | Supported | Supported |
| <img src="img/community/garuda.jpg" width="72" height="72" alt="Garuda Linux" /> | <img src="img/community/cachy.jpg" width="72" height="72" alt="CachyOS" /> | <img src="img/community/artix.jpg" width="72" height="72" alt="Artix Linux" /> | <img src="img/community/mx.jpg" width="72" height="72" alt="MX Linux" /> | <img src="img/community/parrot.jpg" width="72" height="72" alt="Parrot OS" /> |
| **Garuda Linux** | **CachyOS** | **Artix Linux** | **MX Linux** | **Parrot OS** |
| Supported | Supported | Supported | Supported | Supported |
| <img src="img/community/neon.jpg" width="72" height="72" alt="KDE neon" /> | <img src="img/community/vanilla.jpg" width="72" height="72" alt="Vanilla OS" /> | <img src="img/community/peppermint.jpg" width="72" height="72" alt="Peppermint OS" /> | | |
| **KDE neon** | **Vanilla OS** | **Peppermint OS** | | |
| Supported | Supported | Supported | | |

</div>

Unknown distributions automatically fall back to the neutral `generic` theme, and derivatives inherit the closest registered parent theme.

---

## Why DistroZSH?

DistroZSH is not another Oh My Zsh. There is no framework, no plugin manager, no external prompt engine, and no Nerd Font requirement. Everything is implemented in **native ZSH**, and the only plugins loaded are the standalone plugins that Linux distributions already package.

| Feature | DistroZSH | Oh My Zsh | Starship | Powerlevel10k | Prezto | Zinit |
| --- | :-: | :-: | :-: | :-: | :-: | :-: |
| Framework-free | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Native ZSH prompt engine | ✅ | ✅ | ❌ | ❌ | ✅ | ❌ |
| Auto theme per distribution | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Uses distribution plugin packages | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| No Nerd Font requirement | ✅ | ✅ | ❌ | ❌ | ✅ | ✅ |
| Installs via native package manager | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Fully reversible installer | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Built-in command-not-found | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Startup time | **+8 ms** ([measured](#performance)) | slow | slow | fast | slow | slow |

---

## Features

- **Automatic distribution detection** — reads `/etc/os-release` (`ID`, `ID_LIKE`, `NAME`, `PRETTY_NAME`) at load time
- **Per-distribution color themes** — Fedora blue, Ubuntu orange, Debian red, Kali green, Arch blue, openSUSE green, and 15 more
- **Four prompt layouts** — `kali` (default two-line box), `oneline`, `minimal`, `compact`
- **Context that appears only when it matters** — git branch, Python virtualenv, `user@host` over SSH, plus exit code, background jobs and slow-command duration on the right. All computed inside the shell (no `git` call per prompt), about 0.2 ms per prompt
- **User configuration without touching code** — everything in `~/.config/distrozsh/config.zsh`
- **Custom themes** — drop a file in `~/.config/distrozsh/themes/` and you're done
- **Excellent completion** — case-insensitive, colored, menu selection, cached
- **Smart history** — deduplication, ignore-space, verification, full-history alias
- **Good key bindings** — Emacs mode, word jumps, `Ctrl+X Ctrl+P` to toggle layouts
- **Smart command-not-found** — built-in fallback with "did you mean?" typo suggestions (Levenshtein distance + adjacent-transposition detection) and distribution package-manager install hints
- **Interactive typo correction** — optional ZSH spell correction (`CORRECT`), on by default, so `~` becomes `~/`, `git sut` becomes `git stash`, and more
- **Fast startup** — no subprocesses in the prompt, everything built at load time; plugins load just after the first prompt, engine files are pre-compiled
- **Works with any standard monospace font** — Noto Sans Mono, JetBrains Mono, DejaVu Sans Mono, Fira Code

### Not included (by design)

No battery indicator, no clocks, no CPU/RAM graphs, no Docker/Kubernetes widgets, no Powerline, no Nerd Fonts.

## Performance

Measured with `make bench` (real interactive shells on a pseudo-terminal, 25 runs each, median) on Fedora with zsh 5.9, comparing against plain zsh on the same machine:

| | DistroZSH 2.1.0 | DistroZSH 2.2.0 |
| --- | --: | --: |
| Added time before the first prompt | ~60 ms | **~8 ms** |
| Work per prompt (title, git branch, venv, timers) | — | **~0.2–0.4 ms**, no processes started |
| "Did you mean?" for a mistyped command | 0.8–1.5 s | **~4 ms** |
| External programs run at startup | 1 (`dircolors`) | **0** |

How it stays light: no framework, the prompt is built once at load time, the two plugins load right after the first prompt instead of before it, the engine is pre-compiled with `zcompile`, the completion cache is only fully rebuilt once a day, and the git branch is read straight from `.git/HEAD` instead of running `git`.

Check it on your own machine:

```sh
make bench                # time to first prompt vs plain zsh
make bench BUDGET=60      # fail if DistroZSH adds more than 60 ms
```

CI runs the same benchmark on every change and fails if DistroZSH adds more than 60 ms.

---

## Quick Start

### Prerequisites

- `zsh` 5.9+
- One of: `dnf`, `apt`, `pacman`, or `zypper`

### Installation

```sh
git clone https://github.com/johnvexcoder/DistroZSH.git
cd DistroZSH
./install.sh
```

The installer will:

1. Detect your distribution and package manager.
2. Install `zsh`, `zsh-autosuggestions` and `zsh-syntax-highlighting` from your native repositories.
3. Back up any existing `~/.zshrc`.
4. Install the engine to `~/.config/distrozsh/`.
5. Ask whether to make `zsh` your default shell.

```sh
./install.sh --shell      # install and change the default shell (no prompt)
./install.sh --no-shell   # install without changing the default shell
./install.sh --help       # full help
```

Start a new terminal (or run `exec zsh`) when the installer finishes.

> Every installer option: `./install.sh --help`

---

## Configuration

Everything user-facing lives in `~/.config/distrozsh/config.zsh`:

```zsh
DISTROZSH_THEME=auto        # auto, fedora, ubuntu, kali, arch, ... generic, or custom
DISTROZSH_LAYOUT=kali       # kali, oneline, minimal, compact
DISTROZSH_NEWLINE_BEFORE_PROMPT=no
DISTROZSH_SET_TITLE=yes
```

| Setting | Default | Description |
| --- | --- | --- |
| `DISTROZSH_THEME` | `auto` | `auto` detects from the running distribution; any theme name forces it |
| `DISTROZSH_LAYOUT` | `kali` | `kali`, `oneline`, `minimal`, `compact` |
| `DISTROZSH_NEWLINE_BEFORE_PROMPT` | `no` | print a blank line before each prompt |
| `DISTROZSH_SET_TITLE` | `yes` | set the terminal window title to `user@host: dir` |
| `DISTROZSH_HISTFILE` | `~/.zsh_history` | history database location |
| `DISTROZSH_COMMAND_NOT_FOUND` | `auto` | `auto`, `distro`, `builtin`, or `off` — how unknown commands are handled |
| `DISTROZSH_COMMAND_CORRECTION` | `yes` | `yes`/`no` — enable ZSH's interactive spell correction |
| `DISTROZSH_TOGGLE_KEY` | `^X^P` | key (bindkey syntax) that toggles the layout; `'^P'` for the old key, `none` to disable |
| `DISTROZSH_DEFER_PLUGINS` | `yes` | `yes`/`no` — load autosuggestions and syntax highlighting just after the first prompt |
| `DISTROZSH_SEGMENTS` | `venv git ssh status jobs duration` | context segments to show; `""` for none |
| `DISTROZSH_GIT_DIRTY` | `no` | `yes` adds `*` to the branch when there are uncommitted changes (runs a hardened `git diff` on each prompt; skipped in repos whose own config defines filters or includes) |
| `DISTROZSH_DURATION_MIN` | `3` | show a command's run time when it took at least this many seconds |

To write your own theme, start from [`themes/_template.zsh`](themes/_template.zsh); for a layout, copy one from [`layouts/`](layouts/) (each file documents how context segments are placed).

---

## Layouts

<div align="center">

| Layout | Prompt Style |
|:---:|:---|
| **kali** (default) | `┌──(user◉distro)-[~/path]` <br/> `└─$` |
| **oneline** | `user◉distro:~/path$` |
| **compact** | `user@host:~/path$` |
| **minimal** | `~/path$` |

</div>

Toggle between your layout and `oneline` at any time with **Ctrl+X Ctrl+P** (configurable with `DISTROZSH_TOGGLE_KEY`).

---

## Uninstallation

```sh
./uninstall.sh
```

Restores your previous `~/.zshrc`, restores your previous default shell, saves your `config.zsh`, and removes the engine. It **never** uninstalls `zsh` or the plugins.

---

## Customization

### Create your own theme

```sh
cp themes/_template.zsh ~/.config/distrozsh/themes/mine.zsh
# edit the seven colors, then:
echo 'DISTROZSH_THEME=mine' >> ~/.config/distrozsh/config.zsh
```

Themes only define colors — never structure. See `themes/_template.zsh`.

### Create your own layout

Copy a file from `layouts/` into `~/.config/distrozsh/layouts/` and define the `_distrozsh_prompt` function.

---

## Project Layout

```
DistroZSH/
├── .zshrc              # thin launcher (do not edit)
├── init.zsh            # engine bootstrap
├── config.zsh          # user configuration template
├── install.sh          # installer (dnf / apt / pacman / zypper)
├── uninstall.sh        # uninstaller (fully reversible)
├── zsh/                # engine modules (one concern per file)
├── themes/             # per-distribution color palettes
├── layouts/            # prompt structure definitions
├── scripts/            # distro-detect.sh, preview.sh, screenshot tooling
├── tests/              # test suite (tests/run.sh) + os-release fixtures
├── screenshots/        # generated preview matrix (PNG + ANSI)
├── img/                # distribution logos (official + community)
├── Makefile            # make check / lint / test / preview / install
└── .github/            # workflows, issue + PR templates
```

---

## Roadmap

See [ROADMAP.md](ROADMAP.md).

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and our [Code of Conduct](CODE_OF_CONDUCT.md).

## Security

Found a problem? See [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE) © 2026 J0hn Vex Coder

---

## Credits

**Created and maintained by J0hn Vex Coder**
<a href="https://github.com/johnvexcoder"><img src="https://img.shields.io/badge/GitHub-johnvexcoder-181717?logo=github&logoColor=white" alt="GitHub: johnvexcoder" /></a>

DistroZSH stands on the work of these projects:

| | Project | What DistroZSH uses |
| :-: | --- | --- |
| <img src="https://img.shields.io/badge/-Zsh-F15A24?logo=zsh&logoColor=white" alt="Zsh" /> | [The Z shell](https://www.zsh.org/) | the shell itself: completion, line editor, prompt engine |
| <img src="https://img.shields.io/badge/-zsh--users-2F2F2F?logo=github&logoColor=white" alt="zsh-users" /> | [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) | history-based suggestions, loaded from your distribution's package |
| <img src="https://img.shields.io/badge/-zsh--users-2F2F2F?logo=github&logoColor=white" alt="zsh-users" /> | [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) | highlighting as you type, loaded from your distribution's package |
| <img src="https://img.shields.io/badge/-Kali%20Linux-557C94?logo=kalilinux&logoColor=white" alt="Kali Linux" /> | [Kali Linux](https://www.kali.org/) default zshrc | inspiration for the two-line layout, key bindings and completion styles |

Distribution names and logos in [`img/`](img/) are trademarks of their respective projects. They are used only to identify the distributions DistroZSH supports, and do not imply endorsement.

Thanks to everyone who has [contributed](https://github.com/johnvexcoder/DistroZSH/graphs/contributors), reported issues or shared their setup.

## Support DistroZSH

DistroZSH is free and MIT-licensed. If it makes your terminal better and you'd like to support its development, you can buy me a coffee on Ko-fi:

<p align="center">
  <a href="https://ko-fi.com/johnvexcoder"><img src="https://img.shields.io/badge/Ko--fi-Support%20DistroZSH-FF5E5B?style=for-the-badge&logo=kofi&logoColor=white" alt="Support DistroZSH on Ko-fi" /></a>
</p>

Starring the repository and sharing it helps too.

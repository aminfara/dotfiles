My bash and fish setup, shared by Omarchy, macOS and other Linux machines.

bash is the login shell. It sets up the environment, runs scripts and serves desktop apps. When you open a terminal, it replaces itself with fish, which handles the prompt, abbreviations, key bindings and plugins.

## First run

From the root of this repo:

```bash
shell/.local/bin/install-cli-tools   # fish, stow and the other tools

# keep the files that would block stow (skip any you do not have)
mv ~/.bashrc ~/.bashrc.bak
mv ~/.bash_profile ~/.bash_profile.bak

stow shell
```

On macOS, install [Homebrew](https://brew.sh) before the first step, then make bash your login shell:

```bash
chsh -s /bin/bash
```

Open a new terminal. The first one installs the fish plugins, which takes a few seconds and needs access to GitHub. If that fails, fish still works, and you can run `install-fish-plugins` later.

## How it starts

| What starts | Shell |
|---|---|
| Scripts, `bash -c`, desktop apps reading the environment | bash |
| A terminal, a tmux pane, an SSH login | fish |
| `bash` typed in fish | bash |
| `NO_FISH=1`, or `TERM=dumb` | bash |

`exec bash` goes back to fish, because fish is gone by the time bash looks for it. Use `bash`, or `NO_FISH=1 exec bash`.

`.bashrc` loads these in order:

1. Omarchy's `env-bootstrap`, on Omarchy.
2. `~/.config/shell/env.sh`: XDG directories, Homebrew, `PATH`, the ssh agent. Every bash that reads `.bashrc` gets this.
3. Omarchy's `envs`, then `~/.config/shell/interactive.sh`: editor and pager, for terminals only. Omarchy's values win.
4. fish. If bash stays, it loads the rest of Omarchy's bash setup instead.

fish inherits the result, so put exports in the bash files and only interactive things in `~/.config/fish`.

Machine-specific settings go in `~/.config/shell/local.sh`, which is not tracked.

## Omarchy

Omarchy's bash helpers (`tdl`, `compress`, `cx` and others) work in fish. `conf.d/20-omarchy.fish` lists them and runs the bash originals. My own names win where they clash, so `c` is `clear` and `ga` is `git add`.

`omarchy reinstall configs` copies Omarchy's defaults over `~/.bashrc` and, through the symlink, over the files in this repo. Run `git restore shell` afterwards.

## Tools

`install-cli-tools` uses Homebrew when it is installed, and otherwise pacman (Arch) or apt (Debian, Ubuntu). Add `--dry-run` to see the commands first. The package table is at the top of the script.

Debian and Ubuntu do not package every tool. The script lists the ones it could not install. [mise](https://mise.jdx.dev/installing-mise.html) has its own apt repository.

## Tests

`tests/shell-startup.sh` checks the startup behaviour above in a throwaway home directory.

## Cool stuff

### Auto-suggestions and syntax highlighting

Fish ships these out of the box — no plugins needed. Type part of a command and
ghost-text suggestions appear from history. Press `→` or `End` to accept.

### ls alternatives

`ls` is aliased to `eza`. Also try `l`, `ll`, `la` (detailed), `lsi` (icons + dirs first), `lt` (tree).

### cd alternatives

`cd` is backed by [zoxide](https://github.com/ajeetdsouza/zoxide) — it learns
your most-visited directories and jumps there by partial name. `cdi` opens an
interactive picker (`zi`). `..`, `...`, `....` go up multiple directories.
Use `up 3` to go up N levels.

### cat alternatives

`cat` is aliased to `bat` — syntax highlighting, git integration, line numbers.
Use `help <command>` to pipe `--help` output through bat with syntax highlighting.
Press `Ctrl-G` to wrap the current command line in `help` and run it. Press it again on the empty prompt to get the command back.

### man alternatives

Man pages are rendered through `bat` automatically via `MANPAGER`.

### ps / top alternatives

`top` → `btop -p 0` (overview), `psi` → `btop -p 1` (process list).

### grep alternatives

Use `rg` (ripgrep) — faster, smarter, respects `.gitignore` by default.

### fzf integration

Powered by [fzf.fish](https://github.com/PatrickF1/fzf.fish) (requires Ghostty or kitty for Ctrl-Alt-* bindings):

| Key | Action |
|---|---|
| `Ctrl-R` | Search command history |
| `Ctrl-Alt-F` | Search directory (files + dirs) |
| `Ctrl-Alt-L` | Search git log |
| `Ctrl-Alt-S` | Search git status |
| `Ctrl-Alt-P` | Search processes |

> Note: `Ctrl-Alt-*` bindings require a terminal that forwards them (Ghostty ✓, kitty ✓). VSCode and Zed terminals intercept these keys.

### git abbreviations

61 git abbreviations — type the short form and fish expands it inline before
running so history records the full command. Try `gst`, `glo`, `glog`, `gd`, `gp`.

Run `abbr --show | grep git` to see the full list.

Also use `lg` for [lazygit](https://github.com/jesseduffield/lazygit) — a terminal UI for git.

### Starship prompt

Powered by [Starship](https://starship.rs/) — minimal, fast, git-aware, language-aware.
Expands automatically when inside a git repo or a project with language tooling.
This setup uses Starship's defaults and ships no config. Omarchy installs its own, so move it aside there: `mv ~/.config/starship.toml ~/.config/starship.toml.bak`.

### mise integration

[mise](https://mise.jdx.dev/) manages language runtimes (Node, Python, Go, Java, etc.)
and auto-switches versions when you `cd` into a project with a `.mise.toml` or `.tool-versions`.

### Notifications

[done](https://github.com/franciscolourenco/done) sends a desktop notification
when a long-running command finishes. Works on macOS and Linux.

## Useful functions

| Function | Description |
|---|---|
| `n [path]` | Open nvim (`.` if no args) |
| `up [N]` | Go N directories up (default 1) |
| `mkcd <dir>` | `mkdir -p` then `cd` into it |
| `extract <file>` | Extract any archive format |
| `backup <file>` | Copy `file` to `file.bak` |
| `help <cmd>` | Render `--help` output through bat |
| `bruc` | Update Homebrew and everything in the Brewfile |
| `install-cli-tools` | Install the CLI tools (brew, pacman or apt) |
| `install-fish-plugins` | Install or update the fish plugins |
| `setup-macos-keyboard` | Set fast key repeat on macOS |

## Plugins

Managed by [fisher](https://github.com/jorgebucaran/fisher). See `fish_plugins` for the full list. Run `install-fish-plugins` to update them.

| Plugin | Purpose |
|---|---|
| `PatrickF1/fzf.fish` | fzf key bindings |
| `jorgebucaran/autopair.fish@1.0.4` | Auto-close brackets and quotes. Pinned because 2.x needs fish 4.1, and Debian 13 has 4.0 |
| `franciscolourenco/done` | Desktop notifications for long commands |

## Other stuff

See `conf.d/50-abbr.fish` for all aliases and abbreviations.

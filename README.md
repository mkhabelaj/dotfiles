# Personal Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) and [mise](https://mise.jdx.dev/).

## Quick Start

```bash
# 1. OS packages (the only things not installed by mise; python3 >= 3.11)
sudo pacman -S stow fish ghostty fisher             # CachyOS / Arch
# sudo apt install stow fish                        # Ubuntu (+ ghostty, fisher per their docs)

# 2. Install mise
curl https://mise.run | sh

# 3. Clone, then set up
git clone git@github.com:mkhabelaj/dotfiles.git ~/dotfiles && cd ~/dotfiles
./setup
```

`./setup` asks what this machine has: a profile (`laptop`, `work`) or a list of
components, then stows, runs `mise install`, installs the fish prompt, walks
you through `gh auth login` (and `rclone config` for iCloud), clones the vaults
you picked and enables their units. Add `-n` to see the plan first. If a config
is already there (`~/.config/nvim`, say) it stops and tells you; move it aside
(`mv x x.pre-stow`) and run it again. It ends with the few things only you can
do (first launch of `nvn`/`nvo`).

### Keeping it working: `systems`

Components, profiles and every setup step live in [`systems.toml`](systems.toml);
what this machine chose is saved in `~/.config/systems/components`. After setup,
the same script runs from hub:

| | |
|---|---|
| `hub a systems` | is everything chosen stowed, set up, cloned and running? |
| `hub a systems-fix` | set up whatever that says is missing |
| `hub a setup` | pick a profile again (with a preview) |
| hub › systems › components | check, add or remove one (e.g. add `notes-personal`, remove `icloud`) |
| hub › systems › units | status, logs, run now, restart for the units it enabled |

Outside hub it's `~/.config/hub/scripts/systems` (`systems help` lists the
commands). Adding a background job means a systemd user unit in its package and an
`enable` line in `systems.toml`; the checks pick it up from there.

## Stow Packages

| Package | Config |
|---------|--------|
| `nvim` | Neovim |
| `nvim-octo` | Neovim PR-review instance (launch with `nvo`) |
| `nvim-notes` | Neovim writing / Obsidian-vault-aware notes instance (launch with `nvn`) |
| `tmux` | Tmux |
| `herdr` | Herdr terminal workspace manager |
| `ghostty` | Ghostty terminal (GPU, inline images) |
| `fish` | Fish shell (needs `fisher` + the `pure` prompt) |
| `mise` | mise tools shared by every machine |
| `hub` | hub workflow TUI config (binary installed by mise) |
| `visidata` | VisiData CSV/TSV TUI (Tokyo Night Storm theme) |
| `icloud` | **Personal machines**: iCloud Drive mounted on demand at `~/iCloud` (rclone) |
| `niri` | **niri laptop only**: niri config, wlr-which-key menus, its own mise layer, session PATH, `niri-focus-or-launch` |

## What mise Installs

`mise/.config/mise/config.toml` is shared by every machine. Profile-specific
tools are layered on top from `~/.config/mise/conf.d/*.toml`, which only exist
where their package is stowed -- `niri` adds `conf.d/niri.toml` and `icloud` adds
`conf.d/icloud.toml` (rclone), so Ubuntu never sees those tools.

Only `stow`, `fish`, `ghostty` and `claude` come from the OS; the mise config
lists `claude` commented out as `# system package`. tmux comes from mise as a
prebuilt binary.

| Category | Tools |
|----------|-------|
| **Languages** | node, go, rust, uv |
| **Editor & CLI** | neovim, tmux, tree-sitter, ripgrep, fzf, zoxide, jq, gum, lazygit, yazi, usage |
| **Dev Tools** | gh, harper-ls, herdr, sesh, tuicr, hub, black, visidata, zapp |
| **niri layer** | wlr-which-key, codex |

## PR Review (`nvim-octo`)

A standalone Neovim config dedicated to reviewing GitHub PRs with
[octo.nvim](https://github.com/pwntester/octo.nvim), isolated from `nvim` so its
keymaps can be flat. Launched via `NVIM_APPNAME=nvim-octo`.

```bash
nvo            # dashboard (no args); forwards any nvim args otherwise
```

Requires `gh` (authenticated). First launch clones plugins via `vim.pack`; run
`:Themify install` once for colorschemes. Grammar-checks review prose with
`harper-ls` (installed by mise).

**Launchers** (leader = `Space`): `l` PR list · `s` search · `c` checkout ·
`d` diff · `a` all actions · `r{s,r,c,x}` review start/resume/submit/discard.

**In a review** (localleader = `,`): `,ca` comment · `,sa` suggestion ·
`,vs` submit · `,rt` resolve · `]q`/`[q` next/prev file · `]h`/`[h` next/prev hunk.

## Notes / Writing (`nvim-notes`)

A standalone Neovim config optimized for long-form writing, with
[obsidian.nvim](https://github.com/obsidian-nvim/obsidian.nvim) (the
actively-maintained `obsidian-nvim` fork) for wiki-links, daily notes,
backlinks, and note search, isolated from `nvim` so it can stay lean and
prose-tuned. Launched via `NVIM_APPNAME=nvim-notes`.

```bash
nvn            # opens with the notes workspace; forwards any nvim args otherwise
```

Notes live in two separate, git-tracked vault repos — not part of this
dotfiles repo on purpose (personal notes shouldn't end up on a work
machine that also uses these dotfiles):

- **personal** → [`mkhabelaj/vault`](https://github.com/mkhabelaj/vault), cloned at `~/vault`
- **work** → [`mkhabelaj/work-vault`](https://github.com/mkhabelaj/work-vault), cloned at `~/work-vault`

Each is a flat `notes/` pool (organize via backlinks/tags/MOC notes, not
topic folders) + a `daily/` log + `templates/`, with its own README
documenting the philosophy in full. `<leader>nw` switches which vault is
active; a vault not cloned on a given machine is just skipped, no error.

**From the which-key Notes menu (niri, `Mod+Space n`):** quick captures open
in a floating Ghostty; full sessions open as a normal tiled window.

| Key | Does | Window |
|---|---|---|
| `i` | Inbox capture (`nvn-inbox` → `:InboxNew`, same as `<leader>ni`); a fresh window each press | floating |
| `t` | Today's daily note (`nvn-today`); focuses it if already open | floating |
| `[` / `]` | Yesterday's / tomorrow's daily note | floating |
| `o` | Notes dashboard (`nvn`) | tiled |
| `n` / `N` | New note / new note from template | tiled |
| `f` · `/` · `g` | Find note · full-text search · search by tag | tiled |
| `d` · `b` | Open todos · triage the inbox | tiled |
| `s` / `u` | `nvn-sync sync` (commit, `pull --rebase`, push, both vaults) / `nvn-sync files` | floating |

**Auto-sync:** a systemd user timer runs `nvn-sync auto` a minute after login
and every 10 minutes after that, and quitting nvn runs it too when a vault
note was saved: commit, `pull --rebase`, push, through gh's token over HTTPS,
so a passphrase-protected SSH key doesn't block it. If GitHub has a
conflicting edit, the pull is aborted, your work stays committed locally,
auto-sync pauses for that vault, and a desktop notification says so; resolve
it with `git pull --rebase` in the vault, fix, then `nvn-sync sync`. A vault
that keeps failing for an hour (offline, push rejected) also notifies. The
`notes-sync` component enables the timer (`systems add notes-sync`); it sets
its own PATH, so it works without the niri profile, e.g. on WSL with systemd
enabled. Which vaults a machine has is the `notes-personal` / `notes-work`
components:

```bash
journalctl --user -u nvn-sync   # what each run did (or hub › systems › units › logs)
```

Under the hood, `nvn-run [action]` opens nvn straight into `:Notes <action>`
(`new`, `template`, `inbox`, `triage`, `todos`, `find`, `search`, `tags`,
`yesterday`, `tomorrow`), the same functions as the dashboard and `<leader>n*`
keys. Use it from any launcher or terminal. The scripts set `NVIM_APPNAME`
themselves, so launchers don't need to pass any environment. Bare `nvn` in a
terminal still opens the dashboard.

`nvn-sync status` prints one line of Waybar-style JSON (` ●N ↑N ↓N`: unsaved
files / commits to push / commits to pull, nothing when synced) for a status-bar
command widget. It fetches at most every 5 minutes and authenticates HTTPS
remotes through `gh`'s stored token, since a bar has no terminal to prompt in.

Requires `ripgrep` (for search/completion). First launch clones plugins via
`vim.pack` (**must be run interactively** — the install confirmation prompt
can't be answered headlessly); run `:Themify install` once for colorschemes.
Grammar-checks prose with `harper-ls` (installed by mise).

**Notes** (leader = `Space`): `nn`/`nN` new note / from template · `nt`
today's daily note · `n]`/`n[` tomorrow's/yesterday's daily note · `nf`
find/switch note · `ns` search notes · `n#` browse by tag · `nb` backlinks
· `nl` follow link · `nT` insert template into current note · `nw` switch
vault (personal/work) · `no` open in the Obsidian app · `nv` table of
contents · `nr` rename note (updates references) · `np` paste image from
clipboard · `nc` toggle checkbox (normal + visual).

**Visual mode**: `nk` link selection to an existing note (the "create a
backlink" flow) · `nK` link selection to a new note · `nx` extract
selection into its own new note.

**Search**: `sb` fuzzy-search the current buffer's lines · `st` open todos —
a picker of every unchecked `- [ ]` with real content across the active vault
(bare `- [ ]` template scaffold lines are excluded).

**Code/LSP** (`harper-ls` grammar/spell checking): `ca` code action (apply
a suggestion) · `cd` show diagnostic detail.

**Completions** (blink.cmp): wiki-links `[[`, `#tags`, and `[^footnotes` come
from obsidian-ls; a small contextual source adds callout types after `> [!`
(→ `> [!note]`) and date expansions (`/today`/`/tomorrow`/`/yesterday`/`/now`
→ the resolved date). Markdown snippets (`mermaid`, `math`, `fm`, `hr`,
`cfold`, `table`, `code`, `task`, …) live in `snippets/markdown.lua`.

**Other**: `zz`/`zZ` zen mode · `us`/`uw`/`uc` toggle spell/wrap/word-count ·
floating `:` cmdline (noice).

## iCloud Drive (`icloud`, personal machines)

iCloud Drive is mounted at `~/iCloud` by `icloud-mount.service` (rclone). The
whole folder tree is browsable; a file downloads when opened and stays cached
(10G, a week unused), so it reopens offline. New and edited files upload a few
seconds after saving; deletes go to iCloud's Recently Deleted. Changes from the
phone show up within a minute.

One-time setup is the `icloud` component (`systems add icloud`): it stows the
package, runs `rclone config` for you to answer (needs "Access iCloud Data on
the Web" on and Advanced Data Protection off on the Apple ID) and enables the
mount:

```bash
rclone config                       # n -> name: icloud-drive, storage: iclouddrive,
                                    # service: drive, client ID: blank, 2FA from the iPhone
```

Apple's session expires every so often; the mount stops and a notification
says to run `rclone config reconnect icloud-drive:` then
`systemctl --user restart icloud-mount`. Logs: `journalctl --user -u icloud-mount`.

## niri (`niri`, laptop only)

CachyOS + [niri](https://github.com/YaLTeR/niri) + Noctalia shell. The package
tracks `~/.config/niri` (edited mostly through NiriMod, whose saves land
straight in this repo through the stow symlink -- check `git status`),
`~/.config/wlr-which-key`, `~/.config/mise/conf.d/niri.toml`,
`~/.config/environment.d/mise.conf` (puts mise shims on the session PATH;
needs one re-login) and `~/.local/bin/niri-focus-or-launch`.

**Keymap rule:** `Mod` = go there, `Mod+Shift` = take this window there.

| Keys | Does |
|---|---|
| `Mod+H/J/K/L` · `Mod+Shift+H/J/K/L` | focus · move/swap |
| `Mod+1-9`, `U`/`D`, `Tab` · with `Shift` | go to workspace · send window |
| `Mod+M` · `Mod+Shift+M` | other monitor · send window there |
| `Mod+[` / `Mod+]` | push/pull window into the neighbouring column |
| `Mod+Space` · `Mod+Z` | which-key main menu · system menu |
| `Mod+O` · `Mod+/` · `Mod+?` · `Mod+Shift+Space` | overview · app search · cheat sheet · all shortcuts (NiriMod) |

**which-key (`Mod+Space`)**: apps at the top level, then `w` windows, `s`
workspaces, `l` layout, `O` monitors, `p` screenshots, `n` notes (see
Notes above), `h` herdr cheat sheet, `z` system.
`↻` items keep the menu open (e.g. `w l l l`). Menus are plain YAML in
`niri/.config/wlr-which-key/`; commands run through `sh`.

Not tracked: `~/.config/nirimod` (NiriMod's backups/settings) and Noctalia's
config.

## Herdr learn menu (`herdr`)

`herdr/.config/herdr/herdr-learn.py` (which-key `Mod+Space h`) is a searchable list of every herdr key with a
one-line description, so you can find a key by what it does ("sidebar",
"rename", "side by side") instead of by name. It also lists the custom
`CTRL+H/J/K/L` pane-nav keys and shows the tmux equivalent where there is one.

- The action list and default keys come from `herdr --default-config`, then
  `config.toml` overrides them, so it follows herdr updates on its own.
- Descriptions, groups and tmux hints live in `herdr-learn.toml`. An action with
  no entry is still listed, just without a description. After updating herdr,
  run `herdr-learn.py --check` to see what needs one; `--print` dumps the rows.
- Needs `python3` >= 3.11 (for `tomllib`) and `fzf`. Run from a terminal it
  shows fzf in place; launched without one (a menu) it opens its own floating
  Ghostty.

## Stow Usage

```bash
# Install a package
stow nvim

# Remove a package
stow -D nvim

# Reinstall (after config changes)
stow -R nvim

# Dry run (preview changes)
stow -n nvim
```

Each directory mirrors your home directory structure:

```
dotfiles/
├── nvim/.config/nvim/       # → ~/.config/nvim/
├── nvim-octo/.config/nvim-octo/  # → ~/.config/nvim-octo/
├── nvim-notes/.config/nvim-notes/  # → ~/.config/nvim-notes/
├── tmux/.config/tmux/       # → ~/.config/tmux/
├── herdr/.config/herdr/     # → ~/.config/herdr/
├── ghostty/.config/ghostty/ # → ~/.config/ghostty/
├── fish/.config/fish/       # → ~/.config/fish/
├── mise/.config/mise/       # → ~/.config/mise/config.toml (every machine)
├── hub/.config/hub/         # → ~/.config/hub/
├── visidata/.visidatarc     # → ~/.visidatarc
└── niri/                    # niri laptop only
    ├── .config/niri/                  # → ~/.config/niri/
    ├── .config/wlr-which-key/         # → ~/.config/wlr-which-key/
    ├── .config/mise/conf.d/niri.toml  # → mise layer
    ├── .config/environment.d/mise.conf
    └── .local/bin/niri-focus-or-launch
```

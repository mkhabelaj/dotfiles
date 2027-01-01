# Personal Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) and [mise](https://mise.jdx.dev/).

## Quick Start

Any Linux with git and python3 >= 3.11:

```bash
git clone https://github.com/mkhabelaj/dotfiles.git ~/dotfiles && cd ~/dotfiles
./setup
```

`./setup` first checks what it needs from the OS (git, curl, unzip, stow, fish,
a C compiler, mise). Installing OS packages is the only step that differs per
distro, so it doesn't do it: it prints the command for yours (pacman, apt or
dnf; the lines are `[os]` in `systems.toml`), plus `curl https://mise.run | sh`
for mise, and stops. Run those, then `./setup` again. From there everything
comes from mise and fisher, the same on every distro: it asks what this
machine should have and sets it all up. Run `./setup -n` first to see the plan
without changing anything. GUI apps (ghostty, niri) are yours to install from
your distro if a component needs them.

## Setting up and checking a machine: `systems`

Everything a machine can have is listed in [`systems.toml`](systems.toml) as
**components**. You pick components (or a **profile**, a named list of them)
per machine; the `systems` script sets them up and later checks they're still
working. `./setup` is that script, run from the clone before hub exists; once
hub is installed, the same script runs from hub.

### Components

| Component | What it sets up |
|---|---|
| `mise`, `gh-auth`, `tools`, `hub` | **Always included, in this order.** gh from mise, then `gh auth login`, then every mise tool, then hub. hub's repo is private, so mise needs the gh login: the mise config sets `github.credential_command = "gh auth token"`, so any mise command (and hub's shim, installing a newly pulled pin) gets gh's token. To move to a new hub release, run `hub a systems-update` (below) |
| `fish` | fish config, fisher (installs itself if missing), the plugins in `fish_plugins` (pure), and fish as your login shell (`chsh`, asks your password) so new terminals load this config |
| `nvim`, `nvim-octo`, `tmux`, `herdr`, `ghostty`, `visidata` | that package's config |
| `notes` | the `nvn` notes editor (`nvim-notes`); pulled in by the vault components |
| `notes-personal` / `notes-work` | clones `~/vault` / `~/work-vault` and keeps it syncing: brings `notes-sync`, and the check fails if that vault's auto-sync is stuck |
| `notes-sync` | the timer that syncs every vault cloned on this machine; pulled in by the vault components |
| `icloud` | iCloud Drive at `~/iCloud`: walks you through `rclone config`, starts the mount |
| `niri` | niri desktop (laptop only) |

Profiles:

| Profile | For | Has |
|---|---|---|
| `laptop` | the niri laptop | everything |
| `work` | the work machine | shell, editors, tmux, herdr, visidata, work notes (no personal notes, iCloud, ghostty or niri) |
| `desktop` | home/gaming PC (WSL) | fish, nvim, tmux, personal notes |
| `notes` | anywhere you only want your notes | personal notes, synced (plus fish, for `nvn`) |
| `minimal` | a server or a box you ssh into | fish, nvim, tmux |

Picking a component also picks what it needs (`notes-work` brings `notes`,
`notes-sync`, `fish` and `gh-auth`). Profiles are just starting points: add
or remove single components afterwards (systems › components).

### First time on a machine

**New machine:** `./setup` from the clone (Quick Start above).

**A machine you already set up by hand** (like the laptop): nothing needs
installing, but save what it has so later checks know what to expect:

1. `hub a setup`
2. **Profile:** pick `keep: what this machine has now`
3. **preview** prints the plan (should be nothing to do), then **set up** saves it

Until you do that, `systems` guesses from what's on disk. A guess can't tell
"deleted by accident" from "never had it": remove `~/vault` and the guess just
stops expecting it, so nothing gets fixed.

What setup does, in order: checks the OS commands (stops with your distro's
install line if any are missing), stows the packages, then for each component (what
it needs first) runs its one-time steps (`mise install`, the fish prompt, gh and
rclone logins, which you answer in your terminal), clones its repos and enables
its units. **Anything already done is skipped**, so running it again is safe.
If a config is already in the way (`~/.config/nvim`, say) it stops and tells
you; move it aside (`mv x x.pre-stow`) and run it again. The exception is
files a program writes on first run (fish's `config.fish` and `fisher`'s
`fish_plugins`, listed as `move_aside` in `systems.toml`): setup renames those
to `x.pre-stow` itself. It ends with what only you can do (first launch of
`nvn`/`nvo`), and, if the terminal you ran it from isn't fish or it just
installed things, a reminder to open a new terminal (or `exec fish -l`): a
running shell can't pick up a new login shell, PATH or config by itself.

The choice is saved in `~/.config/systems/components` (not in the repo, so each
machine has its own).

### Day to day

| In hub | Does |
|---|---|
| `hub a systems` | **Check.** One line per component: ✓, or ✗ and what's wrong (not stowed, step not done, repo not cloned, unit off or failing, a vault whose sync is stuck). Changes nothing |
| `hub a systems-fix` | **Fix.** Does whatever the check says is missing: stows, runs steps, re-clones a deleted vault, enables or restarts units |
| `hub a systems-update` | **Update.** Bumps every `github:` tool pinned in the mise config (hub) to its latest release, found with gh (mise hides releases under a day old), installs it and upgrades every `"latest"` tool; runs fix, which regenerates the fish completions (hub, mise, sesh) from the new versions; then shows the diff and offers to commit it. Other machines: `git pull`, then `hub a systems-update` (or `systems-fix`). `-n` previews |
| `hub a setup` | Choose again: a profile, or `keep`, each with a **preview** |
| systems › components | Pick one: **check** it, **add** it, **remove** it, or **reinstall** it (remove + add, a clean start) |
| `~/.config/hub/scripts/systems remove all` | Remove everything but the base (asks first; `-n` previews). Not in hub: `clean` covers starting over |
| systems › clean | Remove **everything**, base too, for a fresh `./setup` (asks first; has a preview) |
| systems › units | The units it enabled: status, logs, run now, restart |

**Removing** takes a component off completely, so adding it back starts clean:
it unstows its packages, stops, disables and unlinks its units, and deletes the
folders it downloads or writes (`data` in `systems.toml`: the editors'
`~/.local/share`, `~/.local/state` and `~/.cache` folders, nvn-sync's cache).
It refuses while something you chose still needs it (remove `notes` while
`notes-work` is chosen, say). **Reinstall** does that and adds it straight back,
for when a component is half-broken.

**Clean** does the same for every component and the base: mise's installed
tools and caches, hub's history, the gh login (`gh auth logout`) and the saved
choice. Afterwards `cd ~/dotfiles && ./setup` is a fresh start.

Neither ever touches OS packages, mise's own binary, your vaults (or any
cloned repo), your fish history, or rclone's iCloud login and cache (it can
hold files not uploaded yet). Nothing inside the dotfiles repo is deleted.

Without hub, the script is `~/.config/hub/scripts/systems` (or `./setup` in the
repo): `systems check`, `fix`, `setup [laptop|work|keep]`, `add NAME`,
`remove NAME|all`, `reinstall NAME`, `clean`; add `-n` to any of those that
change things to preview.
`systems help` lists everything.

### Adding something new

Add a component to `systems.toml` (the comment at the top lists the fields:
`stow`, `needs`, `steps`, `clone`, `enable`, `notes`). A background job is a
systemd user unit in its package plus an `enable` line; `check` and `fix` cover
it from then on.

## Stow Packages

| Package | Config |
|---------|--------|
| `nvim` | Neovim |
| `nvim-octo` | Neovim PR-review instance (launch with `nvo`) |
| `nvim-notes` | Neovim writing / Obsidian-vault-aware notes instance (launch with `nvn`) |
| `tmux` | Tmux |
| `herdr` | Herdr terminal workspace manager |
| `ghostty` | Ghostty terminal (GPU, inline images) |
| `fish` | Fish shell; plugins (fisher, pure) listed in `fish_plugins` |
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

Requires `gh` (authenticated). Plugins come from lazy.nvim, like main nvim: the
first launch installs them (pinned in `lazy-lock.json`) before the config runs;
`:Lazy` shows their state. Run `:Themify install` once for colorschemes. Grammar-checks review prose with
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

**Forgot a key?** `<leader>?` opens a "how do I…" cheat sheet in a float
(`nvim-notes/.config/nvim-notes/cheatsheet.md`, plain markdown: trim it and add
to it as you go). Main `nvim` has its own on the same key
(`nvim/.config/nvim/cheatsheet.md`).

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
that keeps failing for an hour (offline, push rejected) also notifies. Which
vaults a machine has is the `notes-personal` / `notes-work` components; each
brings `notes-sync`, which enables the timer. It sets its own PATH, so it works
without the niri profile, e.g. on WSL with systemd enabled.

`nvn-sync check` says whether auto-sync can keep each vault in sync, from local
state only: paused by a conflict, a rebase or merge left unfinished, no upstream
branch, or failing for 20 minutes. Unsaved edits don't count; the next sync takes
them. `hub a systems` runs it for each vault, and `hub a systems-fix` prints how
to fix it (these need you, so it doesn't try).

```bash
nvn-sync check                  # one line per problem, exit 1 if any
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

Requires `ripgrep` (for search/completion). Plugins come from lazy.nvim, like
main nvim: the first launch installs them (pinned in `lazy-lock.json`) before
the config runs, then builds the markdown parsers (tree-sitter + a C compiler,
from setup); `:Lazy` shows their state. Run `:Themify install` once for
colorschemes.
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

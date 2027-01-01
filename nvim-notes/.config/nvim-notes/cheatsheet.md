# Notes cheat sheet

`<leader>` is Space. Close this with `q`. Edit it at
`~/dotfiles/nvim-notes/.config/nvim-notes/cheatsheet.md`.

## Writing a new note

| I want to…                                 | Keys          |
| ------------------------------------------ | ------------- |
| Start a new note (asks for a title)        | `<leader>nn`  |
| Start a new note from a template           | `<leader>nN`  |
| Jot a quick thought into the inbox         | `<leader>ni`  |
| Open today's daily note                    | `<leader>nt`  |
| Yesterday's / tomorrow's daily note        | `<leader>n[` / `<leader>n]` |
| Insert a template into this note           | `<leader>nT`  |

New notes land in `notes/` as `YYYY-MM-DD_title.md`. Inbox jots land in
`inbox/`: sort them into `notes/` later with `<leader>si`.

## Finding a note

| I want to…                                 | Keys              |
| ------------------------------------------ | ----------------- |
| Open a note by name                        | `<leader><space>` |
| Search inside every note                   | `<leader>/`       |
| Find notes with a #tag                     | `<leader>sg`      |
| Jump to any heading in the vault           | `<leader>sh`      |
| Jump to a heading in this note             | `<leader>sv`      |
| What links *to* this note (backlinks)      | `<leader>sk`      |
| All open tasks across the vault            | `<leader>st`      |
| Triage the inbox                           | `<leader>si`      |
| Search lines in this note                  | `<leader>sb`      |
| Switch between open notes                  | `<leader>,`       |
| Switch vault (personal ↔ work)             | `<leader>nw`      |

The status line (bottom right) shows which vault you're in.

## Linking notes

| I want to…                                 | Keys                  |
| ------------------------------------------ | --------------------- |
| Link to another note                       | type `[[` and pick one |
| Add a tag                                  | type `#` and pick one  |
| Follow the link under the cursor           | `<CR>` or `<leader>nl` |
| Turn selected text into a link             | `<leader>nk` (visual) |
| …to a brand-new note                       | `<leader>nK` (visual) |
| Move selected text into its own note       | `<leader>nx` (visual) |
| Rename a note (fixes every link to it)     | `<leader>nr`          |
| Go back after following a link             | `<C-o>` (forward: `<Tab>`) |

## Tasks

| I want to…                                 | Keys / type           |
| ------------------------------------------ | --------------------- |
| New task line                              | type `task`, pick the snippet |
| Tick / untick a task                       | `<CR>` on it, or `<leader>nc` |
| Tick several at once                       | select lines, `<leader>nc` |
| Keep adding tasks                          | `<Enter>` at the end of a task line continues the list |
| See every open task                        | `<leader>st`          |

Lists continue too: `<Enter>` after a `-` line starts another bullet.

## Typing shortcuts

Type these and pick from the menu (`<C-j>`/`<C-k>` to move, `<CR>` to accept,
`<Tab>`/`<S-Tab>` to jump between the blanks in a snippet):

| Type        | You get                          |
| ----------- | -------------------------------- |
| `/today`    | today's date (`YYYY-MM-DD`)      |
| `/now`      | date and time                    |
| `/tomorrow` `/yesterday` | those dates         |
| `> [!`      | a list of callout types (note, tip, warning…) |
| `cfold`     | collapsed callout                |
| `table`     | 2-column table                   |
| `code`      | fenced code block                |
| `mermaid`   | diagram block                    |
| `math`      | math block                       |
| `fm`        | frontmatter                      |
| `link` `img`| markdown link / image            |
| `h1` `h2` `h3` | headings                      |
| `hr`        | horizontal rule                  |

**Images:** copy one, then `<leader>np` to paste it into the note.

## Editing prose

| I want to…                              | Keys       | Example                  |
| --------------------------------------- | ---------- | ------------------------ |
| Wrap a word in `**bold**`               | `saiw?` then `**` ⏎ `**` ⏎ | `word` → `**word**` |
| Wrap a word in `*italic*`               | `saiw*`    | `word` → `*word*`        |
| Wrap a word in quotes                   | `saiw"`    | `word` → `"word"`        |
| Remove surrounding quotes / brackets    | `sd"`      | `"word"` → `word`        |
| Change `"` to `'`                       | `sr"'`     |                          |
| Change text inside quotes               | `ciq`      |                          |
| Change text inside brackets             | `cib`      |                          |
| Change a sentence / paragraph           | `cis` / `cip` |                       |
| Replace a word across the whole vault   | `<leader>sr` |                        |

**Grammar (harper):** underlined text has a suggestion. `<leader>ldl` explains
it, `<leader>la` applies the fix.

## Focus & view

| I want to…                  | Keys          |
| --------------------------- | ------------- |
| Zen mode (distraction-free) | `<leader>zz`  |
| Zoom just this window       | `<leader>zZ`  |
| Toggle spell check          | `<leader>us`  |
| Toggle line wrap            | `<leader>uw`  |
| Word count                  | `<leader>uc`  |
| Change theme                | `<leader>tt`  |
| Open this note in Obsidian  | `<leader>no`  |

## Saving & syncing

| I want to…                  | Keys          |
| --------------------------- | ------------- |
| Save                        | `<leader>ww`  |
| Quit / quit everything      | `<leader>q` / `<leader>wQ` |
| Leave insert mode           | `jj`          |

Vaults sync to GitHub by themselves: when you quit after saving a note,
and every 10 minutes in the background. `nvn-sync files` in a terminal lists
anything that hasn't synced.

## From outside Neovim

| Command              | Opens                           |
| -------------------- | ------------------------------- |
| `nvn-today`          | today's daily note              |
| `nvn-inbox`          | a new inbox jot                 |
| `nvn-run search`     | straight into vault search      |
| `nvn-run todos`      | open tasks (also: `new`, `find`, `tags`, `triage`…) |

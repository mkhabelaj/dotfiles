# Neovim cheat sheet

`<leader>` is Space. Close this with `q`. Edit it with `<leader>fc` → `cheatsheet.md`.
Can't find something here? `<leader>sk` searches every keymap by description.

## Finding things

| I want to…                              | Keys                |
| --------------------------------------- | ------------------- |
| Open a file (smart: recent + project)   | `<leader><space>`   |
| Open a file by name                     | `<leader>ff`        |
| Switch to an open buffer                | `<leader>,`         |
| Reopen a recent file                    | `<leader>fr`        |
| Switch project                          | `<leader>fp`        |
| Search text across the project          | `<leader>/`         |
| Search the word under the cursor        | `<leader>sw`        |
| Search lines in this file               | `<leader>sb`        |
| Search & replace across files           | `<leader>sr`        |
| Go back to the last picker              | `<leader>sR`        |
| Look up a keymap                        | `<leader>sk`        |
| Read Neovim help on a topic             | `<leader>sh`        |
| Browse undo history                     | `<leader>su`        |
| Run a command by name                   | `<leader>sC`        |

**Inside any picker:** `<C-j>`/`<C-k>` move · `<Tab>` multi-select ·
`<C-v>` open in vsplit · `<C-s>` open in split · `<C-q>` send results to quickfix ·
`<a-h>` show hidden · `<a-i>` show gitignored · `<a-p>` toggle preview · `?` help.

## Editing text

**Surround** (mini.surround): `s` + action.

| I want to…                          | Keys       | Example                    |
| ----------------------------------- | ---------- | -------------------------- |
| Wrap a word in quotes               | `saiw"`    | `foo` → `"foo"`            |
| Wrap a selection                    | `sa"` (visual) |                        |
| Remove surrounding quotes/brackets  | `sd"`      | `"foo"` → `foo`            |
| Change `"` to `'`                   | `sr"'`     | `"foo"` → `'foo'`          |
| Wrap in brackets, no spaces         | `saiw)`    | `foo` → `(foo)`            |
| Wrap in brackets, with spaces       | `saiw(`    | `foo` → `( foo )`          |
| Wrap in a function call             | `saiwf`    | prompts for the name       |
| Wrap in an HTML tag                 | `saiwt`    | prompts for the tag        |

**Text objects** (mini.ai): use after `d` `c` `y` `v`. `i` = inside, `a` = around.

| Object          | Meaning                          | Example                          |
| --------------- | -------------------------------- | -------------------------------- |
| `q`             | any quotes                       | `ciq` change inside quotes       |
| `b`             | any bracket `()` `[]` `{}`       | `dab` delete brackets + contents |
| `a`             | function argument                | `daa` delete an argument + comma |
| `f`             | function call                    | `yaf` copy `foo(x, y)`           |
| `t`             | HTML/XML tag                     | `cit` change tag contents        |
| `n` / `l`       | next / last one on the line      | `cinq` change inside next quotes |

**Comments:** `gcc` toggle line · `gc` + motion (e.g. `gcip` paragraph) · `gc` in visual.

**Other:** `jj` leaves insert mode · brackets and quotes auto-close (mini.pairs).

## Code (LSP)

| I want to…                         | Keys           |
| ---------------------------------- | -------------- |
| See docs for the thing under cursor| `K`            |
| Go to definition                   | `gd`           |
| Peek definition without leaving    | `gl`           |
| Find all references                | `gr`           |
| Go to implementation / type        | `gI` / `gy`    |
| Rename everywhere                  | `<leader>lr`   |
| Fix / refactor (code action)       | `<leader>la`   |
| Show the error on this line        | `<leader>ll`   |
| All errors in the project / file   | `<leader>sd` / `<leader>sD` |
| File outline (symbols)             | `<leader>lo`   |
| Format file (or selection)         | `<leader>lwf`  |
| Run the linter now                 | `<leader>wl`   |
| Restart LSP when it's confused     | `<leader>lR`   |
| Pick a Python venv                 | `<leader>lpvs` |

**Completion menu:** `<C-j>`/`<C-k>` move · `<CR>` accept · `<C-e>` hide ·
`<C-Space>` open manually · `<C-f>`/`<C-b>` scroll docs.

## Files (Oil)

Oil shows a directory as a normal buffer. **Edit the text, then `:w` to apply it.**
Rename = edit the name. Delete = delete the line. New file = add a line
(end with `/` for a directory). Move = cut the line and paste it in another folder.

| I want to…                 | Keys                          |
| -------------------------- | ----------------------------- |
| Open Oil here              | `<leader>oo`                  |
| Close Oil                  | `<leader>oc`                  |
| Open file / enter folder   | `<CR>`                        |
| Go up a folder             | `-`                           |
| Jump to the project root   | `_`                           |
| Open in vsplit / split     | `<C-s>` / `<C-h>`             |
| Preview a file             | `<C-p>`                       |
| Show hidden files          | `g.`                          |
| All Oil keys               | `g?`                          |

## Git

| I want to…                           | Keys                 |
| ------------------------------------ | -------------------- |
| Changed files (status)               | `<leader>gs`         |
| Jump to next / previous change       | `]h` / `[h`          |
| Review changed hunks in a picker     | `<leader>gd`         |
| Diff this file vs last commit        | `<leader>gD`         |
| Review all uncommitted changes       | `<leader>gz`         |
| Review this branch vs main           | `<leader>gZ`         |
| Who wrote this line (inline)         | `<leader>gi`         |
| Blame the whole file                 | `<leader>ga`         |
| History of this file / this line     | `<leader>gf` / `<leader>gL` |
| Repo log · branches · stash          | `<leader>gl` · `<leader>gb` · `<leader>gS` |

## Windows & sessions

| I want to…                           | Keys                      |
| ------------------------------------ | ------------------------- |
| Move between splits (and tmux/herdr) | `<C-h>` `<C-j>` `<C-k>` `<C-l>` |
| Split vertically / horizontally      | `<leader>vv` / `<leader>vh` |
| Close a split                        | `<leader>vx`              |
| Maximize / restore a split           | `<leader>vm`              |
| Make splits equal size               | `<leader>ve`              |
| Save file                            | `<leader>ww`              |
| Quit window / quit everything        | `<leader>q` / `<leader>wQ` |
| Restore / save session               | `<leader>wr` / `<leader>ws` |
| Clear search highlight               | `<leader>\`               |

## Lists (quickfix)

Send picker results here with `<C-q>`. In the quickfix window: `>` shows more
context around each result, `<` hides it. Edit lines and `:w` to change the files.

| I want to…                  | Keys                      |
| --------------------------- | ------------------------- |
| Open quickfix / location    | `<leader>sq` / `<leader>sl` |
| Next / previous item        | `]q` / `[q`               |

## TODO comments

| I want to…                     | Keys                        |
| ------------------------------ | --------------------------- |
| Next / previous TODO           | `<leader>Tj` / `<leader>Tk` |
| All TODOs in quickfix          | `<leader>Tq`                |

## Look & feel

| I want to…                 | Keys          |
| -------------------------- | ------------- |
| Change theme               | `<leader>tt`  |
| Preview colorschemes       | `<leader>uC`  |
| Past notifications         | `<leader>n`   |

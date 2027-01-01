# Agent context

This is a **chezmoi source directory** (public repo). Files here render/deploy to `$HOME` on `chezmoi apply`.

- Always edit the source, never the deployed copies in `$HOME`. [Landing changes](#landing-changes) covers where to edit and when to apply.
- Root files without `dot_` prefix deploy to `$HOME` too — repo-only files must be listed in `.chezmoiignore`.
- Every `*.tmpl` must render for both `darwin/arm64` and `linux/amd64` (pre-push hook enforces this).
- Per-tool shell config is its own self-guarding module in `dot_zsh/` (see `fnm.zsh`, `gcloud.zsh`), auto-sourced by `.zshrc`. Guard on the tool's presence (`command -v` or `[[ -d ... ]]`) so it no-ops where absent — don't append tool setup to `dot_zshrc.tmpl`/`dot_zshrc.mac.tmpl`.

## Landing changes

Every change lands through a pull request (PR), and the PR is its record. Work is done when the PR is merged or closed, not when it works on one machine.

1. **Start clean.** Report open PRs and uncommitted or unpushed work before you add more.
2. **Settle open choices first.** Ask about choices that change what the user sees or does. Make the smaller ones yourself and note them in the PR.
3. **Isolate.** Use a new branch in its own git worktree, based on `origin/main`. One purpose per PR.
4. **Verify, then open the PR** before you ask the user to try the change.
5. **Hand over a trial.** Apply only the files that changed: `chezmoi --source <worktree> apply <target>...`. An apply from the main checkout overwrites them until the PR merges.
6. **Merge only when told to.** Liking a change isn't approval to merge it. After approval, squash-merge, update `main`, apply from it, and remove the worktree and branch. If the change is dropped, close the PR and apply `main` to restore the old files.

Keep the PR description short enough to read in a minute:

- **Merge risk:** low, medium or high, and the main reason.
- **Why** and **What changed**, including choices you made.
- **Verification:** what you ran and what happened. Say what you didn't test.
- **Impact:** what else it could affect.
- **Rollback cost:** how to undo it, and what a revert leaves behind.

The worst of verification, impact and rollback cost sets the merge risk. It is always high for secrets, SSH or account access, bootstrap, deleting user data, and changes to this section. Reduce the risk where you can before you open the PR.

Anything a later agent must know goes in this file or `agents/`, in the same PR. Don't rely on agents reading old PRs.

### Write for the public

This repo is public, and so is every pushed branch and PR, including closed ones. Review happens after publication, so check before you push.

- Check the diff, commit messages, PR text and screenshots for secrets, private hostnames or addresses, personal details, and non-public work details. If a change needs one, stop and ask before you push.
- Summarize command output. Don't paste it.
- Explain a change by the problem it solves for any reader. Leave out private conversations, habits and unrelated work.
- Write instructions as commands. Don't name the user.

## Declarative by default, one owner per concern

Everything this repo puts on a machine is declared in a file, so that deleting the declaration and running `chezmoi apply` removes it again. Each concern belongs to the tool built for it, even when a tool already at hand could do it.

| Concern | Owner | Declared in |
| --- | --- | --- |
| Mac apps and CLI packages | Homebrew | `dot_Brewfile.tmpl` |
| Language runtimes and per-user CLI tools | mise (Node: fnm) | `dot_config/mise/config.toml` |
| Third-party agent skills | apm | `dot_apm/apm.yml` |
| Skill source repos | chezmoi externals | `.chezmoiexternal.toml.tmpl` |
| Third-party agent definitions | chezmoi externals | `.chezmoiexternal.toml.tmpl` |
| zsh plugins | antidote | `dot_zsh/dot_zsh_plugins.txt.tmpl` |
| Config files | chezmoi | `dot_*`, with retired targets in `.chezmoiremove` |
| macOS settings | defaults script | `.chezmoiscripts/run_onchange_10-macos-defaults.sh.tmpl` |

A new concern gets a row before its first change. When the only tool that fits can install but can't uninstall, close the gap in this repo's scripts, or list it below.

Known gaps, where deleting a declaration doesn't remove the thing:

- **Homebrew:** `brew bundle` never uninstalls. `brew-audit` reports the drift (see below).
- **mise:** `mise install` only adds. A tool removed from the config stays installed until `mise prune`, which nothing runs yet.
- **fnm:** the default Node is whatever LTS was current at install time. No file declares it.
- **macOS defaults:** deleting a `defaults write` line leaves the old value. Write the value you want back instead.
- **Claude Code off personal:** the native installer has no declared uninstall.

| Rule | Enforced by |
| --- | --- |
| Every `*.tmpl` renders for `darwin/arm64` and `linux/amd64` | `.githooks/pre-push` |
| A target that leaves the source state is listed in `.chezmoiremove`, or ignored in `.chezmoiignore` | `.githooks/check-removals`, run by pre-push |
| Scripts don't install software; the owner's file declares it. Exceptions end with `# imperative-install: <reason>` and need the user's OK | `.githooks/check-installs`, run by pre-push |
| Homebrew drift gets triaged | `brew-audit`, run by hand |
| Each concern goes to its owner in the table above | Judgment |
| An add-only gap is closed or listed above | Judgment |

## Check the tool's official docs first

This repo configures fast-evolving tools whose flags, schemas, and capabilities change faster than any model's training data. **Before writing config for a tool, read its current official docs.** Don't infer capabilities from `--help`, a JSON schema, strings in the binary, or general knowledge — a capability you assumed missing is the usual cause of a contorted workaround. If the docs don't cover it, say so rather than quietly falling back to inference.

| Tool | Docs |
| --- | --- |
| chezmoi | https://www.chezmoi.io/ — [concepts](https://www.chezmoi.io/reference/concepts/), [source state attributes](https://www.chezmoi.io/reference/source-state-attributes/), [templates](https://www.chezmoi.io/reference/templates/), [special files](https://www.chezmoi.io/reference/special-files-and-directories/), [commands](https://www.chezmoi.io/reference/commands/) |
| Homebrew | https://docs.brew.sh/ — [Brewfile](https://docs.brew.sh/Brew-Bundle-and-Brewfile), [manpage](https://docs.brew.sh/Manpage) |
| cmux | its own [agent skills](https://cmux.com/docs/skills) first — the `cmux*` skills installed under `~/.agents/skills` are richer and more current than the web docs; then `cmux docs [settings\|shortcuts\|api\|browser\|agents\|dock\|sidebars]` offline, then https://cmux.com/docs |
| Ghostty | https://ghostty.org/docs |
| AeroSpace | https://nikitabobko.github.io/AeroSpace/guide |
| mise | https://mise.jdx.dev/ |
| antidote | https://getantidote.github.io/ |
| fnm | https://github.com/Schniz/fnm |
| fzf | https://junegunn.github.io/fzf/ — [shell integration](https://github.com/junegunn/fzf#setting-up-shell-integration) |

Any tool not listed: find its official docs and add a row here.

## cmux settings: override the skills' write path

cmux's own skills (`cmux-config`, `cmux-sidebar-builder`) tell you to edit `~/.config/cmux/cmux.json` and to keep a timestamped `.bak` beside it. Both are wrong here: that file is rendered from `dot_config/cmux/cmux.json.tmpl`, so a direct edit dies at the next `chezmoi apply`, and git history is the backup.

- Edit the template, run `chezmoi apply`, then `cmux reload-config` — it reloads cmux and Ghostty config in place, with no restart.
- The template carries Go conditionals and is not valid JSON. Point `cmux config validate` and the skills' `scripts/cmux-settings` helper at the rendered `~/.config/cmux/cmux.json` after apply, never at the template.
- Terminal rendering (font, cursor, theme, opacity) is Ghostty's, not cmux's: `dot_config/ghostty/config` here.
- Anything else cmux writes under `~/.config/cmux/` belongs here as `dot_config/cmux/<name>` — including a `cmux-sidebar-builder` sidebar, which lands in `~/.config/cmux/sidebars/<name>.swift`.
## The Brewfile is install-only: audit before trusting it

`brew bundle` never uninstalls, so a package installed by hand keeps working here and is silently missing from the next machine. `dot_Brewfile.tmpl` is therefore not a record of what is installed — only of what is guaranteed.

- The `auditing-brewfile` skill carries the audit and the triage procedure; its `scripts/brew-audit` lists packages installed on purpose but declared nowhere, plus the reverse drift, and exits non-zero when anything needs a decision.
- There is no ignore list, so a candidate you decline is reported again next run.
- The bundle runs detached (`.chezmoiscripts/run_after_brew-bundle.sh.tmpl`): `chezmoi apply` returns before it finishes, and its output — including a failure with the log — arrives in the terminal later. The stamp at `~/.cache/chezmoi/brew-bundle.sha256` is written only on success and is what gates the next run, so don't convert the script back to `run_onchange_` (chezmoi would mark it done at fork time and never retry a failure).
- **Never run `brew bundle cleanup --force`** to resolve the audit — it uninstalls the entire list rather than codifying it.

Detailed agent docs live in `agents/`:

- **Before creating, moving, or removing any skill (`SKILL.md`), read [`agents/skill-routing.md`](agents/skill-routing.md)** — it defines the layered routing system (repo-local / public / private / team / trial) and where a new skill must live based on its subject and audience. Skills about *this repo's* mechanics live in `skills/` here; everything else lives in a source repo. Never drop skills directly into `~/.claude/skills/`.

`CLAUDE.md` is a symlink to this file — edit here only.

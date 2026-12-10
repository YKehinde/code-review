# code-review

A code review skill that checks a change on three separate axes and reports them side by side:

| Axis | Question |
|---|---|
| Defects | Will it break, leak or run slowly? Includes React, TypeScript and accessibility checks. |
| Standards | Does it follow this repo's documented conventions? |
| Spec | Does it do what the ticket asked, no more and no less? |

The axes are never merged or reranked, so a style nit cannot hide a missed requirement.

## Install

### Claude Code plugin

```
/plugin marketplace add YKehinde/code-review
/plugin install code-review@code-review
```

### Any tool, from a clone

The skill is a plain Agent Skills folder (`SKILL.md` plus `references/`), so one source works across tools.

```sh
git clone https://github.com/YKehinde/code-review.git
cd your-project
/path/to/code-review/install.sh
```

Options:

```sh
./install.sh                    # all tools, into the current directory
./install.sh --target claude    # one of: claude, codex, kiro, all
./install.sh --global           # into your home directory instead
./install.sh --link             # symlink, so edits in the clone apply immediately
./install.sh --dest DIR         # install into DIR instead of the current directory
```

The script never deletes anything. If the destination already exists it skips it and tells you.

| Tool | Project location | Global location |
|---|---|---|
| Claude Code | `.claude/skills/code-review/` | `~/.claude/skills/code-review/` |
| OpenAI Codex | `.agents/skills/code-review/` | check the Codex docs for your version |
| Kiro | `.kiro/skills/code-review/` | `~/.kiro/skills/code-review/` |

Tools without skill support (Cursor, Copilot, Gemini CLI and others) can read `AGENTS.md`, which points at `skills/code-review/SKILL.md`.

If another skill called `code-review` is already installed (for example the 16urls plugin), remove or disable it first, otherwise there will be two.

## Use

Ask in plain language ("review this branch", "review since main"), or invoke it by name:

- Claude Code: `/code-review main PROJ-123`
- Codex: `$code-review main PROJ-123`
- Kiro: `/code-review main PROJ-123`

Both arguments are optional. With none, it reviews the current branch against the default branch, or uncommitted work, or the last commit, and says which it chose.

The spec is found from, in order: what you pass, a ticket key in the branch name or commit messages (fetched with whatever Jira, Linear or `gh` tooling the session has), then spec files under `docs/`, `specs/` or `.scratch/`. If there is none, the Spec axis is skipped and the report says so.

Tools that can start sub-agents run the three axes in parallel with fresh context. Others run them one after another.

## Test it

```sh
./tests/make-fixture.sh            # creates /tmp/review-fixture with seeded problems
cd /tmp/review-fixture && /path/to/install.sh --link --dest .
# start your tool in /tmp/review-fixture and run the skill, then compare with tests/EXPECTED.md
./tests/make-fixture.sh clean      # a clean change that should produce the all-clear line
```

## Layout

```
skills/code-review/
  SKILL.md              process, hard rules, report format
  references/
    briefs.md           the three sub-agent prompts
    defects.md          general, TS/JS, React, accessibility, test and language checks
    smells.md           smell baseline for the Standards axis
  agents/openai.yaml    display metadata for Codex
.claude-plugin/         Claude Code plugin and marketplace manifests
install.sh              copies or links the skill into each tool's skills folder
AGENTS.md               fallback pointer for tools without skill support
tests/                  seeded fixture and expected findings
```

## Licence

MIT. See `LICENSE`.

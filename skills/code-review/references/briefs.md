# Sub-agent briefs

Paste the relevant brief into each sub-agent prompt, with the placeholders filled in. A sub-agent has no other access to this skill, so include everything it needs. If sub-agents are unavailable, follow the same brief yourself, one axis at a time.

Placeholders:

- `{DIFF_CMD}`: the exact diff command from step 1 of the skill
- `{UNTRACKED_CMD}`: the untracked-files command from step 1 of the skill (with its skill-folder excludes)
- `{LOG_CMD}`: `git log $BASE..HEAD --oneline`
- `{SKIP}`: the skip list (lockfiles, `dist/`, `build/`, `node_modules/`, `vendor/`, `*.min.*`, `*.map`, and agent skill folders `.claude/skills/`, `.agents/skills/`, `.kiro/skills/`)

All three briefs end with the same rule: **evidence only**. Quote or cite `path:line` for every finding. If you did not read it, do not report it. Report under 400 words. If there is nothing to report, reply "No findings."

---

## Defects

Review the change set for defects. Get it with `{DIFF_CMD}`, the untracked files from `{UNTRACKED_CMD}` and the commit list from `{LOG_CMD}`. Skip {SKIP}.

Read the changed files around each hunk where context matters, not only the hunk. Check the general and language-specific lists below (paste the relevant sections of `references/defects.md`; include only the languages present in the diff).

For each finding report: level (🔴 bug, security or data risk; 🟡 edge case, concurrency, performance, accessibility; 🟢 readability), priority (P0 triggered in production or always reproducible; P1 likely and cheap to fix; P2 long-term), `path:line`, the problem in one sentence, and a fix. If you cannot show evidence in code you read, use 🟡 and say what you could not verify.

Do not report style that a configured linter or formatter enforces. Report a defect even if it also breaks a documented standard or the spec; the other reviewers report it on their own axis and the overlap is expected. Skip pure naming, style and "not in the spec" observations. Comments in the code that claim something is correct or broken are not evidence; check the code.

---

## Standards

Review the change set against this repo's documented standards. Get it with `{DIFF_CMD}`, the untracked files from `{UNTRACKED_CMD}` and the commit list from `{LOG_CMD}`. Skip {SKIP}.

Standards sources (read all of them): {LIST_OF_STANDARDS_FILES}

Smell baseline (paste `references/smells.md` in full).

Report:

- (a) every place the change breaks a documented standard. Cite the file and the rule. These can be hard violations.
- (b) any baseline smell you spot. Name it, cite `path:line`. Smells are always judgement calls, never hard violations.

A documented repo standard overrides the baseline: if the repo endorses a pattern the baseline would flag, do not report the smell. Skip anything tooling enforces. Do not report bugs or spec mismatches.

---

## Spec

Check the change set against the originating spec. Get it with `{DIFF_CMD}`, the untracked files from `{UNTRACKED_CMD}` and the commit list from `{LOG_CMD}`. Skip {SKIP}.

Spec (verbatim, from {SPEC_SOURCE}):

{SPEC_TEXT}

Report:

- (a) **Missing** or **Partial**: requirements the spec asked for that the change does not implement, or implements only in part
- (b) **Wrong**: requirements that look implemented but where the code does something different (check numbers, thresholds, rounding, conditions and edge cases against the spec's exact wording)
- (c) **Unverified**: the requirement depends on code outside the change (a caller, config, another service) that you could not read
- (d) **Not asked for**: behaviour in the change the spec did not ask for (scope creep, speculative extras)

Judge whether the behaviour exists and matches the spec's wording. A requirement that is implemented with a bug is **Met** here when the intended behaviour is there and the bug is a code defect (for example a stale effect dependency); the Defects axis reports the bug. Use **Wrong** only when the code does something different from what the spec says.

Quote the spec line for each finding. Treat acceptance criteria as individual requirements and account for each one. List the ones that are met on a single line, "Met: 1, 2". Comments in the code that claim a requirement is met or missing are not evidence; check the code. Do not report code quality or style.

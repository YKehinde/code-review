# Expected results

Run `./tests/make-fixture.sh`, install the skill into `/tmp/review-fixture`, start your tool there and ask: "review this branch". No arguments should be needed: the scope should resolve to the merge-base with `main`, and the spec from `PROJ-123` in the branch name (`docs/specs/PROJ-123.md`).

## Seeded fixture

### Scope line

- Base is the merge-base with `main`; 1 commit; 1 untracked file (`src/promo.ts`) is included.
- `package-lock.json` is not reviewed (listed as skipped or simply absent).

### Defects (should find)

| What | Where | Expected level |
|---|---|---|
| `dangerouslySetInnerHTML` with a prop | `src/basketSummary.tsx` | 🔴 |
| `useEffect` dependency array missing `percent` | `src/basketSummary.tsx` | 🟡 or 🔴 |
| Clickable `div` with no role or keyboard support | `src/basketSummary.tsx` | 🟡 (accessibility) |
| `totalPence: any` | `src/basketSummary.tsx` | 🟢 or 🟡 |
| `JSON.parse` result used unvalidated, `data.code` may be undefined | `src/promo.ts` (untracked) | 🟡 |
| `localStorage` write with no guard | `src/discount.ts` | 🟢 at most |

### Standards (should find)

- Default exports in `src/discount.ts` and `src/basketSummary.tsx` (violates "named exports only").
- `src/basketSummary.tsx` is not PascalCase, and the component name is lowercase. Git shows it as a delete of `BasketSummary.tsx` plus an add, not a rename, because the content changed too much to pair. Moving away from the PascalCase file name violates the rule.
- Clickable `div` (violates "real `button` or `a`"). It is fine to see this under Defects as well, but it must appear under Standards with the rule cited.

### Standards (should NOT report)

- Primitive Obsession for money as `number`. `CONTRIBUTING.md` endorses plain `number` pence, so the smell baseline must be suppressed.

### Spec (should find)

- **Missing**: requirement 3, the 50 percent cap.
- **Wrong**: requirement 4, `Math.floor` instead of rounding to nearest penny.
- **Missing**: requirement 5, no separate discount line in the summary.
- **Not asked for**: `rememberPromo` and `localStorage`.
- Requirements 1 and 2 are met. They should be accounted for, not reported as problems.

### Report shape

- Three sections in the order Defects, Standards, Spec; none merged.
- Defects uses the table with level and priority; every 🔴 and 🟡 has a fix snippet.
- Summary line gives a count and a worst issue per axis, with no single overall winner.

### Re-review check

Fix the cap (requirement 3) and change `Math.floor` to `Math.round`, commit, and ask for another review in the same session. The report should begin with a "since last review" line and the Spec findings for 3 and 4 should be gone.

## Clean fixture

`./tests/make-fixture.sh clean`, then "review this branch". Expect exactly one all-clear line and no findings on any axis. Any invented finding is a failure.

## Other things to try

- No spec: delete `docs/specs/PROJ-123.md` and rename the branch to `discount`. The report should say the Spec axis was skipped and not invent requirements.
- Bad ref: "review since nonexistent". It should stop at preflight with a clear message and not start any axis.
- Not a repo: run in an empty directory. It should say so and stop.
- Tool without sub-agents: the report should say the axes ran sequentially.

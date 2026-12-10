# Defect checks

Apply the general list to every change. Apply a language section only when that language appears in the change set.

## General

- **Logic**: wrong boundary conditions, off-by-one, null or undefined not handled, unhandled promise rejections or exceptions, swallowed errors, wrong operator, inverted condition, mutation of shared state.
- **Security**: injection (SQL, command, template), XSS, missing authentication or authorisation checks, secrets or tokens in code or logs, personal data in logs or analytics events, unsafe deserialisation, overly broad CORS, unvalidated input crossing a trust boundary.
- **Performance**: N+1 queries, work inside loops that could be hoisted, unbounded lists or pagination missing, blocking I/O on a hot path, leaks (listeners, timers, subscriptions not cleaned up).
- **Concurrency and async**: race conditions, missing cancellation, stale responses overwriting newer ones, missing `await`.
- **Compatibility**: breaking change to a public API, exported type or shared component prop without a migration path; removing, renaming or changing the export style of an exported component, hook or function. Level: 🟡 when you cannot see a consumer in the repo (say consumers are unverified); 🔴 only when you can see something that breaks. A file that differs from a deleted one only by letter case is a risk on case-insensitive filesystems.

## TypeScript / JavaScript

- `eval`, `new Function`, `dangerouslySetInnerHTML` with non-constant input, `innerHTML` assignment, prototype pollution via unchecked merge or assign, unvalidated `JSON.parse` result used as a typed value.
- Type escape hatches: `any`, `as` casts that assert more than is known, non-null `!` on values that can really be null, `@ts-ignore` without a reason, `as unknown as T`.
- API responses trusted without runtime validation where the data crosses a trust boundary.
- Floating promises, `async` callbacks passed where a sync callback is expected, `forEach` with `await`.
- Secrets or private config exposed to the browser (for Vite, anything prefixed `VITE_` ships to the client).
- `localStorage` or `sessionStorage` access with no guard or `try/catch` (it throws in SSR, private browsing and over quota): 🟢 at most, unless it sits on a critical path.
- Imports that defeat tree-shaking (whole-library or barrel imports of large packages) in client code.

## React

- Hooks: missing or wrong dependency arrays, hooks called conditionally, stale closures in handlers, effects that fire on every render.
- Effects used to derive state that could be computed during render, or to sync props into state.
- Missing cleanup in effects (subscriptions, timers, abort controllers); fetches without cancellation or race handling.
- List `key` that is an index for reorderable data, or not stable.
- New object, array or function created inline and passed to a memoised child or context value, defeating memoisation.
- State updated from stale state without the functional form; state mutated in place.
- Uncontrolled and controlled input mixing.
- Component names that start with a lowercase letter (JSX treats them as DOM tags, so `<basketSummary />` will not render the component). 🟡 unless you can see it used as a JSX tag.
- Error boundaries and loading and empty states missing for new async UI.

## Accessibility (WCAG 2.2 AA)

Report as 🟡 unless it blocks a core task, then 🔴. A core task is what the screen exists for (sign in, pay, submit, navigate). A secondary control is 🟡.

- Interactive behaviour on non-interactive elements (`div` or `span` with `onClick`) with no role, tabindex or keyboard handler. Prefer `button` or `a`.
- Form controls without an accessible name (`label`, `aria-label`, `aria-labelledby`); placeholder used as the only label; errors not associated with their field (`aria-describedby`) or not announced.
- Images without `alt` (or with decorative images not given `alt=""`); icon-only buttons without a name.
- Focus: modals and dialogs that do not trap and restore focus, focus lost after route change or content removal, `outline: none` with no replacement, positive `tabindex`.
- Information conveyed by colour alone; text contrast likely below 4.5:1 (3:1 for large text and UI components) when colours are visible in the diff.
- ARIA misuse: redundant roles, `aria-hidden` on focusable elements, roles without required properties, live regions that are missing for async status messages.
- Heading levels skipped or used for styling; landmarks missing or duplicated; target size under 24 by 24 CSS pixels for new controls.
- Motion that ignores `prefers-reduced-motion`; auto-playing or auto-updating content with no pause.

## Tests (when test files are in the change set)

- Assertions on implementation details instead of behaviour (internal state, class names, call counts where outcomes are available).
- React Testing Library: queries by test id or container selectors where `getByRole` or `getByLabelText` would work; `waitFor` wrapping side effects; `act` warnings suppressed rather than fixed; snapshot tests used instead of assertions.
- Cypress and Playwright: fixed sleeps (`cy.wait(1000)`, `waitForTimeout`), selectors tied to CSS or DOM structure, tests that depend on order or shared state, network not stubbed where flakiness is likely.
- New behaviour in the change with no test, where the repo's standards expect one. Report under Standards, not here, if a standard says so.

## Monorepo and shared libraries

- Deep imports into another package's `src` instead of its public entry point.
- Dependency used but declared in the wrong workspace `package.json`, or version drift between workspaces.
- Change to a shared component's props, behaviour or markup that could break consumers; missing changelog or version bump if the repo requires one.

## Python

- `eval` or `exec` on untrusted input, `pickle` on untrusted data, `subprocess` with `shell=True` and interpolated input, `yaml.load` instead of `yaml.safe_load`, mutable default arguments, bare `except`.

## Go

- Goroutine leaks, `context` not passed or not honoured, `defer` inside loops, ignored errors, data races on shared maps or slices.

## Rust

- `unsafe` blocks without justification, `unwrap()` or `expect()` on production paths, unhandled `Result`.

## PHP

- `unserialize` on untrusted data, unsanitised `include` or `require` paths, legacy `mysql_*`, `extract()` on request data, missing output escaping.

## SQL

- String-built queries instead of parameters, `SELECT *` in application code, `WHERE` or `JOIN` columns with no supporting index, migrations that lock large tables or cannot be rolled back.

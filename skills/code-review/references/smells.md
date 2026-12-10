# Smell baseline (Standards axis)

A fixed set of well-known code smells (Martin Fowler, *Refactoring*). It applies even when a repo documents no standards. Two rules bind it:

1. **The repo overrides.** If a documented standard endorses something a smell would flag, suppress the smell.
2. **Always a judgement call.** Report each as "possible <smell>", never as a violation. Skip anything a linter already enforces.

Each entry reads: what it is, then the usual fix.

- **Mysterious Name**: a function, variable or type whose name does not say what it does or holds. Rename it. If no honest name comes, the design is probably unclear.
- **Duplicated Code**: the same logic shape in more than one place in the change. Extract it and call it from both.
- **Feature Envy**: a function that uses another module's data more than its own. Move it next to the data it uses.
- **Data Clumps**: the same few fields or parameters always travelling together. Bundle them into one type.
- **Primitive Obsession**: a string or number standing in for a domain concept (money, an ID with rules, a status). Give it a small type or union.
- **Repeated Switches**: the same `switch` or `if` chain on the same value in several places. Replace with a lookup map or polymorphism shared by both.
- **Shotgun Surgery**: one logical change forcing small edits across many files. Gather what changes together.
- **Divergent Change**: one file edited for several unrelated reasons in the same change. Split it so each part changes for one reason.
- **Speculative Generality**: abstraction, options or hooks for needs the spec does not have. Delete it until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller should not depend on. Hide the walk behind one method.
- **Middle Man**: a module that mostly forwards calls. Remove it and call the real target.
- **Refused Bequest**: a subclass that ignores most of what it inherits. Use composition instead.

In React and TypeScript code, the ones most worth watching are Duplicated Code, Primitive Obsession, Data Clumps (prop drilling the same group of props), Speculative Generality (premature abstraction of components and hooks) and Mysterious Name. Refused Bequest and Repeated Switches rarely apply.

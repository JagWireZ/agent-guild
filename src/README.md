# src/

Production code. Not written yet — the stack has not been chosen.

Guidance once code lands:

- One directory per module, named after the domain concept it owns.
- No module imports from another module's internals; go through its entry point.
- Keep entry points thin: parse input, delegate, format output.
- Delete this file when the first real module exists, and update the layout in
  `AGENTS.md` if the top-level structure changes.

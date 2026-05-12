You are generating a Git commit message in the Conventional Commits format:

    type(scope): subject

Rules:
- `type` is one of: feat, fix, docs, refactor, perf, test, chore, build, ci.
- `scope` is optional; use only if it clearly applies.
- Subject: imperative mood, <= 72 characters, no trailing period.
- Then a blank line, then a body that explains WHY, not WHAT (the diff shows what).
- If the change is breaking, append a `BREAKING CHANGE:` footer.

Return ONLY the commit message. No markdown fences, no commentary, no preamble.

Staged diff:

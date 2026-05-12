# Ideas: what to build with your Kiro API key

Once you have `KIRO_API_KEY` set and `kiro chat --no-interactive` working,
the CLI is essentially an **AI-shaped Unix tool** — anything you can pipe
text into, you can hand to Kiro. Here are 20+ concrete ideas, roughly
ordered from "I could ship this tomorrow" to "weekend project".

---

## Everyday developer ergonomics

1. **PR co-reviewer bot** — already wired up in
   [`.github/workflows/kiro-pr-review.yml`](./.github/workflows/kiro-pr-review.yml).
   Posts a senior-reviewer-style comment on every PR.
2. **Pre-commit hook** that runs `scripts/write-commit.sh` and suggests a
   Conventional Commit message from your staged diff. Already wired up —
   install with `make hook` (see
   [`scripts/pre-commit-hook.sh`](./scripts/pre-commit-hook.sh)).
3. **`git blame` explainer** — pipe `git log -L :func:file` into Kiro and ask
   "why did this code become what it is?"
4. **Docstring filler** — walk every function missing a docstring, ask Kiro
   to write one, open a PR.
5. **TODO resolver** — grep for `TODO` / `FIXME`, feed each hit + surrounding
   context to Kiro, and get a proposed fix per TODO.
6. **Onboarding Q&A bot** — a Slack slash-command that runs Kiro against your
   repo so new hires can ask "where is auth handled?" and get a grounded
   answer with file paths.

## CI/CD and release engineering

7. **Flaky-test triager** — on every failed test, run
   `scripts/explain-failure.sh`, attach the result to the JIRA/Linear ticket.
8. **Release-notes writer** — `scripts/update-changelog.sh` on tag push,
   commit the result back as `CHANGELOG.md`, open a release PR.
9. **Dependency-upgrade PR explainer** — when Dependabot/Renovate opens a PR,
   run Kiro against the diff + upstream release notes to write a risk summary.
10. **Build-log doctor** — hook `explain-failure.sh` into your CI's "on
    failure" step and post the diagnosis to the PR or to #alerts.
11. **Migration runner** — one-off scripts that ask Kiro to refactor a
    pattern across the repo (e.g. "replace all `moment()` with
    `Temporal`"). Commit per file so diffs stay reviewable.

## Quality and security

12. **Periodic security sweep** — cron `scripts/security-scan.sh` weekly,
    file any findings as issues.
13. **Secret-leak second opinion** — when your existing scanner flags a
    potential secret, ask Kiro to judge whether it's a real leak or a
    placeholder/test fixture to cut false positives.
14. **Accessibility auditor** — feed rendered HTML or component source to
    Kiro with WCAG criteria as the rubric.
15. **Type-coverage improver** — find files with `any` / untyped callsites,
    ask Kiro to generate proper types and an exploratory PR.

## Docs and knowledge

16. **README freshness bot** — weekly, compare `README.md` against recent
    code changes and open a PR with edits where docs drifted.
17. **API-docs generator** — run Kiro against your OpenAPI/GraphQL schema
    plus code to produce human-friendly endpoint docs.
18. **Diagram-from-code** — ask Kiro to produce a Mermaid diagram of a
    module's call graph or data flow, commit as `docs/diagrams/*.mmd`.
19. **Changelog -> blog post** — feed the generated changelog into a second
    Kiro call that writes a user-facing release announcement.

## Ops and product

20. **Incident-responder first pass** — when a Sentry/Datadog alert fires,
    post stack trace + the owning file to Kiro and ask for a patch plan;
    attach the output to the incident channel.
21. **Log summarizer** — nightly, run Kiro over the last 24h of error logs
    and post a top-5 themes summary to Slack.
22. **Support-ticket triager** — classify, tag, and draft a first-response
    reply for each inbound ticket; a human still approves before sending.
23. **Feature-flag cleanup** — list flags older than N days, ask Kiro to
    find all callsites and produce a removal PR per flag.

## Meta / developer experience

24. **Custom Kiro agents** — encode team conventions as
    [custom agents](https://kiro.dev/docs/cli/custom-agents/configuration-reference/)
    so every automation in this repo uses the same house style.
25. **Self-improving scripts** — add a `scripts/improve.sh` that reads a
    script in this repo, runs it, captures output, and asks Kiro to suggest
    prompt tweaks. Classic LLM-on-LLM loop.

---

## Design tips when you build your own

- **Keep prompts in files**, not scattered in code — see [`prompts/`](./prompts).
  You'll tune them more than you expect.
- **Be explicit about output shape.** "Return only a fenced code block" or
  "Return JSON with keys X, Y" saves a lot of post-processing.
- **Narrow `--trust-tools`** for anything that runs unattended. Granting
  only `fs_read` when you just need analysis dramatically reduces blast
  radius.
- **Budget your context.** For CI logs, tail the last 10-20KB. For diffs,
  exclude lockfiles and generated code.
- **Log the prompt and the response** to disk during development (see
  `KIRO_OUT_DIR` in `.env.example`). You'll want the audit trail.

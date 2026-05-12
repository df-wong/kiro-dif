# kiro-dif — How to Use the Kiro AI API Key

A starter repository that shows **how to authenticate with the Kiro AI API key**
(via [Kiro CLI](https://kiro.dev/docs/cli/) headless mode) and turn it into
useful automation: code reviews, test generation, security scans, changelog
writers, CI failure triagers, and more.

Fork it, copy it, or use it as a reference — every example is a short shell
script plus an externalized prompt file. A GitHub Actions workflow shows the
same pattern running in CI.

> Want ideas first? Jump to [**IDEAS.md**](./IDEAS.md) for 25+ ways to put
> your Kiro API key to work.

---

## What is the Kiro API key?

The Kiro CLI normally authenticates via a browser login. In **headless mode**
(Kiro CLI 2.0+) you set a single environment variable, `KIRO_API_KEY`, and
run the CLI programmatically — in CI/CD pipelines, cron jobs, Lambdas, Docker
containers, or anywhere without a browser.

Key facts (from the [official docs](https://kiro.dev/docs/cli/headless/)):

- Auth is a single env var: `KIRO_API_KEY`.
- Add `--no-interactive` to run a single prompt end-to-end and exit.
- Use `--trust-all-tools` **or** `--trust-tools <comma-list>` to pre-approve
  tools (filesystem, shell, MCP). In production prefer the narrower list.
- API keys are created in the Kiro web portal (Account → API keys, or
  Enterprise → Governance → API keys).

> ⚠️ **Security:** `KIRO_API_KEY` is a secret — never commit it. Prefer
> short-lived keys. Prefer `--trust-tools` over `--trust-all-tools` in any
> environment where the prompt or the repo is not fully trusted.

---

## Repo layout

```
.
├── README.md
├── IDEAS.md                         # 25+ automation ideas
├── Makefile                         # friendly wrapper: make review, make commit, ...
├── .env.example                     # template for local secrets
├── .gitignore
├── prompts/                         # prompt templates, tune these freely
│   ├── review-diff.md
│   ├── write-commit.md
│   └── explain-failure.md
├── scripts/
│   ├── _lib.sh                      # shared helpers (kiro_run, kiro_clip, ...)
│   ├── install-kiro.sh              # one-shot installer with PATH discovery
│   ├── ask.sh                       # minimal "hello world" call
│   ├── review-diff.sh               # AI code review of a diff or range
│   ├── generate-tests.sh            # generate unit tests for a file
│   ├── explain-failure.sh           # paste a CI log, get a root-cause + fix
│   ├── write-commit.sh              # Conventional Commit from staged diff
│   ├── update-changelog.sh          # Keep-a-Changelog entry from git history
│   ├── security-scan.sh             # LLM-assisted security pass over a path
│   └── pre-commit-hook.sh           # example prepare-commit-msg Git hook
└── .github/workflows/
    ├── kiro-pr-review.yml           # auto-review every pull request
    └── shellcheck.yml               # lint our own shell scripts
```

---

## Prerequisites

1. **Install Kiro CLI** — either via our helper or the upstream installer:
   ```bash
   ./scripts/install-kiro.sh
   # or: curl -fsSL https://cli.kiro.dev/install.sh | sh
   ```
   Windows users: `irm 'https://cli.kiro.dev/install.ps1' | iex`.
2. **Generate an API key** in the Kiro portal.
3. **Export the key** (or put it in `.env`):
   ```bash
   cp .env.example .env
   $EDITOR .env      # paste your KIRO_API_KEY
   set -a; source .env; set +a
   ```

Verify everything works in one shot:

```bash
make check      # prints "pong" if your key + CLI are configured
```

---

## The one command you need to know

Every script in this repo is a thin wrapper around the same CLI call:

```bash
kiro chat \
  --no-interactive \
  --trust-all-tools \
  "<your prompt here>"
```

- `--no-interactive`: run the prompt once, print output, exit.
- `--trust-all-tools`: let Kiro read/write files and run shell commands
  without prompting. Swap for `--trust-tools fs_read,fs_write` (etc.) to
  scope tool access. [See the permissions docs](https://kiro.dev/docs/cli/chat/permissions/).

Content was rephrased for compliance with licensing restrictions. See the
[headless mode docs](https://kiro.dev/docs/cli/headless/) for the
authoritative reference.

---

## Quick start — Makefile targets

```bash
make help                            # list every target
make check                           # smoke-test your key
make ask Q="Explain this repo"       # one-shot question
make review                          # review staged changes
make review RANGE=origin/main...HEAD # review a branch vs main
make test-gen FILE=src/foo.py        # generate tests for one file
make explain LOG=ci.log              # root-cause a failing log
make commit                          # Conventional Commit from staged diff
make changelog                       # draft a changelog entry
make scan DIR=src/                   # security scan a path
make hook                            # install the prepare-commit-msg hook
```

Or call the scripts directly — they're identical under the hood.

---

## Features you get "for free"

The helpers in `scripts/_lib.sh` add a few things on top of raw `kiro chat`:

- **Automatic `.env` loading** at the repo root.
- **Clear errors** if `KIRO_API_KEY` or the `kiro` binary are missing.
- **`kiro_clip`** — trims giant diffs/logs to a safe size (default 80KB) and
  appends a truncation note, so you never blow past the OS argv limit.
- **`kiro_run_stdin`** — pipes huge prompts through stdin instead of argv.
- **`KIRO_MODEL` support** — set once in `.env`, used by every script.
- **Output collision-safe** — `generate-tests.sh` hashes the source path so
  two files with the same basename don't overwrite each other.
- **Diff noise excluded** — `review-diff.sh` skips lockfiles and minified
  output by default.

---

## Using it in CI (GitHub Actions)

See [`.github/workflows/kiro-pr-review.yml`](./.github/workflows/kiro-pr-review.yml).
It:

1. Checks out the PR with full history.
2. Skips gracefully if the secret isn't set (e.g. on PRs from forks).
3. Installs the Kiro CLI using the same `install-kiro.sh` as local dev.
4. Discovers the install path instead of hardcoding it.
5. Runs `scripts/review-diff.sh origin/<base>...HEAD` in headless mode.
6. Posts the review as a PR comment with `github-script`.
7. Cancels in-flight runs when a new commit lands on the PR (`concurrency`).

Add your key as a GitHub Actions secret:

- Repo → Settings → Secrets and variables → Actions → **New repository secret**
- Name: `KIRO_API_KEY`
- Value: your key

---

## Tuning the prompts

Prompt text lives in [`prompts/*.md`](./prompts) — edit them freely. They
ship with deliberately conservative defaults ("only real problems",
"be terse") that tend to produce higher-signal output than "review this
code".

---

## Ideas for what to build

See [**IDEAS.md**](./IDEAS.md). Highlights:

- **PR co-reviewer** that flags risky changes before a human looks.
- **Flaky-test detective** that re-runs and root-causes failures overnight.
- **Docs bot** that keeps your README in sync with code.
- **Incident responder** that reads a Sentry alert and proposes a patch.
- **Codebase Q&A** for onboarding new engineers.
- **Migration worker** that mass-rewrites imports / API calls across a repo.

---

## License

MIT. Use it, fork it, ship it.

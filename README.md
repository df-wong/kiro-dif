# kiro-dif — How to Use the Kiro AI API Key

A starter repository that shows **how to authenticate with the Kiro AI API key**
(via [Kiro CLI](https://kiro.dev/docs/cli/) headless mode) and turn it into
useful automation: code reviews, test generation, security scans, changelog
writers, CI failure triagers, and more.

This repo is meant to be **forked, copied, or used as a reference** — all
examples are minimal, readable shell scripts and a GitHub Actions workflow.

> Want ideas first? Jump to [**IDEAS.md**](./IDEAS.md) for 20+ ways to put
> your Kiro API key to work.

---

## What is the Kiro API key?

The Kiro CLI normally authenticates via a browser login flow. In **headless
mode** (Kiro CLI 2.0+) you can instead set a single environment variable,
`KIRO_API_KEY`, and run the CLI programmatically — in CI/CD pipelines,
cron jobs, Lambdas, Docker containers, or any environment without a browser.

Key facts (from the [official docs](https://kiro.dev/docs/cli/headless/)):

- Authentication is a single env var: `KIRO_API_KEY`.
- Add `--no-interactive` to run a single prompt end-to-end and exit.
- Use `--trust-all-tools` or `--trust-tools <list>` to pre-approve tools
  (file edits, shell, MCP tools) so the run does not block on prompts.
- API keys are created from the Kiro web portal under your account /
  enterprise governance page.

Security note: treat `KIRO_API_KEY` like any other secret — never commit it,
prefer short-lived keys, and scope your runs by only trusting the tools you
actually need.

---

## Repo layout

```
.
├── README.md               # you are here
├── IDEAS.md                # 20+ automation ideas
├── .env.example            # template for local secrets
├── .gitignore
├── scripts/
│   ├── ask.sh              # minimal "hello world" call
│   ├── review-diff.sh      # AI code review of staged / PR diff
│   ├── generate-tests.sh   # generate unit tests for a file
│   ├── explain-failure.sh  # paste a CI log, get a fix plan
│   ├── write-commit.sh     # generate a Conventional Commit message
│   ├── update-changelog.sh # append a changelog entry from recent commits
│   └── security-scan.sh    # LLM-assisted security pass over a path
└── .github/
    └── workflows/
        └── kiro-pr-review.yml   # auto-review every pull request
```

---

## Prerequisites

1. **Install Kiro CLI** — follow
   [kiro.dev/docs/cli/installation](https://kiro.dev/docs/cli/installation/).
   macOS / Linux:
   ```bash
   curl -fsSL https://cli.kiro.dev/install.sh | sh
   ```
2. **Generate an API key** in the Kiro portal (enterprise governance → API
   keys, or your account settings).
3. **Export the key** in your shell:
   ```bash
   export KIRO_API_KEY="kiro_sk_..."
   ```
   …or copy `.env.example` to `.env` and `source .env`.

Verify:

```bash
kiro --version
kiro chat --no-interactive --trust-all-tools "Say hi in one short sentence."
```

If that prints a response, your key is working.

---

## The one command you need to know

Every example in this repo is a thin wrapper around the same call:

```bash
kiro chat \
  --no-interactive \
  --trust-all-tools \
  "<your prompt here>"
```

- `--no-interactive`: run the prompt once, print output, exit.
- `--trust-all-tools`: let Kiro read/write files and run shell commands
  without asking. Use `--trust-tools fs_read,fs_write` (etc.) in production
  to keep the blast radius small.

Content was rephrased for compliance with licensing restrictions. See the
[official headless mode docs](https://kiro.dev/docs/cli/headless/) for the
authoritative reference.

---

## Quick start — run the examples

```bash
# 1. clone and enter
git clone https://github.com/df-wong/kiro-dif.git
cd kiro-dif

# 2. set your key
cp .env.example .env
$EDITOR .env        # paste your KIRO_API_KEY
set -a; source .env; set +a

# 3. try the hello-world
./scripts/ask.sh "Explain what this repo does in 2 bullet points."

# 4. ask Kiro to review your current staged diff
git add -p
./scripts/review-diff.sh

# 5. generate tests for a file
./scripts/generate-tests.sh path/to/file.py

# 6. turn a failing CI log into a fix plan
./scripts/explain-failure.sh ci.log
```

All scripts are ~20 lines of bash — open them up and tweak the prompts to fit
your team.

---

## Using it in CI (GitHub Actions)

See [`.github/workflows/kiro-pr-review.yml`](./.github/workflows/kiro-pr-review.yml).
It installs the Kiro CLI, authenticates with the `KIRO_API_KEY` repository
secret, runs an AI review against the PR diff, and posts the result as a PR
comment.

Add your key as a GitHub Actions secret:

- Repo → Settings → Secrets and variables → Actions → **New repository secret**
- Name: `KIRO_API_KEY`
- Value: your key

---

## Ideas for what to build

See [**IDEAS.md**](./IDEAS.md) for a long list. Highlights:

- **PR co-reviewer** that flags risky changes before a human looks.
- **Flaky-test detective** that re-runs and root-causes failures overnight.
- **Docs bot** that keeps your README in sync with code.
- **Incident responder** that reads a Sentry alert and proposes a patch.
- **Codebase Q&A chatbot** for onboarding new engineers.
- **Migration worker** that mass-rewrites imports / API calls across a repo.

---

## License

MIT. Use it, fork it, ship it.

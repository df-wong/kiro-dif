.PHONY: help check install-kiro ask review test-gen explain commit changelog scan hook

# A small, friendly wrapper around scripts/*.sh. Run `make help` to see what's
# available. Every target assumes KIRO_API_KEY is set (via .env or exported).

help:
	@echo "Targets:"
	@echo "  make install-kiro        Install the Kiro CLI"
	@echo "  make check               Verify KIRO_API_KEY and the CLI are usable"
	@echo "  make ask Q='...'         One-shot question"
	@echo "  make review              Review staged changes"
	@echo "  make review RANGE=...    Review a custom git range"
	@echo "  make test-gen FILE=path  Generate tests for a source file"
	@echo "  make explain LOG=path    Explain a failing CI/build log"
	@echo "  make commit              Print a Conventional Commit for staged changes"
	@echo "  make changelog           Draft a changelog entry"
	@echo "  make scan DIR=.          Security scan a path"
	@echo "  make hook                Install the prepare-commit-msg Git hook"

install-kiro:
	./scripts/install-kiro.sh

check:
	@./scripts/ask.sh "Reply with a single word: pong"

ask:
	@if [ -z "$(Q)" ]; then echo "Usage: make ask Q='your question'"; exit 1; fi
	@./scripts/ask.sh "$(Q)"

review:
	@./scripts/review-diff.sh $(RANGE)

test-gen:
	@if [ -z "$(FILE)" ]; then echo "Usage: make test-gen FILE=path/to/file"; exit 1; fi
	@./scripts/generate-tests.sh "$(FILE)" $(FRAMEWORK)

explain:
	@if [ -z "$(LOG)" ]; then echo "Usage: make explain LOG=path/to/log"; exit 1; fi
	@./scripts/explain-failure.sh "$(LOG)"

commit:
	@./scripts/write-commit.sh

changelog:
	@./scripts/update-changelog.sh $(RANGE)

scan:
	@./scripts/security-scan.sh $(DIR)

hook:
	@cp scripts/pre-commit-hook.sh .git/hooks/prepare-commit-msg
	@chmod +x .git/hooks/prepare-commit-msg
	@echo "Installed .git/hooks/prepare-commit-msg"

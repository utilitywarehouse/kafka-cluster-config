lint: hooks-pre-commit-run

hooks-install:
	-rm .git/hooks/pre-commit
	(cd .git/hooks/ && ln -s ../../scripts/pre-commit pre-commit)

hooks-uninstall:
	rm -f .git/hooks/pre-commit

hooks-pre-commit-run:
	@GIT_CMD="git diff --name-only --cached --diff-filter=d origin/main" \
	./scripts/pre-commit

generate:
	./scripts/generate_backup_bucket_retention.sh dev
	./scripts/generate_backup_bucket_retention.sh prod

# Generate or refresh provider lock files for every root module under DIR.
# DIR may be a path or a quoted glob, e.g. `make lock 'DIR=dev-*'`.
# `lock` keeps existing pins and adds any missing platform hashes.
# `lock-update` deletes the lock file first and re-resolves within constraints.
PLATFORMS ?= linux_amd64 linux_arm64 darwin_amd64 darwin_arm64
PLATFORM_ARGS := $(foreach p,$(PLATFORMS),-platform=$(p))
DIRS := $(wildcard $(DIR))

lock lock-update:
	@test -n "$(DIR)" || { echo "usage: make $@ DIR=<path or glob>"; exit 1; }
	@test -n "$(DIRS)" || { echo "no such path: $(DIR)"; exit 1; }
	@dirs=$$(for base in $(DIRS); do find "$$base" -name '*.tf' -not -path '*/modules/*' -not -path '*/.terraform/*' -exec dirname {} \; ; done | sort -u); \
	[ -n "$$dirs" ] || { echo "no Terraform root modules under $(DIR)"; exit 1; }; \
	data=$$(mktemp -d) || exit 1; \
	trap 'rm -rf "$$data"' EXIT; \
	for d in $$dirs; do \
		echo "==> $$d"; \
		if [ "$@" = "lock-update" ]; then rm -f "$$d/.terraform.lock.hcl"; fi; \
		(cd "$$d" && TF_DATA_DIR="$$data" terraform get >/dev/null && TF_DATA_DIR="$$data" terraform providers lock -enable-plugin-cache $(PLATFORM_ARGS) $(ARGS)) || exit 1; \
	done

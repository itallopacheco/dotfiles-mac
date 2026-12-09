.PHONY: help install restow unstow check deps lint sync-claude

# Add stow packages here as you create them
PACKAGES = git zsh ghostty tmux claude

DOTFILES_DIR := $(shell pwd)
TARGET := $(HOME)

help: ## Show all available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

deps: ## Check required dependencies (binaries + dirs)
	@ok=true; \
	for cmd in brew stow git make jq zsh tmux glow reattach-to-user-namespace ghostty claude agent-browser gh code; do \
		if command -v $$cmd >/dev/null 2>&1; then \
			printf "  \033[32mOK\033[0m    %s (%s)\n" "$$cmd" "$$(command -v $$cmd)"; \
		else \
			printf "  \033[31mMISS\033[0m  %s\n" "$$cmd"; ok=false; \
		fi; \
	done; \
	for dir in $(HOME)/.oh-my-zsh $(HOME)/.sdkman; do \
		if [ -d "$$dir" ]; then \
			printf "  \033[32mOK\033[0m    %s\n" "$$dir"; \
		else \
			printf "  \033[31mMISS\033[0m  %s\n" "$$dir"; ok=false; \
		fi; \
	done; \
	$$ok && echo "All dependencies found." || (echo "Some dependencies are missing." && false)

install: deps ## First-time setup: stow all packages
	@for pkg in $(PACKAGES); do \
		echo "Stowing $$pkg..."; \
		stow -d $(DOTFILES_DIR) -t $(TARGET) $$pkg; \
	done
	@$(MAKE) sync-claude

sync-claude: ## Merge portable settings.local.json into machine-managed settings.json (hooks merged per event, machine keys win)
	@local=$(HOME)/.claude/settings.local.json; \
	settings=$(HOME)/.claude/settings.json; \
	if [ ! -f "$$local" ]; then echo "No settings.local.json found, skipping."; exit 0; fi; \
	if [ ! -f "$$settings" ]; then echo '{}' > "$$settings"; fi; \
	jq -n 'input as $$s | (input | del(.permissions)) as $$p \
		| ($$p + $$s) \
		| .hooks = reduce (($$p.hooks // {}), ($$s.hooks // {}) | to_entries[]) as $$e \
			({}; .[$$e.key] = ((.[$$e.key] // []) + $$e.value | unique)) \
		| if .hooks == {} then del(.hooks) else . end' "$$settings" "$$local" > "$$settings.tmp" \
		&& mv "$$settings.tmp" "$$settings" \
		&& echo "Claude settings synced."

restow: ## Re-stow all packages (fix conflicts)
	@for pkg in $(PACKAGES); do \
		echo "Restowing $$pkg..."; \
		stow -R -d $(DOTFILES_DIR) -t $(TARGET) $$pkg; \
	done

unstow: ## Remove all symlinks
	@for pkg in $(PACKAGES); do \
		echo "Unstowing $$pkg..."; \
		stow -D -d $(DOTFILES_DIR) -t $(TARGET) $$pkg; \
	done

stow-%: ## Stow a single package (e.g. make stow-zsh)
	stow -d $(DOTFILES_DIR) -t $(TARGET) $*

unstow-%: ## Unstow a single package (e.g. make unstow-zsh)
	stow -D -d $(DOTFILES_DIR) -t $(TARGET) $*

check: ## Verify all symlinks are intact
	@for pkg in $(PACKAGES); do \
		out=$$(stow -n -R -d $(DOTFILES_DIR) -t $(TARGET) $$pkg 2>&1 | grep -v "^WARNING" | grep -v "^$$"); \
		if [ -z "$$out" ]; then \
			printf "  \033[32mOK\033[0m    %s\n" "$$pkg"; \
		else \
			printf "  \033[31mDIRTY\033[0m %s\n" "$$pkg"; \
			echo "$$out" | sed 's/^/        /'; \
		fi; \
	done

lint: ## Catch hardcoded /Users/ paths in tracked files
	@echo "Checking tracked files for hardcoded /Users/ paths..."
	@if git ls-files | grep -vE '^(Makefile|README\.md)$$' \
			| xargs grep -nH "/Users/" 2>/dev/null \
			| grep -v 'github.com' ; then \
		printf "\033[31mFound hardcoded paths. Fix or whitelist them in the lint rule.\033[0m\n"; \
		false; \
	else \
		printf "\033[32mClean.\033[0m No hardcoded paths found.\n"; \
	fi

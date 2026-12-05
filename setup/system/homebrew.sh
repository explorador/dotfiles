#!/bin/bash

# Homebrew installation and package setup

gum_subheader "Homebrew Setup"

# Install Homebrew if not present
if ! command -v brew &> /dev/null; then
    gum_status "info" "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add brew to PATH for Apple Silicon Macs
    if [[ -f "/opt/homebrew/bin/brew" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
fi

# Export HOMEBREW_MACHINE environment variable for Brewfile conditional logic
# (Homebrew only passes HOMEBREW_* prefixed vars to its Ruby environment)
machine_type=$(get_machine_type)
if [ "$machine_type" = "work" ]; then
    export HOMEBREW_MACHINE=work
fi

# Trust third-party taps before brew bundle (Homebrew 4.7+ refuses untrusted taps)
trusted_taps=(
    arl/arl
    dopplerhq/cli
    oven-sh/bun
    raine/workmux
    shopify/shopify
)
for tap in "${trusted_taps[@]}"; do
    brew trust "$tap"
done

# Install all packages from Brewfile using brew bundle
gum_spin "Installing packages from Brewfile..." brew bundle --file="$DOTFILES_ROOT/Brewfile"

# Agent browsers: Playwright MCP's own Chromium and Firefox (WebKit escapes safe-claude's sandbox), matching its bundled Playwright version.
# Installed to ~/Library/Caches/ms-playwright-agent, which safe-claude can't write to (so agents can't tamper
# with binaries an unsandboxed session would run). Skips browsers already installed.
PLAYWRIGHT_CLI="$(brew --prefix playwright-mcp)/libexec/lib/node_modules/@playwright/mcp/node_modules/playwright/cli.js"
if [ -f "$PLAYWRIGHT_CLI" ]; then
    PLAYWRIGHT_BROWSERS_PATH="$HOME/Library/Caches/ms-playwright-agent" \
        gum_spin "Installing agent browsers (Playwright)..." node "$PLAYWRIGHT_CLI" install chromium firefox
fi

gum_status "success" "Homebrew setup complete!"

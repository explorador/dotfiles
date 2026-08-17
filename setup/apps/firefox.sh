#!/bin/bash

# Firefox Developer Edition configuration
# Copies profile styles and sets default config

APP_PATH="/Applications/Firefox Developer Edition.app"

require_app "$APP_PATH" "Firefox Developer Edition" || return 0

init_app_preferences "$APP_PATH" "firefox"

# Copy firefox profile styles and enable legacy userChrome.css/userContent.css
# via user.js — survives Firefox self-updates, unlike modifying the app bundle.
for profile in ~/Library/Application\ Support/Firefox/Profiles/*.dev-edition-default; do
  [ -d "$profile" ] || continue
  cp -R "$CONFIG_DIR/apps/firefox/chrome" "$profile/"
  cp "$CONFIG_DIR/apps/firefox/user.js" "$profile/user.js"
done

wait_for_settings

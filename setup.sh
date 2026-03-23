#!/bin/bash
# NBA Analyst — One-Click Setup
# Installs skills, background monitor, and initializes data directory.
# Requires: Claude Code CLI, macOS

set -e

INSTALL_DIR="$(cd "$(dirname "$0")" && pwd)"
DATA_DIR="$INSTALL_DIR/data"
SKILLS_DIR="$HOME/.claude/skills"
LAUNCHAGENT="$HOME/Library/LaunchAgents/com.nba-analyst.monitor.plist"

echo "=== NBA Analyst Setup ==="
echo "Install path: $INSTALL_DIR"
echo ""

# 1. Detect claude CLI
CLAUDE_BIN=""
for candidate in "$HOME/.local/bin/claude" "/usr/local/bin/claude" "/opt/homebrew/bin/claude"; do
  if [ -x "$candidate" ]; then
    CLAUDE_BIN="$candidate"
    break
  fi
done

if [ -z "$CLAUDE_BIN" ]; then
  echo "❌ Claude CLI not found. Install Claude Code first: https://claude.ai/code"
  exit 1
fi
echo "✅ Claude CLI: $CLAUDE_BIN"

# 2. Create data directory
mkdir -p "$DATA_DIR"
if [ ! -f "$DATA_DIR/bet_log.json" ]; then
  cp "$INSTALL_DIR/templates/bet_log.json" "$DATA_DIR/bet_log.json"
  echo "✅ Created bet_log.json"
else
  echo "⏭  bet_log.json already exists — skipping"
fi

# 3. Copy config
if [ ! -f "$INSTALL_DIR/config.json" ]; then
  cp "$INSTALL_DIR/config.example.json" "$INSTALL_DIR/config.json"
  # Patch paths
  sed -i '' "s|YOUR_USERNAME|$USER|g" "$INSTALL_DIR/config.json"
  sed -i '' "s|INSTALL_PATH|$INSTALL_DIR|g" "$INSTALL_DIR/config.json"
  echo "✅ Created config.json (edit to customize)"
else
  echo "⏭  config.json already exists — skipping"
fi

# 4. Install Claude Code skills
mkdir -p "$SKILLS_DIR"
for skill in analyze bet review status; do
  mkdir -p "$SKILLS_DIR/nba-$skill"
  cp "$INSTALL_DIR/skills/$skill/SKILL.md" "$SKILLS_DIR/nba-$skill/SKILL.md"
done
echo "✅ Installed skills: /nba-analyze, /nba-bet, /nba-review, /nba-status"

# 5. Make monitor script executable
chmod +x "$INSTALL_DIR/scripts/monitor.sh"

# 6. Install LaunchAgent (background monitor)
sed \
  -e "s|INSTALL_PATH|$INSTALL_DIR|g" \
  -e "s|CLAUDE_DIR|$(dirname "$CLAUDE_BIN")|g" \
  -e "s|HOME_PATH|$HOME|g" \
  -e "s|CLAUDE_BIN|$CLAUDE_BIN|g" \
  "$INSTALL_DIR/scripts/launchagent.plist" > "$LAUNCHAGENT"

launchctl unload "$LAUNCHAGENT" 2>/dev/null || true
launchctl load "$LAUNCHAGENT"
echo "✅ LaunchAgent installed and loaded (every 60s background monitor)"

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Available commands in Claude Code:"
echo "  /nba-analyze  — Pre-game analysis (80/20 framework)"
echo "  /nba-bet      — Execute bets with 4-step checklist"
echo "  /nba-review   — Post-game review and P&L"
echo "  /nba-status   — Portfolio and performance summary"
echo ""
echo "Background monitor: active (stop-loss runs even when Claude is closed)"
echo "Logs: $DATA_DIR/monitor.log"
echo ""
echo "⚠️  First time using /nba-bet: click 'Run now' in Scheduled Tasks to authorize Polymarket tools"

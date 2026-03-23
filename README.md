# NBA Analyst — Claude Code Skill Pack

A systematic NBA betting analysis framework for [Polymarket](https://polymarket.com), powered by Claude Code.

Implements an 80/20 pre-game analysis process, barbell betting strategy, automated stop-loss/take-profit monitoring, and post-game review — all as Claude Code skills.

---

## Features

- **`/nba-analyze`** — Pre-game analysis using 80/20 framework (injuries → market edge → strategy selection)
- **`/nba-bet`** — Bet execution with mandatory 4-step checklist (order → log → monitor → review)
- **`/nba-review`** — Post-game review within 2hr, P&L calculation, lessons learned
- **`/nba-status`** — Live positions, cumulative performance, monitor health
- **Background monitor** — macOS LaunchAgent runs stop-loss checks every 60s, even when Claude Code is closed

---

## Requirements

- macOS (LaunchAgent for background monitoring)
- [Claude Code](https://claude.ai/code) installed
- [Sponge MCP](https://sponge.so) configured in Claude Code (for Polymarket trading)

---

## Installation

```bash
git clone https://github.com/YOUR_USERNAME/nba-analyst.git
cd nba-analyst
./setup.sh
```

Setup will:
1. Detect your Claude CLI path
2. Initialize `data/bet_log.json`
3. Install skills to `~/.claude/skills/`
4. Install and load the macOS LaunchAgent for background monitoring

---

## Usage

### Daily Workflow

```
1. Morning    → /nba-analyze     (check today's slate, identify edges)
2. Pre-game   → /nba-bet         (execute chosen strategy)
3. In-game    → [automatic]      (LaunchAgent monitors stop-loss every 60s)
4. Post-game  → /nba-review      (settle P&L, write lessons)
5. Anytime    → /nba-status      (check positions and performance)
```

### First-Time Setup After Install

After running `/nba-bet` for the first time, go to **Scheduled Tasks** in Claude Code and click **"Run now"** to authorize Polymarket MCP tools for background execution.

---

## Strategy Framework

### Barbell Strategy (preferred)

```
Safe leg:  win prob ≥ 75%, edge ≥ +3%  →  75–85% of capital
Risk leg:  win prob ≤ 25%, edge ≥ +3%  →  15–25% of capital

Core constraint: safe_price + risk_price < 1.00
(ensures positive P&L even if only safe leg wins)
```

### Single Safe Leg (fallback)

```
Requires: win prob ≥ 85%, edge ≥ +5%
Use when: no valid barbell combination exists
```

### Risk Management

| Mechanism | Threshold | Action |
|-----------|-----------|--------|
| Stop-loss | Price ≤ entry × 50% | Sell all shares immediately |
| Take-profit (risk leg) | Price ≥ entry × 2x | Sell half shares |
| Rejection | Edge < 3% | Do not bet |
| Rejection | Key injury unconfirmed within 2hr | Do not bet |

---

## File Structure

```
nba-analyst/
├── setup.sh                 # One-click installer
├── config.json              # Your configuration (git-ignored)
├── config.example.json      # Configuration template
├── data/                    # Your data (git-ignored)
│   ├── bet_log.json         # All bets with P&L history
│   └── monitor.log          # Background monitor log
├── skills/
│   ├── analyze/SKILL.md     # /nba-analyze
│   ├── bet/SKILL.md         # /nba-bet
│   ├── review/SKILL.md      # /nba-review
│   └── status/SKILL.md      # /nba-status
├── scripts/
│   ├── monitor.sh           # Background stop-loss script
│   └── launchagent.plist    # macOS LaunchAgent template
└── templates/
    └── bet_log.json         # Empty bet log schema
```

---

## Performance Tracking

All bets are logged to `data/bet_log.json` with full details:

```json
{
  "date": "2026-03-21",
  "strategy": "barbell",
  "legs": [
    {
      "matchup": "Warriors vs. Hawks",
      "team": "Hawks",
      "role": "safe",
      "token_id": "...",
      "shares": 10,
      "price": 0.795,
      "cost": 7.95,
      "status": "settled",
      "result": "win",
      "payout": 10.00
    }
  ],
  "total_cost": 9.00,
  "total_pnl": 7.00
}
```

---

## Background Monitor

The LaunchAgent runs `scripts/monitor.sh` every 60 seconds via the Claude CLI (`-p` non-interactive mode). It:

1. Checks if any positions are `pending` — exits silently if none
2. Queries Polymarket for current prices
3. Executes stop-loss or take-profit if thresholds are hit
4. Logs triggered events only (silent on normal state)

**Restart after reboot:**
```bash
launchctl load ~/Library/LaunchAgents/com.nba-analyst.monitor.plist
```

---

## Core Principles

1. **不貳過** — Same mistake never happens twice. Every error → memory update
2. **知行合一** — Analysis and execution must align. Stop-loss is mandatory, no exceptions
3. **80/20 Focus** — Injuries + home edge + schedule fatigue = 80% of signal
4. **Edge-only betting** — Never bet without quantified positive expected value
5. **Systematic risk control** — Position limits, stop-loss, take-profit are structural constraints, not optional

---

## License

MIT

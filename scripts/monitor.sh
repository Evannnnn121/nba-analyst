#!/bin/bash
# NBA Stop-Loss / Take-Profit Monitor
# Runs every 60s via macOS LaunchAgent — works even when Claude Code is closed.
#
# Usage: configure CLAUDE and BET_LOG paths below, then run setup.sh

CLAUDE="${CLAUDE_PATH:-/Users/$USER/.local/bin/claude}"
BET_LOG="${BET_LOG_PATH:-$(dirname "$0")/../data/bet_log.json}"
LOG="${MONITOR_LOG_PATH:-$(dirname "$0")/../data/monitor.log}"

# Exit silently if no pending positions
PENDING=$(python3 -c "
import json, sys
try:
    with open('$BET_LOG') as f:
        data = json.load(f)
    pending = [leg for bet in data.get('bets', []) for leg in bet.get('legs', []) if leg.get('status') == 'pending']
    print(len(pending))
except:
    print(0)
" 2>/dev/null)

[ "$PENDING" = "0" ] || [ -z "$PENDING" ] && exit 0

echo "$(date '+%Y-%m-%d %H:%M:%S') monitoring (pending=$PENDING)" >> "$LOG"

$CLAUDE -p "
[NBA MONITOR - SILENT MODE]

Read all legs with status=pending from $BET_LOG.

For each pending leg:
1. Use polymarket positions to get current price and market_status
2. If market_status=closed/resolved:
   → Update bet_log.json: status=settled, result based on winning_outcome, payout
   → Output exactly 1 line: SETTLED [team] win/loss payout=\$X
3. If current_price <= entry_price * 0.5 (stop-loss):
   → Execute market sell for all shares
   → Update bet_log.json: status=settled, result=stop_loss
   → Output exactly 1 line: STOP_LOSS [team] sold X shares @ \$Y
4. If role=risk AND current_price >= entry_price * 2.0 (take-profit):
   → Execute market sell for half the shares (floor)
   → Update bet_log.json: note take-profit partial exit
   → Output exactly 1 line: TAKE_PROFIT [team] sold X shares @ \$Y
5. Otherwise: no output

Only output triggered events. Silence on normal state.
" \
  --dangerously-skip-permissions \
  --max-budget-usd 0.05 \
  2>/dev/null | tee -a "$LOG"

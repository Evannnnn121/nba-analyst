# NBA Portfolio Status

Show current positions, open P&L, and cumulative performance. Concise — tables only.

## Step 1 — Live Positions
Use `polymarket positions` to fetch all open positions.

## Step 2 — Performance Summary
Read `bet_log.json` and calculate:
- Total bets, wins, losses, win rate
- Total invested, total returned, net P&L, ROI

## Output Format

```
## NBA Analyst Status — [DATE]

### Open Positions
| Game | Team | Shares | Entry | Current | P&L% | Stop-Loss |
|------|------|--------|-------|---------|------|-----------|

### Cumulative Performance
| Metric | Value |
|--------|-------|
| Record | W-L (X%) |
| Invested | $X |
| Net P&L | +/-$X |
| ROI | X% |

### Monitor Status
LaunchAgent: active/inactive
Pending legs: N
```

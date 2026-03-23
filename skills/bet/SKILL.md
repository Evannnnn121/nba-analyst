# NBA Bet Execution

Execute bets following the mandatory 4-step checklist. Never skip steps.

## Pre-Execution Checks

Before placing any order:
1. Confirm token_id from `get_market` → `clobTokenIds` (never use `outcome: yes/no` to infer team)
2. Confirm exchange balance ≥ total bet cost (`polymarket balance_allowance`)
3. Confirm market status = open

## Sizing Rules

**Barbell:**
- `safe_price + risk_price < 1.00` is mandatory
- Risk leg: 15–25% of total capital
- Formula: `shares = floor(usd_amount / price)`

**Single:**
- Max 85% of available balance
- Min 5 shares, min $1.00 notional

## 4-Step Execution Checklist

### Step 1 — Place Order
```
polymarket order:
  token_id: [from clobTokenIds]
  side: buy
  size: [shares]
  price: [limit price]
  type: limit
  order_type: GTC
```
Confirm order matched before proceeding.

### Step 2 — Update bet_log.json
Append entry with:
```json
{
  "date": "YYYY-MM-DD",
  "strategy": "barbell|single",
  "legs": [{
    "matchup": "Team A vs Team B",
    "team": "Team Name",
    "role": "safe|risk|single",
    "token_id": "...",
    "shares": N,
    "price": 0.XXX,
    "cost": N * price,
    "status": "pending",
    "result": null,
    "payout": null
  }],
  "total_cost": X.XX,
  "total_pnl": null,
  "last_updated": "YYYY-MM-DD"
}
```

### Step 3 — Create Persistent Monitor Task
Use `mcp__scheduled-tasks__create_scheduled_task` with:
- cronExpression: `*/1 * * * *`
- Stop-loss threshold: `entry_price × 0.5`
- Take-profit threshold (risk leg only): `entry_price × 2.0`
- Silent mode: only output on triggered events

⚠️ **Remind user to click "Run now" in Scheduled Tasks to authorize MCP tools**

### Step 4 — Schedule Post-Game Review
Create one-time task (fireAt) set to 2hr after last game of the day ends.
Review prompt should: fetch final scores, calculate P&L, update bet_log.json, write lessons learned.

---

All 4 steps must be completed. If any step fails, resolve before closing the session.

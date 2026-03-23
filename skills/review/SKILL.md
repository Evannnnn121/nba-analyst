# NBA Post-Game Review

Execute within 2 hours of the last game ending. Be concise — table-first.

## Step 1 — Fetch Results

For each pending position in bet_log.json:
- Use `polymarket positions` to check `winning_outcome` and `redeemable`
- If redeemable, execute `polymarket redeem`

## Step 2 — P&L Calculation

| Leg | Team | Role | Shares | Entry | Result | Payout | P&L |
|-----|------|------|--------|-------|--------|--------|-----|
| ... | ... | safe/risk | N | $X | win/loss | $X | +/-$X |

**Session total:** invested $X, returned $X, net P&L: +/-$X

## Step 3 — Analysis Accuracy Audit

For each leg:
- Pre-game edge estimate vs actual outcome
- Which signals were correct / incorrect
- One specific lesson (不貳過 — no repeat mistakes)

## Step 4 — Update Files

1. `bet_log.json`: update status → settled, result, payout, total_pnl
2. `betting_performance.md`: append daily record

```
| DATE | Strategy | Invested | P&L | Win% (cumulative) | Notes |
```

## Output Format

Keep to < 300 tokens. Tables preferred over prose.

```
## Post-Game Review — [DATE]

### Results
[results table]

### Session P&L: +/-$X | Cumulative ROI: X%

### What I Got Right / Wrong
- ✅ ...
- ❌ ...

### Lesson (不貳過)
> [One specific, actionable improvement]
```

# PipAtlas Trading Tools — free MT4 / MT5 indicators, EA template & TradingView scripts

Open-source indicators, an EA risk template and Pine Script v5 studies from **[PipAtlas](https://pipatlas.com)** — free forex education, calculators and a plain-English glossary. Every file is readable source code: no compiled binaries, no sign-up, no licence keys.

> **Education only — not financial advice.** Indicators describe past price; none of these files predicts the market or guarantees protection. Read the code, test on a demo account first, and check every number against your broker's contract specifications.

## What's inside

| Tool | MT4 | MT5 | TradingView | What it does |
|---|:-:|:-:|:-:|---|
| **Economic Calendar** | ✅ | ✅ | ✅ | Draws your upcoming events as chart lines, a next-events panel and pre-event alerts (event list from an input string or CSV). |
| **Balance & Equity** | ✅ | ✅ | ✅ | Plots balance and equity forward from attach time, with drawdown-from-peak and margin-level alerts. |
| **Risk Guard (EA template)** | ✅ | ✅ | — | Fixed-fractional position sizing (the "1% rule") for *your own* entry logic. Contains **no** entry signals. |
| **Session Range** | ✅ | ✅ | ✅ | Asia / London / New York high-low boxes. |
| **Previous Day & Week High/Low** | ✅ | ✅ | ✅ | Lines at the finished previous day's and week's high and low. |
| **Fair Value Gaps** | ✅ | ✅ | ✅ | Three-candle imbalance boxes, removed once filled (optional). |
| **ATR Stop** | ✅ | ✅ | ✅ | MT4/MT5: the initial stop width implied by ATR × multiplier. TradingView: chandelier-style ATR trailing levels for longs and shorts. Never places or manages orders. |
| **RSI Alerts** | ✅ | ✅ | ✅ | Terminal / push alert when RSI closes across your levels, one alert per bar per level. |
| **Liquidity Sweep** | — | — | ✅ | Marks bars that trade beyond a reference high/low and close back inside. |
| **SMC Structure Mapper** | — | — | ✅ | Labels swing highs and lows, and draws a dashed line when price breaks the latest one. |
| **Bollinger Bands** | ✅ | ✅ | ✅ | Classic 20/2 bands (population deviation — matches the terminal's own). |
| **Stochastic Oscillator** | ✅ | ✅ | ✅ | %K/%D with 80/20 bands and an optional higher-timeframe trend filter. |
| **Dual MA Cross** | ✅ | ✅ | ✅ | Two moving averages with cross alerts (`pipatlas-dual-ma-defaults.set` included). |
| **Average Daily Range (ADR)** | ✅ | ✅ | ✅ | Average daily range in pips over the last finished days, today's range, the share already used, and ADR levels from today's high and low. |
| **Opening Range Breakout** | ✅ | ✅ | ✅ | Boxes a session's opening range, extends its high and low, and marks the first bar that closes outside it. Judged on closed bars, so it doesn't repaint. |
| **Pivot Points (Classic)** | ✅ | ✅ | ✅ | Floor pivots P, R1–R3 and S1–S3 from the previous finished day, week or month. |
| **Strategy templates** | ✅ | ✅ | ✅ | Starting points for MQL4, MQL5, Pine v5 and Python backtrader (`templates/`). |

Full guides, screenshots and the browser calculators these tools pair with: **[pipatlas.com/library](https://pipatlas.com/library)** · Position size calculator: **[pipatlas.com/tools/position-size-calculator](https://pipatlas.com/tools/position-size-calculator)**

## Browser tools (no install)

Four small tools that run in your browser. Each is a single HTML file in this repo, with no tracking and no sign-up.

| Tool | Open it | What it does |
|---|---|---|
| **Pip Value & Lot Size Calculator** | [Open](https://pipatlas26.github.io/pipatlas-trading-tools/pip-calculator/) · [source](pip-calculator/index.html) | What one pip is worth on 28 forex pairs and gold in 7 account currencies, and the lot size for your risk and stop. Uses daily ECB reference rates (via Frankfurter) or a rate you enter. |
| **Fed Decision & NFP Countdown** | [Open](https://pipatlas26.github.io/pipatlas-trading-tools/countdown/) · [source](countdown/index.html) | Counts down to the next FOMC decision and US jobs report in your own time zone. Dates from the Federal Reserve and BLS schedules. |
| **Prop Firm Drawdown & Pass Rate Calculator** | [Open](https://pipatlas26.github.io/pipatlas-trading-tools/prop-firm-calculator/) · [source](prop-firm-calculator/index.html) | How much room is left before the daily loss limit and the max drawdown (static or trailing), and the odds of passing a challenge at your risk per trade, from 5,000 seeded simulations. |
| **Risk of Ruin Simulator** | [Open](https://pipatlas26.github.io/pipatlas-trading-tools/risk-of-ruin/) · [source](risk-of-ruin/index.html) | The chance a strategy hits a drawdown limit, from 10,000 Monte Carlo runs, with sample equity curves and worst-drawdown percentiles. Seeded, so results are repeatable. |

## Install

**MetaTrader 4 / 5**
1. In MetaTrader: *File → Open Data Folder*.
2. Copy indicators into `MQL4/Indicators` (MT4) or `MQL5/Indicators` (MT5); copy the Risk Guard EA into `MQL4/Experts` or `MQL5/Experts`.
3. Open the file in MetaEditor and press **Compile** (F7). Fix nothing blindly — read any compiler message.
4. Restart the terminal or refresh the Navigator, then drag the tool onto a chart.

**TradingView**
1. Open the Pine Editor, create a new indicator, paste the `.pine` source and **Save**.
2. **Add to chart.** Alerts are created from the chart's *Alert* dialog.

## Safety notes

- Run any EA on a **demo account** first. The Risk Guard template sizes positions; it does not decide entries.
- Pip value, contract size and minimum lot differ by broker and symbol (gold, indices and JPY pairs especially). Cross-check with a calculator before trading real money.
- Times in the session and calendar tools follow your chart/server time.

## Licence

MIT — see [`LICENSE`](LICENSE). Copyright © 2026 PipAtlas.

## Contributing

Bug reports and improvements are welcome via GitHub issues and pull requests. Please keep contributions educational: no signal-selling, no guaranteed-profit claims.

# Gridfall

**Run a compute and energy syndicate for 52 weeks.** Your assets are compute time (PFh), electricity (MWh) and human attention credits (HAC). Customers pay for inference while your clusters wear out. The machines also have plans of their own.

[Deutsch](docs/start.md#deutsch) · [English](#play) · [ไทย](docs/start.md#ไทย) · [Македонски](docs/start.md#македонски)

![Week 49. A dust front cuts solar generation by 58%. Compare five cluster loads, projected balances and breach risk alongside real price history.](docs/market.png)

## Play

Download the standalone [gridfall-2.0.sh](https://raw.githubusercontent.com/nobody55555/gridfall/main/gridfall-2.0.sh) into a writable directory. On Debian or Linux Mint the following packages provide the game engine and the optional colour charts.

```sh
sudo apt install bash sqlite3 jq bc mawk util-linux coreutils ncurses-bin python3-rich
bash gridfall-2.0.sh --large --lang en
```

Bash 4.3+, SQLite 3.37+, jq, bc, awk, flock, coreutils and tput are required for interactive play. Python 3 with Rich adds panels and charts. The game automatically falls back to a text display. It works offline. Use a UTF-8 terminal with a dark background and fonts that cover your chosen language. The Debian package `fonts-noto-core` includes Thai glyphs.

Try this opening to see how prices react. It creates a new campaign and keeps earlier ones.

```sh
bash gridfall-2.0.sh --new --seed 33000 --lang en --large
```

An AI boom sends demand up. Press **T** to increase UBI. Watch how much of the boom reaches customers and how much compute you keep. Press **D** to compare the four tax rates. Enter returns to the dashboard. Enter there settles the week. Use **Q** to leave with your last completed week saved.

## Controls

| Key | What changes |
| --- | --- |
| **L** | Cluster load from 40% to 120%. High utilisation accelerates wear and drift. |
| **T** | UBI share of newly produced PFh. Higher rates dampen demand shocks. |
| **C** | Zero to three guards. Each uses 2 MWh and 8 HAC per week. |
| **V** | Fraction of all available PFh to sell at auction. A large sale lowers the effective price. |
| **B** / **S** | Buy or sell up to 40 MWh at the opening quote with a 3% spread on each side. |
| **M** / **F** | Service the cluster for 55 HAC or isolate the AI for 65 HAC. |
| **U** / **G** | Upgrade the cluster or expand solar generation and storage. |
| **N** | Clear the one optional order for this week. Picking another order replaces it. |
| **D** | Open the comparison. Press D again to cycle the variable, or L, T, C, V to change the plan. |
| **K** | Explore up to 52 weeks. Use 1–4 to select a series and ← / → or comma / period to move the marker. |
| **E** / **J** | Review events or the last settled week's ledger. |
| **I** / **P** | Select a language by number or cycle a second language for the news headline. |
| **Enter** / **A** | From the dashboard, settle your plan or let the autopilot choose and settle one week. |
| **?** / **Q** | Field guide or quit. Pending choices are discarded on exit. |

The opening bulletin reveals this week's macro event. Every comparison uses the same event and order. Projections assume no AI breach. The risk percentage tells you how likely that assumption is to fail. Reach week 52 to win, then continue in endless mode. Zero health, drift at 100 or a balance below −250 HAC ends a run.

### Screen and language

- **80×24** is the minimum. **128×43** fits the detailed dashboard with bilingual news, plan comparisons, cash and resource flows, and recent events. Resize during play to reflow the screen.
- `--large` requests at least 128×43 using the terminal's window controls. Some terminals ignore the request. Manual resizing also works. The game asks to restore the original size on exit if the requested size still matches.
- At 115 columns or more, Rich shows alternative prices and drift during the first seven turns, then historical charts. Each historical chart uses its own range.
- Language codes are `de`, `en`, `th` and `mk`. The order of preference is `--lang`, `GRIDFALL_LANG`, then the system locale. German is the default under C or POSIX. Other unsupported locales use English.
- `GRIDFALL_PLAIN=1` selects the simple text view. `NO_COLOR=1` disables colours. Keyboard shortcuts use the same Latin keys in every language.

### Saves and replay

Gridfall opens **./economy.db in the current working directory**. Earlier Gridfall Markt saves with schema version 1 can be resumed directly. Close the game before copying a save. A second session cannot write to the same file.

```sh
bash gridfall-2.0.sh --turns 0                   # status, no time passes
bash gridfall-2.0.sh --new --seed 42 --turns 48 # play 48 auto weeks
bash gridfall-2.0.sh --lang en --large           # inspect the dust front in week 49
bash gridfall-2.0.sh --load 1 --turns 0          # inspect a specific campaign
```

The newest campaign is the default. `--load ID` applies to this invocation only. **`--reset` permanently replaces the newest campaign.** Use `--new` to keep it. The seed must be 1–2147483646 and is set when creating a campaign. `--turns N` runs up to N auto weeks or until defeat and emits a single machine-readable line. The field names and decimal point stay constant across languages. Without a TTY, omitting `--turns` prints the current status.

## How the economy works

Bash runs the session. jq parses [tiers, taxes and shocks](src/rules.json). bc converts annual rates to effective weekly rates. [The awk engine](src/engine.awk) handles prices, allocations, risk, forecasts and settlement. The optional Python process only draws the display.

- Stored energy loses 3.5% per week. Production is limited by available energy, health and cluster capacity. Above 85% actual utilisation an extra drift penalty kicks in. Guards reduce drift and breach probability.
- Next week's demand retains 74% of the old level and moves 26% toward the UBI target, plus the damped shock and any breach penalty. Compute prices move 35% toward a demand-adjusted price that falls with supply.
- Energy prices move 40% toward a scarcity price. Its exponent is 0.85. A large draw raises scarcity, while local generation and energy exports reduce it.
- Each settled week is a single SQLite transaction. [Campaigns](src/schema.sql) store the seed. Weekly snapshots store the next random state. Prices, ledger entries and events share the campaign and week keys. Resources are stored as integer thousandths so every posting can be reconciled.

## Contributing

A good first contribution is checking a translated event or adding a replay test. [CONTRIBUTING.md](CONTRIBUTING.md) explains the small source files, catalogue checks and test suite. Players need only the generated script.

## License

Gridfall is released under the [MIT License](LICENSE). Copyright © 2026 nobody55555.

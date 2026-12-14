# Contributing to Gridfall

## Run it locally

Use a scratch directory for playtesting so the game creates its own database. Install the runtime dependencies listed in the [README](README.md). For a full test run on Debian or Linux Mint, also install the build and terminal test tools.

```sh
sudo apt install make python3 python3-pexpect python3-rich
make
make test
game="$PWD/gridfall-2.0.sh"
playground=$(mktemp -d)
(cd "$playground" && bash "$game" --new --seed 42 --turns 48 && bash "$game" --lang en --large)
```

You should see a dust front in week 49. Press **P** to compare headlines and **D** to compare choices. **Q** exits without advancing time. The tests use temporary directories and real processes. If the terminal libraries are unavailable, the test report marks the terminal cases as skipped.

## Translate an event or add a language

1. Find the relevant key in [locales/en.json](locales/en.json). For an existing translation, edit that language's JSON file. For a new language, copy the English catalogue to a new two-letter lowercase filename such as `locales/fr.json`. Set `native` to the language's own name.
2. Translate the values. Keep the keys, units, amounts and bracketed shortcuts in the same order. Use a single line per message. Leave the gap of three spaces between an event name and its description. Short labels work best at 80 columns.
3. Run `make`. The build discovers new catalogues, checks their keys and shortcuts, and embeds them. The first four menu numbers remain stable. Up to nine languages fit the single-key picker.
4. Review the dashboard at 80×24 and 128×43, with and without Rich. Try the help page, journal, an unaffordable upgrade and a bilingual headline. Thai combining marks and Cyrillic text have explicit support. For another writing system, check column alignment in both renderers. Wide glyphs and right-to-left scripts may require additional work.
5. Run `make test`. Include the edited source and rebuilt `gridfall-2.0.sh` together. `make check` fails if the standalone script is out of date.

To report a translation, please include the language, displayed text, suggested replacement and the screen where it occurs. No database upload is needed.

## Reproduce an opening

Start a new campaign with the seed below. The first event is independent of your planned order. The same seed and actions should produce the same ledger.

| Seed | Week 1 |
| ---: | --- |
| 42 | Quiet markets |
| 25000 | Solar surge |
| 29000 | Dust front |
| 33000 | AI boom |
| 36000 | Feed strike |
| 40000 | Coolant leak |
| 43000 | Rogue AI |

## Change the engine or UI

| Source | Responsibility |
| --- | --- |
| `src/entry.sh`, `src/session.sh`, `src/main.sh` | Shell entry point, parsing, locking, database access and input |
| `src/schema.sql`, `src/rules.json` | Save format, hardware, policies and event weights |
| `src/engine.awk` | Orders, auctions, risk, settlement and ledger |
| `src/views.awk`, `src/dispatch.awk` | Forecasts, screens, plain output and reports |
| `src/plot.py` | Optional Rich styling and charts |
| `tools/build.py` | Deterministic expansion of the standalone script |
| `tests/check.py` | Replay, ledger, rollback, terminal and layout checks |

All inventory changes pass through `post()`. Preserve integer thousandths in the database. Forecasts run `tick(1)` from a copy of the same saved row. They must leave the actual random state, week and ledger untouched. Keep stored event names and report fields independent of the UI language. For schema changes, include a migration path for existing saves.

For a bug report, include the game version, seed, key sequence, terminal size and whether Rich was active. For an economy change, show a short replay before and after the change so reviewers can see the trade-off.

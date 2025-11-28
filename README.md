# x1slot.sh — X1 Validator Slot Monitor

`x1slot.sh` is a small Bash dashboard for watching your X1 (Solana-based) validator in real time.

It tails your validator log, parses `replay-slot-stats` lines, and shows a rolling, colour-coded view of recent slots with a moving average so you can see at a glance whether your node is keeping up.

---

## Features

- Live “follow mode” view of the last **N slots**
- Refreshes display in **blocks** (e.g. every 20 new slots) to avoid flicker
- Colour-coded replay time:
  - Green: fast
  - Yellow: warning
  - Red: slow
- Shows per-slot:
  - Slot number
  - Replay time (ms)
  - Execute time (ms)
  - Total transactions
  - Moving average replay time (ms)
- Works nicely in SSH, `tmux`, `screen`, etc.

Example output:

```text
X1 Live Performance — last 60 slots (refresh every 20)

SLOT 120523691  →  346 ms replay  |  46 ms exec  |  1165 tx  |  338 ms avg
SLOT 120523701  →  356 ms replay  |  44 ms exec  |  1156 tx  |  339 ms avg
SLOT 120523711  →  347 ms replay  |  47 ms exec  |  1160 tx  |  339 ms avg
...
SLOT 120524281  →  381 ms replay  |  49 ms exec  |  1194 tx  |  344 ms avg
SLOT 120524291  →  332 ms replay  |  47 ms exec  |  1422 tx  |  343 ms avg

# Measurement 2026-10-24

An early build, macOS 26.3, Apple M1 Pro. Idle sampled 6 times over 5 s each after 20 s. Power: not measured: powermetrics needs root. Latency: not measured: no input automation.

The window count is every window of at least 600 by 400 points on any Space. Safari may restore windows from an earlier session on top of the scenario. The session scenario opens the active Space of whoever measures in Sickle and the same pages in Safari.

| Scenario | Browser | Windows | Processes | Idle CPU mean % | Idle CPU max % | Footprint MB | Cold launch s |
|---|---|---|---|---|---|---|---|
| page | sickle | 1 | 5 | 0.17 | 1.0 | 231.0 | 0.87 |
| page | safari | 1 | 9 | 0.07 | 0.2 | 645.4 | 1.41 |
| session | sickle | 1 | 5 | 0.45 | 2.3 | 592.0 | 0.87 |
| session | safari | 1 | 15 | 3.95 | 9.5 | 2622.7 | 1.43 |

# Economy playtest

A Windows x64 desktop package is now available as MSI and NSIS installers. `npm run test:engine` also runs a deterministic one-year C++ simulation through Emscripten and Node. The executable initially exited with code 101 because the sandbox denied access to the Tauri app-data directory. It stays running when launched outside the sandbox and creates a GovTech Tycoon window, but the window was minimized and could not be inspected through the available UI control session. The packaged HUD ? Wasm ? Godot round-trip, native save/load, and interactive campaign therefore remain unverified.

## Scenario

- 360 simulated days, seed `20261202`.
- Clear the three opening citizen tickets.
- Integrate Dinsos and Perizinan, add one Perizinan server, and research cloud autoscaling.
- Resolve incidents as they appear.

## Tuning and result

The first run with a Rp500 million quarterly base ended insolvent during the fourth quarter. With cloud autoscaling, six servers cost Rp12 million per day after the 20% operating-cost reduction, or Rp1.08 billion per quarter. A maximum-IKM quarterly grant at the old base was only Rp750 million.

The quarterly base was raised to **Rp900 million**. At seed `20261202`, the scenario produced:

| Quarter | Budget at close | IKM |
| --- | ---: | ---: |
| 1 | Rp1.699 billion | 96.3 |
| 2 | Rp1.969 billion | 100.0 |
| 3 | Rp2.221 billion | 98.0 |
| 4 | Rp2.362 billion | 85.6 |

The campaign ended with Rp2.350 billion, no unresolved tickets or incidents, and a lowest IKM of 78.0. Late-year demand growth reduced satisfaction from its peak, but the budget remained solvent and above its post-investment starting balance.

These values validate one deterministic strategy path, not the final balance across all play styles. Repeat the balance pass in the packaged desktop build with different seeds and strategies.

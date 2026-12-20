# R51 Hub - Road to Area 51

BeverlyLIB hub for `🎁Road to Area 51` (place `115862955981341`), built from a
live client session and the game's own script dump.

## What works (verified live in-game)

| Feature | Status | Evidence |
| --- | --- | --- |
| Instakill | works | 1703 zombies killed via `Humanoid:TakeDamage(1e9)`; server does not heal back |
| Aim (camera) | works | 3001+ camera updates; locks onto zombie limbs |
| Auto-grab | works, with care | 423 items grabbed through the game's `GrabReq` remote |
| Jump power | works | `JumpPower = 400` stuck; server does not police it |
| Fly | works | airborne `HumanoidRootPart.CFrame` writes: 183 studs in 0.5s |
| ESP | in progress | wiring bug: highlights not created yet |
| Walk speed | server-blocked | reset to 16 within ~30ms |
| Noclop / part writes | blocked here | client cannot see character/ enemy BaseParts |

## Important

- **Aim is camera-based**, not truly silent: the gun fires along the camera ray
  (`Controller.Mouse.Hit`), so moving the camera moves the shot.
- **Auto-grab can wedge your hands** if it grabs while you are dragging. It is
  off by default; use it only when your hands are free.
- Movement rework rides the jump: `WalkSpeed` is policed, airborne CFrame is not.

## Anticheat notes

- No client-side anticheat module in the dump. The only server-side response is
  `Network.luau` kicking on malformed `SetPackedValue` traffic - this hub never
  touches that remote.
- `ValidateClientHits` has an empty distance check (accepts any hit range).

## Load

```lua
require(workspace.R51Hub.main)
```

or paste `main.luau` into an executor. BeverlyLIB is fetched from
`https://github.com/bevankeren/BeverlyLIB`.

## Layout

```
R51Hub/
  main.luau          entry: loads BeverlyLIB, builds the GUI
  config.luam        tunables
  selene.toml        lint config (roblox std)
  src/
    gui.luau         BeverlyLIB window + bindings
    services.luau    service handles + helpers
    target.luau      enemy discovery via Damageable + instakill
    aim.luau         aim / loot aim / movement aim
    weapon.luau      auto fire via Tool:Activate
    movement.luau    jump power, infinite jump, fly (airborne CFrame)
    loot.luau        auto grab
    player.luau      heal / local godmode
    world.luau       fullbright / no fog
    visuals.luau     ESP
  test/
    gui_harness.lua  BeverlyLIB stub
    run_gui.lua      GUI execution test
    run_gui.ps1      runs it through the Luau CLI
```

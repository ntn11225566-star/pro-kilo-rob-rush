# PRO-KILO — ROB RUSH Hub

Rayfield Gen2 hub for **ROB RUSH** (Looty Sands + city), built around the game's own remotes and modules rather than guessed addresses.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/ntn11225566-star/pro-kilo-rob-rush/main/RobRush.lua"))()
```

UI toggle: **RightControl**.

## Features

**Combat** — Silent Aim (part, FOV, distance, visible-only, FOV circle), Auto Shoot (hold/toggle key, role filter, distance), target filters, Gun settings (no recoil, no camera shake, no spread, rapid fire x2, full auto, instant reload) applied through the game's own `GunFeel` + `Config` modules.

**Visuals** — player/NPC/civilian ESP with role colours, health, distance, best gun, carried value, off-screen arrows, "looking at me", rich/rainbow highlighting, hide names for hub users. Loot ESP filtered by price and distance. Cargo, death bags and containers each with their own distance and minimum price. FPS boost, adjustable ESP text size.

**Players Info** — inventory viewer (drag panel, reads other players' `RRInv`), freecam, spectate.

**Player** — no fall damage, noclip, unstuck, speed boost + key, instant respawn, auto heal (AFAK) and auto armour (2.3s per plate), upside down with sink depth, on-screen mobile buttons.

**Vehicle** — car boost 1x–3x, fast reverse, heli boost, safe car exit (zeroes velocity before the server speed check), auto gate/bollard.

**Inventory** — sort bag (real `move` calls), auto loot opened death bags/boxes by category + rarity, pouch picks with auto refill and "Fill Pouch Now", collection panel and Where To Find (computed from the game's node drop tables).

**Collection** — collection ESP for wanted sets/categories with per-container drop chance.

**Settings** — export/import config, back to Looty Sands, auto close, unload. Config auto-save/auto-load.

## Notes

- Loot/gear database comes from `ReplicatedStorage.RobRushCharacter.Loot` (231 items, 38 node kinds) at runtime.
- Silent aim rewrites the `Combat:FireServer("shoot", ...)` payload; Auto Shoot uses real mouse events so the game's own RPM/ammo logic runs.
- Gun settings override `GunFeel.recoilShot/recoilStep/pointKick/bodyKick/computeShot` and `Config[weapon].rr.cd`.

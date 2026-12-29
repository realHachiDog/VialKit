# VialKit

Smart consumables & self-crafting advisor for **World of Warcraft: Forever (`16001`)**.

Zero bundled external libraries. Pure Lua 5.1. Optional **Auctionator** integration (plus full native `C_AuctionHouse` fallback).

## Features
- **Leveling (1–60), Budget, Pre-BiS, Raid BiS & Resistance kits** for all 9 classes and 27 specializations.
- **WoW: Forever (`16001`) exclusives** included: Phase 1 *Natural* flasks, reworked 1-hour elixirs, *Spellblasting / Frenzy / Mender's* burst potions, *Distilled Firewater*, *Elixir of the Phalanx*, Forever teas & dishes, and reduced Forever flask/elixir reagent lists.
- **Self-Craft Analyzer (Bags + Bank):** Detects your learned professions (plus live `C_TradeSkillUI` recipe syncing), checks bags and bank, tells you whether to **`READY`**, **`CRAFT xN`**, **`MATS -XX%`** (cheaper to craft than buy!), or **`BUY`**.
- **Auction House Button & 1-Click Shopping:** Clean `VialKit` button on the Auction House header, single-item AH search, and 1-click missing items / missing reagents batch search (via Auctionator `MultiSearchExact` or native `C_AuctionHouse.SendBrowseQuery`).
- **Alt Inspector & Minimap Button:** Switch class, spec, or level on the fly to prepare kits for alts; Left-Click minimap button toggles VialKit anywhere, Right-Click switches modes.

## Slash Commands
- `/vk` or `/vialkit` — Toggle VialKit window
- `/vk mode leveling|budget|prebis|raid|resist` — Switch preset mode
- `/vk ah` — Search missing items on the Auction House
- `/vk minimap` — Toggle minimap button
- `/vk reset` — Reset saved settings & window position

## License
Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.

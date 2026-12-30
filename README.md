# VialKit

**Stop wasting gold on overlapping buffs and overpriced potions.**  
VialKit is a fast, zero-bloat consumables & self-crafting advisor built specifically for **World of Warcraft: Forever (`16001` / Patch `1.60.1`)**.

It checks **what you actually need** for your class, spec, and level, compares **Bags + Bank + Professions**, catches **non-stacking conflicts**, tells you when it is **cheaper to craft than buy**, and sends missing items straight to the **Auction House** or **Guild Ledger: Forever Work Orders** in a single click.

---

## Why VialKit?
- **Verified for WoW: Forever (`1.60.1`, Phase 1):** Covers **all 9 classes, 27 specializations, and 19 tailored role profiles** across **5 modes**: *Leveling (1–60)*, *Budget*, *Pre-BiS*, *Raid BiS*, and *Resistance* (`205` curated consumables).
- **Zero Wasted Gold — Smart Non-Stacking Alternatives (`Alt`):**
  - Every slot defaults to the recommended BiS pick.
  - Items that do **not** stack (Flasks, `2% Crit` Elixirs, `Str` vs `Agi`, `Well Fed` Food vs *Sage's Tea* / *Wicked Smoothie*, `Alcohol`, `Weapon Buffs`, `Rune CD`) are grouped behind a compact **`Alt`** button.
  - **Left-Click** `Alt` to compare live AH prices & owned counts side by side; **Right-Click** to quick-swap. Only your active pick counts toward Readiness, totals, and AH searches.
- **Self-Craft Analyzer (Bags + Bank + Live Recipes):**
  - Automatically scans your learned professions and syncs live reagent lists whenever you open a crafting window (`C_TradeSkillUI`).
  - Every row shows a clear status badge: **`READY`**, **`CRAFT xN`**, **`MATS -XX%`** (cheaper to buy reagents & craft yourself!), or **`BUY`**.
  - Engineering-only explosives (*Goblin Sapper Charge*, *Shadow AoE Bomb*) are automatically hidden unless you have the required Engineering rank.
- **Built for WoW: Forever Mechanics:**
  - *Natural Flasks* (Hyjal / Barrow Deeps) paired with Classic fallback flasks.
  - *Spellblasting / Frenzy / Mender's* burst potions, *Distilled / Winterfall Firewater*, *Juju Power / Might*, *Elixir of the Phalanx*, *Gift of Arthas*, *Dragonbreath Chili* (spell-power scaling for Tanks, Ret Paladins, Enh Shamans), *Sage's Tea*, *Wicked Smoothie*, *Rumsey Rum*, *Kreeg's Stout Beatdown*, Phase 1 *Wizard / Lesser Mana / Shadow / Frost Oils*, **Mage Imbue & Familiar Scrolls**, and Feral Druid weapon stones.
- **Auction House Integration (Zero Hard Deps):**
  - Sleek **`VialKit`** button directly on the Auction House header with live missing-item badge.
  - Full **Auctionator v1** integration (`MultiSearchExact` + live DB pricing) plus native `C_AuctionHouse` browse caching & search fallback when Auctionator isn't installed.
- **Optional Guild Ledger: Forever Bridge:**
  - When **Guild Ledger: Forever** (`GuildLedgerAPI v2`) is installed and you are in a guild, craftable rows get a **`WO`** button (and **`Guild Order`** in the expanded reagent pane).
  - Hover to see synced **guild crafters** (`[Online]`, `[Recipe]`); **Left-Click** to prefill a Guild Work Order with exact reagent quantities in the note, or **Right-Click** to send a Direct Order straight to the top online crafter!
- **Alt Inspector & Draggable Minimap Button:**
  - Preview any class, spec, or level (10–60) on the fly, click `Auto` to snap back to your character.
  - Crisp circular minimap button (**Left-Click** toggles VialKit, **Right-Click** cycles modes).
- **Modern 3-Theme UI & Smooth Animations:** Crisp 1-pixel borders, custom thin scrollbar, pixel-snapped icon set, subtle GPU-accelerated transitions, and live **Obsidian / Midnight / Forest** theme switching.
- **Lightweight & Multi-Language:**
  - **Zero bundled external libraries.** Pure Lua 5.1, native `16001` APIs only.
  - **4 Locales** at 100% key parity: `enUS`, `deDE`, `frFR`, `esES`.

## Slash Commands
- `/vk` or `/vialkit` — Toggle the VialKit window
- `/vk mode leveling|budget|prebis|raid|resist` — Switch preset mode
- `/vk ah` — Batch-search missing consumables on the Auction House
- `/vk mats` — Batch-search missing crafting reagents on the Auction House
- `/vk minimap` — Toggle the minimap button
- `/vk reset` — Reset saved goals, alternative picks, and window position

## Optional Integrations
- **Auctionator** — Live AH pricing & exact multi-item shopping lists.
- **Guild Ledger: Forever** — Guild crafter lookup & 1-click Work Order prefill (`WO` / `Guild Order`).

## License
Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.

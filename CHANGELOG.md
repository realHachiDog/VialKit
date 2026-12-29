# Changelog

## v1.0.0 — 2026-12-29
First public release of **VialKit** for **World of Warcraft: Forever (`16001` / Patch `1.60.1`)**.

### Added
- **205 Verified Consumables & 19 Tailored Role Profiles:** Covers all 9 classes and 27 specializations across *Leveling (1–60)*, *Budget*, *Pre-BiS*, *Raid BiS*, and *Resistance* kits, verified against all 25 Wowhead WoW: Forever (`1.60.1`) class/spec guides (including *Natural Flasks*, *Spellblasting/Frenzy/Mender's* burst potions, *Juju*, *Gift of Arthas*, *Dragonbreath Chili*, *Well Fed* foods/teas/smoothies, *Alcohol*, Phase 1 oils, *Mage Imbue & Familiar Scrolls*, Feral weapon stones, and *Greater Holy Protection Potion*).
- **Non-Stacking Alternatives (`Alt`) System:** Conflict-free slot design where index 1 is always the recommended BiS pick. Left-click `Alt` to expand and compare alternatives (owned count + live AH price + stacking group); right-click to quick-swap. Only active selections count toward Readiness, cost totals, and AH searches.
- **Universal Solo Leveling Health Elixirs:** Included across leveling kits (clearly marked `No PW:F` since Fortitude/Intellect/Spirit elixirs do not stack with class buffs in WoW: Forever).
- **Self-Craft Analyzer (Bags + Bank + Live `C_TradeSkillUI`):** Automatically detects professions, syncs live recipes, calculates craftable quantity & reagent savings (`READY`, `CRAFT xN`, `MATS -XX%`, `BUY`), and expands an inline reagent breakdown.
- **Engineering Profession & Skill Gate:** Hides Engineering-only explosives (*Goblin Sapper Charge* 205, *Shadow AoE Bomb* 250) on characters who cannot use them.
- **Auction House Button & Shopping Lists:** Live `(N)` / `OK` badge button anchored on the Auction House header, single-item & batch search via **Auctionator v1** (`MultiSearchExact`) or native `C_AuctionHouse` fallback with passive browse price caching.
- **Optional Guild Ledger: Forever Work Order Bridge:** Adds `WO` / `Guild Order` buttons when `GuildLedgerAPI v2` is present and the player is in a guild, showing synced guild crafters (`[Online]`, `[Recipe]`) and prefilling Guild or Direct Work Orders with full reagent notes.
- **4-Locale Support:** Complete `enUS`, `deDE`, `frFR`, and `esES` translations (`57/57` key parity).

### Fixed
- **Circular Minimap Button Masking:** Switched from invalid `Texture:SetMask` to a proper `CreateMaskTexture()` + circular `UI-Minimap-Background` backing, centered icon alignment, and safe `IsMouseButtonDown` drag handling.
- **Window Layering:** Enabled `SetToplevel(true)` so clicking VialKit raises it cleanly above overlapping `HIGH`-strata windows (such as Guild Ledger: Forever).

# Changelog

All notable changes to this unofficial reupload of Division HUD are documented here. Base: upstream 1.11.0 by rrmllnv, community fixes by LucLeto.

## [Unreleased]

## 1.12.2 — 2026-12-17

### Fixed
- The blitz box showed a white square instead of an icon for the Hive Scum flash grenade, the Skitarii base servo skull and the Zealot throwing knives. It now reads the icon from the blitz itself and falls back to a grenade icon that still exists in the game. Fix found by malevhf, passed on by LucLeto.

## 1.12.1 — 2026-12-13

### Fixed
- With 5 or more combat ability charges (e.g. a Skitarii with Redline and its +1 max stacks node) the ability bar showed a single bar that reset on every charge. It now shows one segment per charge, up to 8.

## 1.12.0 — 2026-12-13

### Added
- A Sister's second combat ability (taken in the blitz slot instead of a grenade) gets its own ability icon next to the first, with its own cooldown state.

### Fixed
- A Sister's blitz box showed a meaningless grenade icon with a 00 count; it is now hidden for her, as in vanilla.
- A Sister's ability bar and icon looked on cooldown while she had enough faith to use the ability. Each ability is now ready once the shared pool covers its own cost, as in vanilla.
- Division HUD crashed on entering a mission with "attempt to call method 'ability_pause_cooldown_settings' (a nil value)" after game patch 1.14, which renamed that method. The combat-ability bar now reads the renamed method.

## 1.11.0 — 2026-10-30

Community fixes by LucLeto.

### Fixed
- Division HUD crashed with "attempt to call method 'remaining_ability_cooldown' (a nil value)" after the game's 1.13 patch, which replaced ability cooldowns with a regenerating resource. The combat-ability bar and ability icon now read charge and cooldown state from the new ability resource system (mirroring the vanilla ability HUD), so the HUD no longer errors.
- Entering the Meat Grinder (and the shooting range and tutorial) crashed, because the HUD injected itself into those training-ground HUDs where the ability update then failed. Division HUD no longer adds itself to those screens.
- Tracked-deployable timers (Adamant blitz drone, Broker stimm field) are updated for the patch's projectile and talent changes, so they register and count down again.

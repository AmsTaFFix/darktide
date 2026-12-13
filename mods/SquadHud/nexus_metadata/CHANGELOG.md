# Changelog

All notable changes to this unofficial reupload of Squad HUD are documented here. Base: upstream 1.5.0 by rrmllnv, community fix by LucLeto.

## [Unreleased]

### Fixed
- Blank white square instead of a blitz icon in the teammate panel when a Sister takes a second combat ability in the blitz slot instead of a grenade; shows the same generic icon the vanilla team panel falls back to.

## 1.6.1 — 2026-11-03

### Fixed
- Random engine crash (resource refcount assertion) on level/mission transitions when the vanilla team HUD was also enabled alongside the squad panels — a teammate's ability icon could keep a stale reference to an unloaded texture after the panel stopped showing that ability.

## 1.6.0 — 2026-10-29

### Added
- A level-30+ teammate's Havoc clearance rank is shown next to their level in the expanded view, with a toggle (under the teammate-level option) to turn it off. Works on its own and does not require any other mod.

## 1.5.1 — 2026-10-28

Patch 1.13 fix by LucLeto.

### Fixed
- Teammate combat-ability state stopped showing after game patch 1.13 — the game removed the old ability-cooldown methods and moved abilities to a regenerating resource. Cooldown and charge progress are now read from the new system, so teammate panels show ability state again.
- Reading ability tracking buffs no longer errors on teammates — a teammate's husk buff extension holds no buffs, so those buffs are now read only where they exist (the local player and solo-play bots), matching vanilla.

### Changed
- Per-frame work reduced: mod settings, inventory icons, and ammo values are cached instead of being looked up every frame, so the HUD costs less while the squad panels are on screen.

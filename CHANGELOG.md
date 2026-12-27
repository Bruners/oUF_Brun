# Changelog

## v2.5.5

### Fixed
- **Aura Timer Rounding**: Switched `auraDurationFormatter` to round up (`Enum.NumericRuleFormatRounding.Up`) on `%dm`, `%dh`, `%dd`, and sub-minute `%d` timers (clamped to `max = 59` below `1:00`, while keeping `Down` on `%d:%02d` components) so buff/debuff durations match Blizzard's `SecondsToTimeAbbrev`, `BuffFrame`, and tooltips (e.g., `14m 59s` displays `15m`).
- **Aura Button Live Font**: Resolved `ns.FONT` dynamically in `StyleAuraButton` so newly pooled aura timers, cooldown text, and stack counts immediately use live LibSharedMedia font changes.

### Optimized
- **Mana / Energy Spark `OnUpdate`**: Cached active bar/spark/mode on events and cached rendered spark size/color/visibility in `RenderPhase` so steady-state frames only update `SetPoint`.
- **Nameplate Target Switching & Hot Paths**: Cached `nonTargetAlpha` and `nameplateTargetHighlight`, hoisted `UnitExists("target")` outside nameplate loops, filtered `UNIT_PET` on party/raid Target/Focus highlight updates, cached Elite/Rare atlas availability, collapsed `GetNetStats()` to a single call on cast start, and used upvalued `format`/`floor` in `brunraid_status` and `FormatZero`.

## v2.5.4

### Added
- **Quick Access Launcher Controls (`/brun` → General)**: Added independent **Minimap**, **Compartment**, and **LDB Feed** toggles (`showMinimapIcon`, `showCompartmentIcon`, `enableLDBFeed`) so you can hide the minimap button and show only in Blizzard's Addon Compartment, publish only a LibDataBroker-1.1 feed, combine any of the three, or disable all launcher icons completely (`/brun` always remains available).

## v2.5.3

### Added
- **Party Combat Indicator**: Added `CombatIndicator` (crossed swords) to Party frames at `BOTTOMLEFT` (matching Player placement and automatically anchoring to the outer `BOTTOMLEFT` of `PortraitHolder` when party portraits are enabled).
- **Live Fallback Font Size (`/brun` → Appearance)**: Added a live **Fallback Font Size** offset (`-6` to `+4 pt`, default `-2 pt`) for Cyrillic, Korean, and Chinese fallback fonts so non-Latin names match `Accidental Presidency` (or any chosen LibSharedMedia font) cleanly.

## v2.5.2

### Fixed
- **Multi-Alphabet Font Fallback (`CreateFontFamily`)**: Added cached `ns.SetFontWithFallback` across unit frames, raid frames, nameplates, castbars, and Profiles so Cyrillic, Korean, and Chinese names render with Blizzard's native alphabet fonts instead of blank squares (`□□□`) while preserving `Accidental Presidency` (or chosen LibSharedMedia fonts) for Latin text.
- **Nameplate Height Reset on Window Resize**: Hooked `NamePlateDriverFrame.UpdateNamePlateSize` (`UpdateNamePlateOptions` fallback) and `DISPLAY_SIZE_CHANGED` / `UI_SCALE_CHANGED` / `PLAYER_ENTERING_WORLD` to immediately reapply configured nameplate width/height (deferred safely until `PLAYER_REGEN_ENABLED` during combat).

## v2.5.1

### Added
- **Live Nameplate Font Size (`/brun` → Nameplates)**: Added a live **Font Size** (`7–24 px`, default `10`) stepper (`nameplateFontSize`) scaling nameplate unit names, health %, and castbar text without reloading, while dynamically offsetting player debuffs above taller name text and preserving size across LibSharedMedia font/outline updates.

## v2.5.0

### Added
- **Optional Nameplates (`oUF_BrunNameplates.lua`, `/brun` → Nameplates)**: Added off-by-default world nameplate support (`oUF:SpawnNamePlates`) styled to match `oUF_Brun` HUD frames — sharing LibSharedMedia-3.0 bar textures, fonts, opacity, border size, smooth transitions, health prediction, threat health coloring, compact castbars (spell icons, uninterruptible shields, and enemy interruptible castbar glow), non-clickable player debuffs, crisp white Target / gold Focus highlight borders, secret-value safe non-target opacity dimming (`SetAlphaFromBoolean`), and raid/classification/quest badges.

### Changed & Fixed
- **oUF `14.3.2` Combat Visibility Compatibility**: Replaced `[group:raid]` / `[group:party]` macro conditionals in `oUF_Brun.lua` and `oUF_BrunRaid.lua` with combat-safe unit-existence conditionals (`[@raid1,exists]` / `[@party1,exists]`).
- **Retail `12.2.0` TOC Support**: Updated `## Interface:` in `oUF_Brun.toc` to `120107, 120200, 16001` (matching oUF `14.3.2`).

## v2.4.0

### Added
- **Click-Cast Unit Tooltips (`/brun` → Click-Cast)**: Appends active click-cast spell icons, macro targets (`#showtooltip` / `/cast` / `/use`), and unit menu/target/focus/assist bindings directly to unit tooltips on click-cast-enabled frames, updating live on `MODIFIER_STATE_CHANGED` when holding `Shift`, `Ctrl`, or `Alt`.
- **Live Tooltip Display Modes (`Off` / `Held Mod` / `Verbose`)**: Defaults to compact `Held Mod` mode (showing only the currently held modifier's bindings with an inline `Hold: ...` modifier hint on the header), with a live `Verbose` option to list all bindings while highlighting the held modifier, or `Off` to disable.

## v2.3.1

### Fixed
- **Portrait Click-Casting & Mouse Interaction**: Expanded the parent `SecureUnitButton` hit rectangle (`SetHitRectInsets`, guarded against combat lockdown and secret height values) across portrait frames (`Party`, `Player`, and `Target`) and explicitly disabled mouse capture on `PortraitHolder` and 3D `PlayerModel` widgets so click-casting, targeting, unit menus, and tooltips work directly on portraits.

## v2.3.0

### Added
- **Mana Regen (5SR) & Energy Tick Sparks (`/brun` → Unit Frames)**: Added feathered 5-Second Rule (`5s`) and `2.0s` Mana/Energy tick sparks with live toggles and `/brun test` preview animations.
- **Click-Cast Macros, Combo Modifiers & Scope Expansion (`/brun` → Click-Cast)**: Added `Custom Macro...` script bindings, Blizzard-canonical combo modifiers (`Ctrl+Shift`, `Alt+Shift`, `Alt+Ctrl`), automatic conflict disabling with red duplicate highlighting, and optional live scope toggles for **Player**, **Target**, and **Focus** frames.
- **Castbar Spell Icons, Latency SafeZone & Uninterruptible Shield (`/brun` → Auras & Casts)**: Added framed `14×14` castbar **Spell Icons** (`showCastbarIcon`), live-toggleable Player **Latency** `SafeZone` + `ms` readout (`showCastbarLatency`, layered cleanly above cast fill), and secret-value safe **Uninterruptible Cast Shield** + silver border cues (`ShieldOverlay`), all previewed in `/brun test`.
- **Target & Focus Highlight Borders (`/brun` → Party)**: Added optional crisp white (`Target`) and warm gold (`Focus`) inner highlight borders across Party, Party Pets, and Raid frames (`showTargetHighlight`, secret-value safe via `SetAlphaFromBoolean`) with `/brun test` preview.
- **Out-of-Range / Offline Portrait Fallback**: Added automatic 2D Class Icon fallback inside `PortraitHolder` (desaturated when offline) whenever a unit portrait is out of visible range or disconnected, restoring the 3D model automatically on return.

### Fixed
- **Click-Cast Target & Unit Menu Routing**: Routed `target` and `menu` modified click bindings through child `SecureActionButtonTemplate` proxies (`useOnKeyDown = false`, `RegisterForClicks("AnyUp")`, `useparent-*`) so modified Target and Unit Menu clicks are no longer dropped by Blizzard's `SecureUnitButton_OnClick` `C_ClickBindings` check on Retail & Forever.
- **Portrait & Frame Badge Z-Order**: Anchored Player `CombatIndicator` and `RestingIndicator` to the outer `BOTTOMLEFT` of left-side `PortraitHolder` on `BadgeOverlay`, and moved top-edge unit badges (`LeaderIndicator`, `MasterLooterIndicator`, `AssistantIndicator`, `RaidRoleIndicator`, `RaidTargetIndicator`, `PhaseIndicator`) plus Party/Raid `GroupRoleIndicator`, `ReadyCheckIndicator`, `ResurrectIndicator`, and `SummonIndicator` onto `BadgeOverlay` above Health, Power, highlight borders, and party buff rows.

## v2.2.2

### Fixed
- **Forbidden Aura Widget Guard (`ApplyMedia`)**: Fixed `Attempt to access forbidden object` (`SetFont`) errors on protected oUF aura `FontString`s during live media updates, and hardened tracked statusbar, texture, health bar, dispel glow, castbar glow, and backdrop loops with `IsForbidden` + `pcall`.
- **Compact Raid Buff Timers**: Filtered `RaidHoTs` to `HELPFUL|PLAYER|RAID_IN_COMBAT` (excluding long out-of-combat buffs) and disabled overflowing duration/stack text on compact `RaidHoTs` and `RaidDebuffs` icons while keeping radial cooldown swipes.
- **Target Portrait PvP & Elite/Rare Badges**: Moved `PvPIndicator` and `ClassificationIndicator` onto a shared `BadgeOverlay` above Health, Power, and right-side portraits so Target badges no longer clip behind 3D portraits; stacked Rare/Elite cleanly at `BOTTOMRIGHT` when a faction or FFA PvP crest is shown; and applied compact badge sizing to `ToT` / `ToToT`.
- **Secret-Value & Media Path Hardening**: Added secret-value guards for `UnitDetailedThreatSituation` (`isTanking`), `GetUnitChargedPowerPoints`, `UnitNameFromGUID`, `ShouldFrameShow`, `siValue`/`brunhppp`, and `WOW_PROJECT_ID` detection; fixed case-sensitive `Interface\AddOns\...` paths with `.tga` extensions; converted `textures/pb4combo.tga` to uncompressed TGA (type 2); and used `Enum.SpellBookSpellBank.Player` in click-cast spellbook lookups.

## v2.2.1

### Fixed
- Guarded `SetModelAlpha` and `GetAlpha` on 3D `PlayerModel` portraits and out-of-combat fader transitions against secret values on tainted `SecureStateDriver` / range updates.

## v2.2.0

### Added
- **Per-Bar Textures & Fonts (`/brun` → Appearance)**: Configure independent live LibSharedMedia-3.0 textures and fonts for **Health**, **Mana / Power**, and **Castbars** alongside the global **Default** texture & font (with `Use Default (...)` inheritance).
- **Expanded LibCustomGlow-1.0 Styles & Tuning (`/brun` → Aggro & Threat)**: Added `Pixel Glow`, `Autocast`, `Button Glow`, `Proc Glow`, `Pixel + Badge`, and `Autocast + Badge` threat styles with live **Speed**, **Lines/Particles**, **Width**, **Autocast Scale**, and **Pixel Border Backing** controls, plus aspect-correct rectangular perimeter renderers for `Button Glow` and `Proc Glow` on wide frames and castbars.
- **Dispellable Debuff Glow (`/brun` → Auras & Casts)**: Added live `Off` / `Pixel` / `Button` / `Autocast` glows for class-dispellable debuffs using taint-free C++ textures and `AnimationGroup` animations.
- **Interruptible Castbar Glow (`/brun` → Auras & Casts)**: Added live enemy-only **Glow Interruptible Castbars** with configurable color swatch, style (`Pixel` / `Autocast` / `Button` / `Proc`), and border width (`1–3px`), excluding Player, Pet, Party, and friendly Target/Focus castbars.
- **Dedicated Party Pets Controls (`/brun` → Party)**: Added live `Width × Height` steppers, live dual-axis **X Gap & Y Offset** sliders (`partyPetSpacing` `-40..60 px`, `partyPetOffset` `-40..40 px`), and live `Name` / `Health` / `Threat` display toggles.
- **Per-Character Profiles & Sharing (`/brun` → Profiles)**: Added per-character profile storage (`oUF_BrunDB.Profiles` / `ProfileKeys`) with profile switching, creation, copying, deletion, and compressed `OUFBRUN2:` export/import strings powered by `LibSerialize` and `LibDeflate`.
- **Unit Frames, Class & Level Tags (`/brun` → General / Unit Frames / Colors)**: Added optional **Arena Frames (1–5)**, **Party Targets**, `[brunclass]` player class tag (`showPlayerClass` / `colorPlayerClass`), and live **Friendly Unit Level Color** customization.
- **Click-Casting & Automated Packaging**: Extracted modular click-casting into `oUF_BrunClickCast.lua`, added `README.md`, and configured CurseForge + GitHub Releases packaging via `BigWigsMods/packager@v2` (`.pkgmeta`, `embeds.xml`, `.github/workflows/release.yml`).

### Changed & Optimized
- Cached active profile resolution and 126-option default hydration (`EnsureProfileDB`, `ns.GetOptionsDB`, `ns.InvalidateProfileCache`) to eliminate per-event `DEFAULT_OPTIONS` loops in combat.
- Eliminated per-event string/table/closure allocations in threat glow, castbar glow, threat post-update, and out-of-combat fader hot paths.
- Disabled `frequentUpdates` on 3px raid power bars in `oUF_BrunRaid.lua` and localized/cached hot tag helpers in `oUF_BrunTags.lua`.
- Consolidated 41 layout/size/aura locals in `oUF_Brun.lua` into `local layout = { ... }`, reducing top-level file locals from `174` to `134`.
- Ignored non-runtime library test/doc directories (`LibDeflate/tests`, `LibSerialize/archive`, etc.) in `.pkgmeta`, trimming packaged archive size from ~3.8 MB to ~213 KB.

### Fixed
- Disabled `oUF-enableArenaPrep` on arena frames to prevent `oUF/units.lua:132` (`ARENA_PREP_OPPONENT_SPECIALIZATIONS`) Lua errors on WoW Forever.
- Avoided WoW Forever secret-value / `UntrustedLayoutScriptExecution` taint errors on intrinsic `Blizzard_AuraContainer` aura buttons.
- Switched Party Pet / Party Target health text from `[brunminushp]` to `[brunraid_status]` so health percentages display reliably at 100% HP, and added Party Pet `1–3` test threat previews in `/brun test`.
- Fixed trailing hyphen in `Character: <Name>-` on realm-less WoW Forever clients (with automatic migration of legacy `ProfileKeys`) and cleaned up `v@project-version@` header version display (`dev` in local builds, preventing double `vv` prefixes).

## v2.1.1
- Previous tagged release (`Settings Panel Redesign`, modular options/tags/raid grid, and party pet spacing).

# oUF: Brun Forever (`oUF_Brun`)

Clean, lightweight World of Warcraft unit frame layout built on **oUF 14.3+** for **WoW Forever** and **Retail** (`Interface: 120107, 120200, 16001`).

## Features
- **Unit Frames**: Player, Target, Target of Target (`ToT`), Target of Target's Target (`ToToT`), Pet, Focus, Focus Target, Boss `1–5`, Arena `1–5`, Party (`1–4` + Party Pets + Party Targets), an optional 8-group compact Raid grid, plus toggleable **Mana Regen / 5-Second Rule** and **Energy Tick** sparks.
- **Per-Unit Sizing**: Customize exact width and height (`px`) for every unit frame and swing bar, plus per-unit aura icon sizes, under `/brun` → **Sizing**.
- **Auras, Castbars & Highlights**:
  - Per-unit Buffs / Debuffs / Castbar matrix for Player, Target, Focus, Party, Pet, and Boss, with optional framed **Spell Icons**, Player castbar latency **`SafeZone`** (`ms`), and uninterruptible castbar shield & silver border cues.
  - Player debuff prioritization + optional desaturation of other players' debuffs, class-dispel highlights with optional animated debuff glows (`Pixel`, `Button`, `Autocast`), configurable **Glow Interruptible Castbars** (color swatch, style, width; enemy casts only), expiring timer color warnings (`<=10s` / `<=5s`), and Raid Private Auras & optional player HoT indicators.
- **Party & Raid**:
  - Dedicated **Party Pets** controls with live `Below` / `Right` / `Left` anchoring, live `Width × Height` steppers, live dual-axis **X Gap & Y Offset** sliders (`-40..60 px` / `-40..40 px`), and live `Name` / `Health` / `Threat` display toggles.
  - Optional crisp white **Target** & gold **Focus** highlight borders across Party, Party Pets, and Raid frames.
- **Nameplates (`oUF_BrunNameplates.lua`, optional)**:
  - Off-by-default world nameplates (`oUF:SpawnNamePlates`) matching `oUF_Brun`'s flat frame style, with live `/brun` → **Nameplates** controls for level, health %, threat coloring, Target/Focus highlight borders, width/height, player debuffs, castbars (with shield & interruptible glow), and non-target opacity dimming.
- **Click-Casting (`oUF_BrunClickCast.lua`)**:
  - Optional per-class HealKit-style click bindings on Party, Party Pets, and Raid frames (with optional expansion to `Player`, `Target`, and `Focus`), supporting `Left`, `Right`, `Middle`, `Btn 4`, `Btn 5` + single or combo modifiers (`Shift`, `Ctrl`, `Alt`, `Ctrl+Shift`, `Alt+Shift`, `Alt+Ctrl`), **`Custom Macro...`** scripts, and automatic conflict resolution.
  - Preserves Blizzard's unit menu (`Whisper`, `Uninvite`, `Trade`, `Inspect`) and targeting via secure fallback proxies.
  - Displays live unit tooltip click-cast hints (`Held Mod`, `Verbose`, or `Off`) with spell icons and modifier updates on hover.
- **Aggro & Threat**:
  - Live visual threat styles (`Border`, `Outer Glow`, `Tint`, `Badge`, `Glow + Badge`), plus **LibCustomGlow-1.0** styles (`Pixel Glow`, `Autocast`, `Button Glow`, `Proc Glow`, `Pixel + Badge`, `Autocast + Badge`) with live Speed, Lines/Particles, Width, Autocast Scale, and Pixel Border Backing controls.
  - Optional Target Threat % pill (`100%` tank scale or `110%`/`130%` raw pull threshold).
- **LibSharedMedia-3.0 & Visual Customization**:
  - Registers `oUF_Brun` statusbar, font, and border media into **LibSharedMedia-3.0** and supports Live Global Default Bar Textures & Fonts alongside independent **Health**, **Mana / Power**, and **Castbar** Texture & Font overrides, plus Font Outline, Font Size Adjust, Health Bar Opacity, Frame Border Size (`1–3px`), and Smooth Bar Transitions (`ExponentialEaseOut`).
- **Per-Character Profiles & Sharing**:
  - Save separate profiles (e.g., Healer vs. DPS), copy between profiles, or share layouts with compressed `OUFBRUN2:` Export/Import strings powered by **LibSerialize** + **LibDeflate**.
- **Minimap / Addon Compartment / DataBroker Launcher**:
  - Managed by **LibDataBroker-1.1** and **LibDBIcon-1.0** with independent `/brun` → **General** Quick Access toggles for **Minimap Icon**, **Addon Compartment** (Retail & Forever), **LDB Feed**, or completely hidden (`/brun` is always available).
- **Full `/brun test` Mode**:
  - Solo-friendly live preview for Party, Party Pets, Party Targets, Raid grid (up to 40 units), Boss/Arena frames, solo hidden frames, simulated castbars, debuffs, HoTs, and threat tiers.

## Slash Commands & Controls
- `/brun` or `/oufbrun` — Open settings window (or left-click minimap `B` icon).
- `/brun move` / `/brun unlock` — Unlock drag movers (right-click a mover to reset its anchor, or right-click minimap `B` icon; also integrates with Blizzard Edit Mode).
- `/brun test` — Toggle live frame preview mode (or middle-click minimap `B` icon).

## Installation
1. Ensure **[oUF](https://github.com/oUF-wow/oUF)** (14.3+) is installed in `Interface/AddOns/oUF`.
2. Install via CurseForge App or extract `oUF_Brun` from the GitHub release zip into `Interface/AddOns/oUF_Brun` (all WoWAce libraries — `LibStub`, `CallbackHandler-1.0`, `LibSharedMedia-3.0`, `LibDataBroker-1.1`, `LibDBIcon-1.0`, `LibCustomGlow-1.0`, `LibSerialize`, `LibDeflate` — are automatically embedded into release zips via [.pkgmeta](.pkgmeta) and [embeds.xml](embeds.xml), with `-nolib` builds supported via `OptionalDeps`).
3. Optional: install `SharedMedia` for additional community textures and fonts.

## CurseForge & Release Publishing
Releases are built and published automatically on tag push (`v*`) by [.github/workflows/release.yml](.github/workflows/release.yml) using `BigWigsMods/packager@v2`:
- **`CF_API_KEY`** *(Repository Secret)*: CurseForge API token with upload permissions.
- **`CF_PROJECT_ID`** *(Repository Variable, or `## X-Curse-Project-ID:` in `oUF_Brun.toc`)*: Numeric CurseForge project ID so releases upload to CurseForge alongside GitHub Releases.

## License
MIT License — see [LICENSE](LICENSE).

# oUF_Brun Repository Guidelines

Apply these project rules when working in `oUF_Brun` (`.lua`, `.toc`, `.pkgmeta`, release files). Where these rules conflict with the global `wow-addon-dev` plugin (`rules/AGENTS.md`), this file takes precedence.

## Target Clients

- Supported clients: **Retail** (`120107`, `120200`) and **Forever** (`16001`) only (`AllowLoadGameType: standard, camelot`).
- Classic progression (`classic`) is out of scope unless explicitly requested.
- Maintain a single multi-interface TOC (`oUF_Brun.toc`, CurseForge project `1795110`).

## Codebase Map

- `oUF_BrunTags.lua` — custom oUF tags
- `oUF_BrunOptions.lua` — `/brun` configuration UI, profile management, export/import
- `oUF_BrunClickCast.lua` — click-cast bindings
- `oUF_Brun.lua` — core oUF 14.3+ layout, unit frames, fader, portraits, castbars, auras
- `oUF_BrunRaid.lua` — raid frames
- `oUF_BrunNameplates.lua` — optional world nameplates (`oUF:SpawnNamePlates`)
- SavedVariables: `oUF_BrunDB`; RequiredDeps: `oUF`; OptionalDeps/embeds managed via `embeds.xml` + `.pkgmeta`.

## Code & Packaging Invariants

- **Lua 5.1 local budget**: Keep top-level `local` count well under 200 per file (especially in `oUF_Brun.lua`).
- **Line endings**: Enforce LF (`\n`, `CRLF=0`) on all tracked files.
- **API & secret-value checks**: Verify Retail and Forever API signatures and `SecretArguments` / `SecretReturns` annotations with `wow-api-index`:
  `node "F:\Github\WoWAddonAPIAgents\plugins\wow-addon-dev\skills\wow-api-index\scripts\query.mjs" all <Symbol> --compact`
  Always guard secret values (`issecretvalue`) on tainted, combat, range, or `SecureStateDriver` paths.
- **Packaging**: Never commit `Libs/` or `*.zip` (gitignored). Releases are packaged automatically by `.github/workflows/release.yml` via `BigWigsMods/packager@v2` on `v*` tag push using `CHANGELOG.md` and `.pkgmeta`.

## Plugin Scope Overrides

- Do **not** require or prompt for controller/gamepad support (`wow-controller-support`), localization (`LOCALIZATION.md`), Blizzard Settings panel integration (`wow-api-settings-system`), pre-edit UI mock-ups, or UIForever/Witchcraft gates unless explicitly requested by the user. (`oUF_Brun` uses its own `/brun` options UI and English strings.)
- Continue using `wow-api-index`, `wow-client-targets`, `wow-api-lua-environment`, `wow-api-unit-player`, `wow-api-widget`, `wow-api-events`, and `wow-api-combat` for API verification, and clearly distinguish static checks from in-game client validation.

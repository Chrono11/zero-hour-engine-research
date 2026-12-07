# Zero Hour engine comparison

Research notes on open *Command & Conquer: Generals — Zero Hour* engines, written for a large total-conversion mod based on Rise of the Reds 1.86. The practical question is late-game memory and stability, ideally on a 64-bit build that still loads mods.

**Last checked:** 7 Dec 2026, Australia/Perth (UTC+8).

The claims below were re-checked against current upstream: public GitHub issue, pull request, release and commit pages, raw source at the commits listed at the end, and the PE headers of official release zips. The executables were not run, and this mod was not tested on any of these builds.

## Verdict

As of this check, two projects ship a modded 64-bit Zero Hour on Windows. [GeneralsX 1.0.10](https://github.com/fbraz3/GeneralsX/releases/tag/1.0.10) is the first to try: the Windows zip's `GeneralsXZH.exe` is PE32+ / amd64, and the project still supports `-mod`. [GZH Neo](https://github.com/gzhneo/Game) [v2.0-alpha-3](https://github.com/gzhneo/Game/releases/tag/v2.0-alpha-3) is the other shipped option: early alpha, Direct3D 11 with optional Vulkan, Windows 10/11 x64 with AVX2, and `-mod` for folders or `.big`/`.zip` archives, according to its README. Neither has been late-game tested here with a large Rise of the Reds-based mod. The GZH Neo setup was not downloaded or run, so its exe was not PE-checked.

[TheSuperHackers/GeneralsGameCode](https://github.com/TheSuperHackers/GeneralsGameCode) remains the main community tree, and the long-term place to contribute retail-compatible engine work. Its official weekly build is still 32-bit and not Large Address Aware. A 64-bit port is [issue #473](https://github.com/TheSuperHackers/GeneralsGameCode/issues/473) (open). Complete `-mod` layering is [issue #3022](https://github.com/TheSuperHackers/GeneralsGameCode/issues/3022) (open).

[Zero Hour Reforged](https://github.com/olcayseygan/CnCGeneralsZH-Reforged) is already 64-bit, but the maintainer removed mod loading in [v3.7.0](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/releases/tag/v3.7.0) and later closed [issue #228](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/issues/228) as not planned.

## 1. The codebases

These notes are not legal advice. Read each project's licence yourself.

### electronicarts/CnC_Generals_Zero_Hour

The 2025 source release. The repo is archived. Last push: 28 Feb 2025, 01:35 AWST. Licence: GPL-3.0-or-later with Electronic Arts' additional terms, same structure as the forks below. Permalink used in earlier notes, still valid: [`0a05454`](https://github.com/electronicarts/CnC_Generals_Zero_Hour/tree/0a05454).

### TheSuperHackers/GeneralsGameCode (TSH)

A community fork of the EA tree. The README says the initial goal is to fix bugs while staying compatible with retail Generals 1.08 and Zero Hour 1.04 ([README](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/README.md)).

- Licence: [LICENSE.md](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/LICENSE.md) line 1 (`SPDX-License-Identifier: GPL-3.0-or-later`); lines 3–5 point to additional terms at the bottom, which start at line 603.
- Latest release: [weekly-2026-12-04](https://github.com/TheSuperHackers/GeneralsGameCode/releases/tag/weekly-2026-12-04), published 5 Dec 2026, 01:38 AWST.
- `main` at this check: [`cd06071`](https://github.com/TheSuperHackers/GeneralsGameCode/commit/cd060711d482ab25584bd1d93645784508df9456) (7 Dec 2026, 05:18 AWST).

### fbraz3/GeneralsX

A fork of TSH. Official releases cover macOS, Linux and Windows. The project claims retail campaign, skirmish, replay and community-mod support in its [README](https://github.com/fbraz3/GeneralsX/blob/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3/README.md) (the "100% Retail Compatibility" line). That is the project's claim; it was not independently verified here for 1.0.10.

- Latest release: [1.0.10](https://github.com/fbraz3/GeneralsX/releases/tag/1.0.10), published 6 Dec 2026, 02:49 AWST. Release notes list a native Windows 64-bit build ([PR #459](https://github.com/fbraz3/GeneralsX/pull/459)), a first-wins `-mod` archive-order fix ([PR #469](https://github.com/fbraz3/GeneralsX/pull/469)), and a sync from TSH through 4 Dec 2026 ([PR #477](https://github.com/fbraz3/GeneralsX/pull/477)). Windows graphics in that release are described as d3d8to9 on Direct3D 9, with SDL3, MiniAudio and FFmpeg.
- `main` at this check: [`cb9a4f6`](https://github.com/fbraz3/GeneralsX/commit/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3) (7 Dec 2026, 10:01 AWST), which is after the 1.0.10 tag.

### gzhneo/Game (GZH Neo)

A 64-bit project built from EA's GPL source release, not from TSH. The GitHub repo is not marked as a fork of the EA tree, but the [README](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md) and [repo description](https://github.com/gzhneo/Game) say it is built from that source. Licence: GNU GPL v3 with additional terms, like the EA release ([README lines 209–210](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L209)).

- C++20, 64-bit only ([README lines 9–10 and 46](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L9)). Direct3D 11 is the default renderer; Vulkan 1.3 is optional (`-vulkan` or a checkbox) ([line 63](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L63)).
- System requirement: Windows 10 (64-bit) or Windows 11, x86-64 with AVX2. Without AVX2 the game exits with a message ([lines 100–101 and 169](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L100)).
- Mods, in the project's own words: they "load as folders, `.big` or `.zip` archives (`-mod`) and can be switched on, off and ordered in the options menu" ([line 51](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L51)). That claim was not independently tested here.
- Not retail-compatible: "network games, replays and saved games only work between identical GZH Neo builds" because it uses SSE floating point instead of the 2003 compiler's x87 arithmetic ([lines 162–163](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L162)).
- Latest release: early-alpha [v2.0-alpha-3](https://github.com/gzhneo/Game/releases/tag/v2.0-alpha-3), a prerelease published 21 Nov 2026, 18:04 AWST, tagged at [`149653d`](https://github.com/gzhneo/Game/commit/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f). Assets include `GZHNeo-2.0-alpha-3-Setup.exe` and `SHA256SUMS.txt`. That commit was still the tip of `main` at this check. The setup was not downloaded or run.

### olcayseygan/CnCGeneralsZH-Reforged (ZHR)

A fork of the EA tree, not of TSH. 64-bit, with a D3D11 renderer. Created 25 Feb 2026, 01:45 AWST.

- Licence: [LICENSE.md](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/LICENSE.md), same GPL-3.0-or-later plus EA additional terms pattern.
- Latest release: [v4.5.2](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/releases/tag/v4.5.2), published 30 Nov 2026, 14:24 AWST.
- `main` at this check: [`cce8b70`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/commit/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4) (6 Dec 2026, 02:19 AWST). GitHub's compare view shows `main` is [1,773 commits ahead of `v4.0.0`, 0 behind](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/compare/v4.0.0...main). Mid-November notes had this gap at about 809 commits.

### Other trees, in brief

- [Andreas-W/GeneralsGameCode_Modding](https://github.com/Andreas-W/GeneralsGameCode_Modding) is still active (last push 7 Dec 2026, 03:05 AWST). It is a small, specialist tree, not a drop-in 64-bit Windows + mods solution.
- [rennerdo30/ZeroHourReloaded](https://github.com/rennerdo30/ZeroHourReloaded) is a fork of TheSuperHackers, created 25 Nov 2026, 05:29 AWST. Its [README](https://github.com/rennerdo30/ZeroHourReloaded/blob/main/README.md) describes a native 64-bit (`x64`) Vulkan 1.3 / SDL3 / FFmpeg engine. There were no GitHub releases at this check, and the README does not say how mods load. Watch only.
- [TheAssemblyArmada/Thyme](https://github.com/TheAssemblyArmada/Thyme) is archived (last push 31 Oct 2024, 15:40 AWST), licence GPL-2.0. Not a practical target for this work.

## 2. How mods load

Retail Zero Hour, and TSH after it, load `GameData.ini` *before* mounting `-mod` content. A mod's own `GameData.ini` is therefore ignored unless it is shipped as a loose file or inside an archive that is already mounted. TSH still does it this way on current `main`:

- [`GameEngine.cpp` line 439](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/GeneralsMD/Code/GameEngine/Source/Common/GameEngine.cpp#L439) loads `Data\INI\GameData`.
- Lines 457–459 then call `parseCommandLineForEngineInit()` and `TheArchiveFileSystem->loadMods()`.
- `-mod` is registered in [`CommandLine.cpp` line 1212](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/Core/GameEngine/Source/Common/CommandLine.cpp#L1212), handled by `parseMod` at [line 1087](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/Core/GameEngine/Source/Common/CommandLine.cpp#L1087).
- `loadMods()` in [`BIGFileSystem.cpp` lines 266–289](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/Core/GameEngine/Source/Common/System/BIGFileSystem.cpp#L266) opens the `-mod` BIG and/or directory and calls `loadIntoDirectoryTree(..., TRUE)` (overwrite on).

That load order is what [issue #3022](https://github.com/TheSuperHackers/GeneralsGameCode/issues/3022) is about. The issue is still open. It was opened 28 Jul 2026, 06:49 AWST, and was last updated 15 Sep 2026. Related open work: [PR #3534](https://github.com/TheSuperHackers/GeneralsGameCode/pull/3534) (`-dataDir`), last updated 1 Dec 2026, 01:10 AWST.

GeneralsX mounts mods *before* `GameData.ini`. On current `main`, [`GameEngine.cpp` lines 458–463](https://github.com/fbraz3/GeneralsX/blob/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3/GeneralsMD/Code/GameEngine/Source/Common/GameEngine.cpp#L458) call `parseCommandLineForModInit()` and `loadMods()`, then load `GameData`. The comment on line 458 states the reason: otherwise the mod's `GameData.ini` is ignored.

Loose files still beat archives on TSH. [`FileSystem.cpp` lines 217–253](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/Core/GameEngine/Source/Common/System/FileSystem.cpp#L217) try `TheLocalFileSystem` first and only then `TheArchiveFileSystem`.

[PR #3571](https://github.com/TheSuperHackers/GeneralsGameCode/pull/3571) (archive overwrite / `lower_bound`, so an overwriting archive is placed first) was merged 6 Dec 2026, 18:14 AWST. That is after [weekly-2026-12-04](https://github.com/TheSuperHackers/GeneralsGameCode/releases/tag/weekly-2026-12-04), so it is on `main` and not in the latest weekly zip. GeneralsX 1.0.10 already includes a first-wins `-mod` archive-order fix ([PR #469](https://github.com/fbraz3/GeneralsX/pull/469)). Open [PR #3716](https://github.com/TheSuperHackers/GeneralsGameCode/pull/3716) would double pathfinding resources to help with large or complex maps (updated 5 Dec 2026, 18:08 AWST).

Modders often prefix `.big` names with `!` so they sort ahead of official archives. The current directory-listing sort was not re-verified in this check, so treat that as a community convention, not a cited line of current code.

### Reforged removed this path

Two commits in v3.7.0 took `-mod` / `-modpatch` / `-modfactions` out:

- [`29982d6`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/commit/29982d62c2a316744ce734dcfd9e5ce49ec70401) (4 Nov 2026, 16:29 AWST): +131 / −615 in 26 files.
- [`7d22629`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/commit/7d2262990b66070974f4ca89fc8176ea2fa5185e) (4 Nov 2026, 18:17 AWST): +417 / −4,095 in 120 files. The commit message confirms removal of the mod command-line flags.

[v3.7.0](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/releases/tag/v3.7.0) was published 4 Nov 2026, 18:54 AWST. The notes say the build no longer takes `-mod`, `-modpatch` or `-modfactions`. The changelog heading "No more mods" is at [CHANGELOG.md line 1829](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/CHANGELOG.md#L1829) on current `main`.

[Issue #228](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/issues/228) is still closed as not planned (last updated 21 Nov 2026, 08:47 AWST). The maintainer said mod and add-on loading was removed on purpose in 3.x so every player runs the same files and online games stay compatible, and that the launcher stays closed source.

## 3. Limits that matter for a large total conversion

| Limit | TSH `main` (`cd06071`) | GeneralsX `main` (`cb9a4f6`) | Reforged `main` (`cce8b70`) |
|---|---|---|---|
| `UPGRADE_MAX_COUNT` | 512, [`Upgrade.h` line 57](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/GeneralsMD/Code/GameEngine/Include/Common/Upgrade.h#L57) (comment: retail Generals was 64, Zero Hour 128) | 512, [same path](https://github.com/fbraz3/GeneralsX/blob/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3/GeneralsMD/Code/GameEngine/Include/Common/Upgrade.h#L57) | 1024, [`Upgrade.h` line 62](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/GeneralsMD/Code/GameEngine/Include/Common/Upgrade.h#L62) |
| `MAX_PLAYER_COUNT` | 16, [`GameCommon.h` line 108](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/Core/GameEngine/Include/Common/GameCommon.h#L108) | 16, [`GameCommon.h` line 137](https://github.com/fbraz3/GeneralsX/blob/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3/Core/GameEngine/Include/Common/GameCommon.h#L137) | 48, [`GameCommon.h` line 566](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/GeneralsMD/Code/GameEngine/Include/Common/GameCommon.h#L566) |

A large Rise of the Reds-based mod can exceed retail upgrade and player counts. TSH's 512 / 16 is already well above stock Zero Hour; whether it is enough depends on the mod, and was not re-counted from mod data for this public note.

Other TSH command-line flags still present, for completeness: `-fps` at [CommandLine.cpp line 1310](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/Core/GameEngine/Source/Common/CommandLine.cpp#L1310), `-noFPSLimit` at [line 1344](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/Core/GameEngine/Source/Common/CommandLine.cpp#L1344).

[PR #3356](https://github.com/TheSuperHackers/GeneralsGameCode/pull/3356) (INI and savegame bounds checks) is still open, last updated 19 Nov 2026.

## 4. 64-bit and Large Address Aware

### TSH weekly: still 32-bit, LAA off

`generalszh.exe` from the [weekly-2026-12-04](https://github.com/TheSuperHackers/GeneralsGameCode/releases/tag/weekly-2026-12-04) Windows zip has PE machine `0x14c` (i386), PE32, `IMAGE_FILE_LARGE_ADDRESS_AWARE` (0x0020) clear. The exe was not run.

A GitHub code search for `LARGEADDRESSAWARE` on the default branch returned no hits. [CMakePresets.json](https://github.com/TheSuperHackers/GeneralsGameCode/blob/cd060711d482ab25584bd1d93645784508df9456/CMakePresets.json) still sets `"architecture": "Win32"` (lines 94–95 and 129–130). There is no x64 preset. `cmake/dx8.cmake` is still in the tree.

[Issue #473](https://github.com/TheSuperHackers/GeneralsGameCode/issues/473), "Upgrade Generals and Zero Hour to x64", is still open. Its checklist items remain unchecked. Last issue update: 20 Jul 2026, 01:43 AWST.

Setting the LAA bit on that 32-bit exe would be a possible short-term memory step. It has not been tested here, and upstream does not set it.

### GeneralsX 1.0.10: Windows x64 now ships

This is the main change since mid-November 2026, when GeneralsX was 64-bit only on Linux and macOS and the Windows build was x86.

- Official notes for [1.0.10](https://github.com/fbraz3/GeneralsX/releases/tag/1.0.10) describe a native Windows 64-bit build (PR #459).
- The Windows workflow configures MSVC x64 and the `win64` preset ([`build-windows.yml` lines 18–19, 55–58, 124](https://github.com/fbraz3/GeneralsX/blob/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3/.github/workflows/build-windows.yml#L18)).
- [`CMakePresets.json` lines 161–167](https://github.com/fbraz3/GeneralsX/blob/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3/CMakePresets.json#L161) define the `win64` preset (`"architecture": "x64"`, MSVC, SDL3, MiniAudio, FFmpeg, d3d8to9). Linux still has `linux64-deploy`; macOS still has `macos-vulkan`. Older `Win32` presets are still in the same file (lines 96–97, 131–132); the official Windows release and CI use `win64`.
- PE header of `GeneralsXZH.exe` in `Windows-GeneralsXZH.zip` from 1.0.10: machine `0x8664` (amd64), PE32+. The exe was not run.

Linux and macOS builds were already 64-bit before this release.

### Reforged: already 64-bit

The game target no longer passes `/LARGEADDRESSAWARE`, because that flag was a 32-bit 4 GB ceiling and "the ceiling it was working against does not exist in this build" ([`CMakeLists.txt` lines 2092–2094](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/GeneralsMD/Code/CMakeLists.txt#L2092)). The `test_wwlib` unit test still links `/LARGEADDRESSAWARE` ([lines 2641–2642](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/GeneralsMD/Code/CMakeLists.txt#L2641)); the comment above it still talks about `generals.exe` being linked that way, which is stale relative to lines 2092–2094.

## 5. Port options

1. **Try GeneralsX 1.0.10's Windows x64 build first.** Ship the mod as `!`-prefixed `.big` archives and/or `-mod`. Because GeneralsX mounts `-mod` before `GameData.ini`, a mod `GameData.ini` inside that archive should apply. Measure memory and stability in a large late-game match. Don't assume a given total conversion just works: no such test is in these notes.
2. **GZH Neo v2.0-alpha-3 is the other shipped Windows x64 + mods build.** Early alpha, AVX2 required, and not retail-compatible for online play, replays or saves. Mod loading is as the project describes it (folders, `.big`/`.zip`, `-mod`, options-menu order); that has not been tested here with a large Rise of the Reds-based mod, and the setup was not run.
3. **Use TSH's official weekly `generalszh.exe` for retail-compatible 32-bit play, and for contributing upstream.** Ship the mod as `!` BIGs or loose files until [#3022](https://github.com/TheSuperHackers/GeneralsGameCode/issues/3022) lands. Watch or contribute to [#473](https://github.com/TheSuperHackers/GeneralsGameCode/issues/473). This is still the best long-term home for retail-CRC engine work.
4. **Forking Reforged to restore `-mod` is a last resort.** The removal was deliberate ([#228](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/issues/228)). `main` is 1,773 commits past `v4.0.0`. A total conversion would also need the hard-coded `*Reforged.ini` overlays gated off, and would need a pinned tag rather than tracking `main` blind. See the next section.

## 6. Forking Reforged, if it comes to that

Pin a release tag. Do not treat `main` as a stable base. As of this check it is [1,773 commits ahead of `v4.0.0`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/compare/v4.0.0...main).

In mid-November 2026, reverting [`7d22629`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/commit/7d2262990b66070974f4ca89fc8176ea2fa5185e) and [`29982d6`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/commit/29982d62c2a316744ce734dcfd9e5ce49ec70401) on tag `v4.0.0` conflicted in 6 files, about 133 lines. A separate attempt on `main` as it stood then (commit `2788b25`) conflicted in 14 files. Those conflict counts were not re-run on current `main`, and they are not a claim that a revert builds or runs.

### Hard-coded `*Reforged.ini` overlays

Current `main` still force-loads a set of Reforged INI files from [`GameEngine.cpp`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/GeneralsMD/Code/GameEngine/Source/Common/GameEngine.cpp). The list is longer than the 12 files counted in mid-November (that count was at `2788b25`). On `cce8b70` the loads are:

Science, Multiplayer, Rank, PlayerTemplate, FXList, Weapon, TurkiyeWeapon, ObjectCreationList, SpecialPower, Balance, Fixes, Turkiye, Talents, Apocalypse, Aod, Upgrade, Skins, and AIData, each as a `*Reforged.ini`, at [lines 1359–1511](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/GeneralsMD/Code/GameEngine/Source/Common/GameEngine.cpp#L1359). `CommandSetReforged.ini` is checksummed at [line 1574](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/GeneralsMD/Code/GameEngine/Source/Common/GameEngine.cpp#L1574). A total conversion would need these gated off or replaced.

### Game speed

Mid-November notes said every network game was forced to 1.5×. That is out of date. Current [CHANGELOG.md](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/CHANGELOG.md) describes a selectable 1.0× / 1.25× / 1.5× / 2.0× box. Skirmish starts at 1.5× ([around line 1214](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/CHANGELOG.md#L1214)). Custom online rooms start at 1.5×; LAN opens at 1.0× until the host picks another speed; ranked Quick Match is 1.0× unless both players agree to go faster ([around lines 1093 and 1217](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/blob/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4/CHANGELOG.md#L1093)).

### DXT3 textures

Missing DXT3 decoding was documented in [PR #98](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/pull/98) (October 2026, in the context of the ShockWave mod). Whether a later Reforged version added decoding was not re-checked. Treat current DXT3 support as **unverified**.

## Sources (commits used for file citations)

| Tree | Commit | Time (AWST) |
|---|---|---|
| TheSuperHackers/GeneralsGameCode `main` | [`cd060711d482ab25584bd1d93645784508df9456`](https://github.com/TheSuperHackers/GeneralsGameCode/commit/cd060711d482ab25584bd1d93645784508df9456) | 7 Dec 2026, 05:18 |
| fbraz3/GeneralsX `main` | [`cb9a4f65729d92784f7551ec0a20bb0e741bd2c3`](https://github.com/fbraz3/GeneralsX/commit/cb9a4f65729d92784f7551ec0a20bb0e741bd2c3) | 7 Dec 2026, 10:01 |
| olcayseygan/CnCGeneralsZH-Reforged `main` | [`cce8b70fa0a9559f38d25c42538c9f1ac849f1c4`](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/commit/cce8b70fa0a9559f38d25c42538c9f1ac849f1c4) | 6 Dec 2026, 02:19 |
| gzhneo/Game `main` / v2.0-alpha-3 | [`149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f`](https://github.com/gzhneo/Game/commit/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f) | 21 Nov 2026, 16:35 (commit); release 18:04 |

Times that came from GitHub as UTC were converted to Australia/Perth (UTC+8).

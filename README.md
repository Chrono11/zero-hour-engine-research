# Zero Hour open-engine research

Research notes on running a large *Command & Conquer: Generals — Zero Hour* mod, based on Rise of the Reds 1.86, in huge late-game matches on a stable engine, ideally 64-bit.

This repo is research only. The work is on the back burner. It is not a fork, a patch, or a redistributable game, and it does not include any game data or other authors' assets. You need your own legal copy of Zero Hour to run any of the engines below.

The problem is late-game memory and stability on huge maps with a large total-conversion mod. The 2003 Windows exe is 32-bit. A 64-bit build that still loads mods would give the most headroom; a 32-bit build with the Large Address Aware flag would be a smaller step.

**Last checked:** 7 Dec 2026, Australia/Perth (UTC+8).

## Current verdict

- **[GeneralsX](https://github.com/fbraz3/GeneralsX) 1.0.10** (published 6 Dec 2026, 02:49 AWST) ships a native Windows x64 Zero Hour build, and it still supports mods. The PE header of `GeneralsXZH.exe` in [`Windows-GeneralsXZH.zip`](https://github.com/fbraz3/GeneralsX/releases/tag/1.0.10) is machine `0x8664` (amd64), PE32+. Linux and macOS builds were already 64-bit. These notes do not include a late-game stress test of a large Rise of the Reds-based mod on that build. This is the first option to try.
- **[GZH Neo](https://github.com/gzhneo/Game)** is the other shipped option for a modded 64-bit Zero Hour on Windows. It is built from EA's GPL source as a 64-bit project, with Direct3D 11 and optional Vulkan, targeting Windows 10/11 x64 with AVX2 ([README](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md) lines 9–10, 46, 63, 100–101). The README says mods load as folders or `.big`/`.zip` archives via `-mod` and can be enabled, disabled and reordered in the options menu ([line 51](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L51)). Latest release is early-alpha [v2.0-alpha-3](https://github.com/gzhneo/Game/releases/tag/v2.0-alpha-3) (prerelease, published 21 Nov 2026, 18:04 AWST), with a Windows setup and `SHA256SUMS.txt`. Network games, replays and saves are not retail-compatible; they only work between identical GZH Neo builds ([README lines 162–163](https://github.com/gzhneo/Game/blob/149653d2f5f0f998b0cb9b4f2483b2bbd0a9e25f/README.md#L162)). The setup was not downloaded or run, and a Rise of the Reds-based mod has not been tested on it.
- **[TheSuperHackers/GeneralsGameCode](https://github.com/TheSuperHackers/GeneralsGameCode)** is still the main community tree, and the long-term place to contribute engine work. Its official weekly build is 32-bit and not Large Address Aware. `generalszh.exe` in [`weekly-2026-12-04`](https://github.com/TheSuperHackers/GeneralsGameCode/releases/tag/weekly-2026-12-04) is machine `0x14c` (i386), LAA bit clear. A 64-bit port is [issue #473](https://github.com/TheSuperHackers/GeneralsGameCode/issues/473) (open). Complete `-mod` layering is [issue #3022](https://github.com/TheSuperHackers/GeneralsGameCode/issues/3022) (open). [PR #3571](https://github.com/TheSuperHackers/GeneralsGameCode/pull/3571) (archive overwrite uses `lower_bound` so an overwriting archive is placed first) merged 6 Dec 2026, 18:14 AWST, after the latest weekly zip, so it is on `main` only. Open [PR #3716](https://github.com/TheSuperHackers/GeneralsGameCode/pull/3716) would double pathfinding resources for large or complex maps (updated 5 Dec 2026, 18:08 AWST).
- **[Zero Hour Reforged](https://github.com/olcayseygan/CnCGeneralsZH-Reforged)** is 64-bit with a D3D11 renderer, but the maintainer removed mod loading in [v3.7.0](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/releases/tag/v3.7.0) and later closed add-on request [#228](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/issues/228) as not planned. Latest release: [v4.5.2](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/releases/tag/v4.5.2).
- **[ZeroHourReloaded](https://github.com/rennerdo30/ZeroHourReloaded)** is a fork of TheSuperHackers, created 25 Nov 2026, 05:29 AWST. Its README describes a native 64-bit Vulkan 1.3 / SDL3 engine. There are no releases, and the README does not state how mods load. Watch only.

## Port plan

1. **Try GeneralsX 1.0.10's Windows x64 build first**, with the mod as `!`-prefixed `.big` archives and/or `-mod`. GeneralsX mounts `-mod` before `GameData.ini`. Measure memory and stability in a large late-game match. Don't assume a given total conversion just works.
2. **GZH Neo v2.0-alpha-3 is the other shipped Windows x64 + mods build to try**, once there is time. It is early alpha, needs AVX2, and is not retail-compatible for online play, replays or saves. Same caution: it has not been tested with a large Rise of the Reds-based mod.
3. **For retail-compatible 32-bit play, or to contribute upstream**, use TheSuperHackers' VC6 weekly `generalszh.exe`. Ship the mod as `!` BIGs or loose files until [#3022](https://github.com/TheSuperHackers/GeneralsGameCode/issues/3022) lands. Setting the LAA bit on that 32-bit exe is a possible short-term memory step; it has not been tested here, and upstream does not set it.
4. **Forking Reforged to restore `-mod` is a last resort.** The removal was deliberate. As of this check, `main` is 1,773 commits ahead of `v4.0.0`. A total conversion would also need the hard-coded `*Reforged.ini` overlays gated off. See the comparison doc.

## What's tracked

- TSH [issue #473](https://github.com/TheSuperHackers/GeneralsGameCode/issues/473) (64-bit) and [issue #3022](https://github.com/TheSuperHackers/GeneralsGameCode/issues/3022) (`-mod` layering)
- Reforged [issue #228](https://github.com/olcayseygan/CnCGeneralsZH-Reforged/issues/228) (add-on loading; closed as not planned)
- Latest releases of TSH, GeneralsX and Reforged

`check-upstream.sh` snapshots those six endpoints from the public GitHub API and diffs them against the previous snapshot. GZH Neo and ZeroHourReloaded are watched in the wider search, not yet in the weekly script.

## Status

Research only. On the back burner.

## Docs

- [engine-comparison.md](engine-comparison.md) — how mod loading works on each codebase, 64-bit status, and the Reforged fork path
- [check-upstream.sh](check-upstream.sh) — the tracker script

## Licence

- Documentation (`README.md`, `engine-comparison.md`): [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). See [LICENSE-docs.md](LICENSE-docs.md).
- `check-upstream.sh`: [MIT](LICENSE).

These notes are not legal advice. The engines themselves are GPL-3.0-or-later with Electronic Arts' additional terms. This repo does not contain their source.

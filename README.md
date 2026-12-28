# NerveDeck plug-in for Lightroom Classic

[![Release build](https://github.com/NerveDeck/nervedeck-lightroom-companion/actions/workflows/release.yml/badge.svg)](https://github.com/NerveDeck/nervedeck-lightroom-companion/actions/workflows/release.yml)
[![Release](https://img.shields.io/github/v/release/NerveDeck/nervedeck-lightroom-companion?display_name=tag)](https://github.com/NerveDeck/nervedeck-lightroom-companion/releases)
[![Downloads](https://img.shields.io/github/downloads/NerveDeck/nervedeck-lightroom-companion/total)](https://github.com/NerveDeck/nervedeck-lightroom-companion/releases)
[![License](https://img.shields.io/badge/license-AGPL--3.0-blue)](LICENSE)
[![Stars](https://img.shields.io/github/stars/NerveDeck/nervedeck-lightroom-companion?style=flat)](https://github.com/NerveDeck/nervedeck-lightroom-companion/stargazers)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-buy_me_a_coffee-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/codewrath)
[![GitHub Sponsors](https://img.shields.io/badge/GitHub_Sponsors-sponsor-EA4AAA?logo=githubsponsors&logoColor=white)](https://github.com/sponsors/HarshalKudale)

A Lightroom Classic plug-in (`NerveDeck.lrplugin`) that lets the
[NerveDeck](https://github.com/NerveDeck/nervedeck) **Lightroom Classic** plugin control Lightroom
through the Lightroom Classic SDK, instead of sending keyboard shortcuts. Turn a dial to move any
Develop slider and see its value on the tile; press keys to switch modules, step through photos,
flag, rate, label, rotate, copy / paste settings, auto tone and undo.

Works with Lightroom Classic 10 and newer on Windows and macOS.

## Install

1. In NerveDeck, install the **Lightroom Classic** plugin (Get Plugins) and run its setup. With
   *Install the NerveDeck plug-in* ticked, setup downloads `NerveDeck.lrplugin.zip` from this repo's
   latest [release](https://github.com/NerveDeck/nervedeck-lightroom-companion/releases) and unpacks
   it into Lightroom's **Modules** folder, where Lightroom loads plug-ins by itself at start-up:
   - Windows: `%APPDATA%\Adobe\Lightroom\Modules`
   - macOS: `~/Library/Application Support/Adobe/Lightroom/Modules`

   **Or by hand:** download `NerveDeck.lrplugin.zip` from a release, unzip it into a folder that
   stays (not Downloads), and in Lightroom choose **File ▸ Plug-in Manager ▸ Add** and pick the
   `NerveDeck.lrplugin` folder. (A plug-in in the Modules folder shows in Plug-in Manager too, but
   can only be disabled there, not removed.)
2. Restart Lightroom Classic.
3. When NerveDeck links the first time, Lightroom asks **Allow NerveDeck to control Lightroom
   Classic?** Click **Allow**.

**File ▸ Plug-in Manager ▸ NerveDeck** shows whether NerveDeck is linked, the two ports, and
**Forget NerveDeck**.

## How NerveDeck and Lightroom talk

Lightroom plug-ins can't open WebSockets or connect out to NerveDeck's companion hub; the SDK's
`LrSocket` only **listens on localhost**, and each socket either **sends or receives**, never
both. So the plug-in listens on two loopback ports and the NerveDeck plugin connects to both (the
same arrangement MIDI2LR uses):

| Port | LrSocket mode | Carries |
|---|---|---|
| 58770 | `receive` | NerveDeck's commands: `<id> TAB <command> [TAB <arg>]...` |
| 58771 | `send` | answers `R TAB <id> TAB ok [TAB <value>]...` / `R TAB <id> TAB err TAB <message>`, and events `E TAB <event> [TAB <value>]...` |

One line per message; fields escape `\`, tab, LF and CR as `\\`, `\t`, `\n`, `\r`. Both ports can
be changed in Plug-in Manager (then *Reload Plug-in*) and in NerveDeck's setup; they must match.

**Pairing.** Any program on the computer can connect to a localhost port, so the first command on
every connection must be `hello <token>`. NerveDeck makes a random token once and keeps it in the
OS credential store. The first time Lightroom sees a token it answers `pending` and asks you to
allow it; on **Allow** it keeps the token in the plug-in's preferences and sends `E paired`, and
NerveDeck says hello again. Any other token gets the same question (so a stranger can't drive
Lightroom without you clicking Allow), a refused one is refused without asking again until
Lightroom restarts, and nothing but `hello` runs before pairing. *Forget NerveDeck* drops the
token; NerveDeck's setup **Pair again** makes a new one. The event port only carries what the keys
show (module, file name, flag, rating, label, Develop values).

**Commands** (a contract with the Rust plugin: add, never rename): `hello`, `watch <settings>`
(the Develop settings NerveDeck shows), `state`, `get`, `set <setting> <value> [panel]`,
`nudge <setting> <ticks> [step|lr] [panel]`, `reset`, `resetall`, `auto tone|wb`, `panel`, `tool`,
`module`, `view`, `photo next|previous`, `flag`, `rating`, `label`, `rotate`, `copy`, `paste`,
`undo`, `redo`. **Events**: `paired`, `denied`, `module`, `photo <name> <flag> <rating> <label>`,
`value <setting> <number>`, `bye`.

## What each NerveDeck action does in Lightroom

| NerveDeck action | Lightroom SDK |
|---|---|
| Basic panel dials, Develop Slider (tone curve, HSL, color grading, detail, lens, transform, effects, calibration) | `LrDevelopController.getValue` / `setValue` (clamped to `getRange`), or `increment` / `decrement` for Lightroom's own steps; `revealPanel`; switches to Develop first |
| Press a dial | `LrDevelopController.resetToDefault` |
| Live values on the tiles | `LrDevelopController.addAdjustmentChangeObserver`, then the watched values are read and the changed ones sent |
| Reset All, Auto Tone, Auto White Balance | `resetAllDevelopAdjustments`, `setAutoTone`, `setAutoWhiteBalance` |
| Develop Tool, Show Develop Panel | `selectTool`, `goToHealing` / `goToMasking` (newer Lightroom), `revealPanel` |
| Module, Modules wheel | `LrApplicationView.switchToModule` |
| Before / After | `LrApplicationView.showView` (`develop_before_after_horiz` / `_vert`, `develop_before`, `develop_loupe`) |
| Next / Previous Photo, Flag, Rating, Color Label | `LrSelection.nextPhoto` / `previousPhoto`, `flagAsPick` / `flagAsReject` / `removeFlag`, `setRating` / `increaseRating` / `decreaseRating`, `toggle<Color>Label` / `setColorLabel` |
| Rotate Left / Right | `LrPhoto:rotateLeft` / `rotateRight` on the target photo (Lightroom turns the selection) |
| Copy / Paste Settings | `LrPhoto:getDevelopSettings`, then `applyDevelopSettings` on each selected photo inside `withWriteAccessDo`; the crop, orientation and local corrections are left out |
| Undo, Redo | `LrUndo.undo` / `redo` (after `canUndo` / `canRedo`) |

Nothing that exists only as a keyboard shortcut is offered.

## Privacy

It talks only to NerveDeck on your own computer and collects nothing: see [PRIVACY.md](PRIVACY.md).

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md). The plugin it talks to is
[`lightroom-classic`](https://github.com/NerveDeck/nervedeck-plugins/tree/master/lightroom-classic)
in nervedeck-plugins.

## License

GNU AGPL 3.0 or later, see [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md) (versions released before were MIT).
Contributions go under the [CLA](https://github.com/NerveDeck/.github/blob/master/CLA.md). "NerveDeck" is a
trademark, see [TRADEMARKS](https://github.com/NerveDeck/.github/blob/master/TRADEMARKS.md).

# CurseForge project page

Texts and settings for the SpeedMeter project on CurseForge.

- Logo: `assets/logo.png` (400 × 400). Source: `assets/logo.svg`.
- Primary category: **Miscellaneous**
- Additional categories: **HUDs** (under Unit Frames), **Tooltip**, **Data Broker** (under Plugins)
- License: MIT
- Source: https://github.com/Draach/SpeedMeter
- Game version: WoW Forever (interface 16001)

## Summary

```
See your movement speed on screen: running, swimming, flying and gliding. Slows, roots and speed buffs show up live, even in combat.
```

## Description

Paste in the description editor in Markdown mode.

```markdown
# SpeedMeter

**Your movement speed, always on screen.**

SpeedMeter shows how fast you are moving as a percentage of base run speed: 100% is a normal run, 0% is standing still, and mounts and speed buffs push it higher. It reads your real speed, so slows, roots, sprints and speed buffs show up the moment they hit you.

## Features

- **Live speed** for running, swimming, flying, gliding, taxis and vehicles.
- **Works in combat**, including on clients that hide movement speed from addons during combat.
- **Mouseover tooltip** with your current speed and your run, swim and flight speeds, even while you stand still.
- **Dims while you stand still** and comes back when you move. The opacity is adjustable, and you can turn it off.
- **Drag it anywhere, then lock it.** A locked frame lets clicks pass through, so it never gets in the way of targeting.
- **Make it yours:** font size, color, black background, alignment, update interval, a movement type label (Run, Swim, Fly...) and yards per second.
- **Data broker support** for Titan Panel, ElvUI, ChocolateBar and others. During combat it shows `---%` there by default, to keep panel addons safe.
- **Settings panel** in the game's AddOns options, and slash commands.
- **Light:** no libraries, no sounds, no combat log.
- English, Spanish and Portuguese (Brazil).

## Commands

Type `/speedmeter` or `/spm` followed by:

| Command | What it does |
|---|---|
| `lock` / `unlock` | Lock the frame (clicks pass through) or let it be moved |
| `reset` | Put the frame back in its default position |
| `show` / `hide` | Show or hide the frame |
| `small` / `medium` / `large` | Font size 12 / 16 / 20 |
| `left` / `center` / `right` | Text alignment |
| `bg` / `bgoff` | Black background on or off |
| `mode` | Movement type label on or off |
| `yards` | Yards per second on or off |
| `tooltip` | Mouseover tooltip on or off |
| `fade` | Dimming while standing still on or off |
| `rate <seconds>` | Update interval, from 0.05 to 1.0 (for example `/spm rate 0.1`) |
| `safeldb` / `liveldb` | `---%` or live speed in data broker panels during combat |
| `config` | Open the settings panel |

## Feedback

Found a bug or have an idea? Open an issue on [GitHub](https://github.com/Draach/SpeedMeter/issues).
```

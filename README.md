# SpeedMeter

A light addon that shows your movement speed on screen, as a percentage of base run speed (7 yards per second). It is inspired by MoveSpeed (Darganon) and written from scratch.

- `SpeedMeter/` (inner folder): the addon. A junction in the game's `_forever_/Interface/AddOns` points to it.
- `tools/`: development checks and packaging. Not shipped.
- Target: WoW Forever, interface `16001`. Add more numbers to `## Interface:` in the `.toc` for other clients.

## Features

- A draggable frame. When it is locked, clicks pass through it.
- Detects running, swimming, flying, gliding (skyriding), taxi and vehicle. Slows and roots show up, because it reads your actual speed.
- A tooltip on mouseover: your current speed and your run, swim and flight speeds. It works even when the frame is locked.
- Dims the frame while you stand still (adjustable opacity). It comes back when you move or hover over it.
- Optional movement type label and yards per second.
- Font size, color, black background, alignment and update interval (0.05 to 1.0 s).
- A LibDataBroker feed (Titan Panel, ElvUI...) if another addon has loaded the library. No library is bundled.
- In combat, on clients where speed is a secret value, it still shows live speed by using `AbbreviateNumbers` to do the division. Data broker panels show `---%` by default.
- A settings panel in the game options. English, Spanish and Portuguese (Brazil).

## Commands

`/speedmeter` or `/spm`, followed by one of:

| Command | Effect |
|---|---|
| `lock` / `unlock` | Lock the frame in place (clicks pass through) or let it be moved |
| `reset` | Move the frame back to its default position |
| `show` / `hide` | Show or hide the frame |
| `small` / `medium` / `large` | Font size 12 / 16 / 20 |
| `left` / `center` / `right` | Text alignment |
| `bg` / `bgoff` | Turn the black background on or off |
| `mode` | Turn the movement type label on or off |
| `yards` | Turn yards per second on or off |
| `tooltip` | Turn the mouseover tooltip on or off |
| `fade` | Turn dimming while standing still on or off |
| `rate <seconds>` | Update interval, for example `rate 0.1` |
| `safeldb` / `liveldb` | `---%` or live speed in data broker panels during combat |
| `config` | Open the settings panel |

## Development

Run from the project root after every change:

```
node tools/check.js
node tools/smoke.js
```

- `check.js`: Lua 5.1 syntax, files in the `.toc`, and translation keys (`Locale/enUS.lua`, `esMX.lua`, `ptBR.lua`).
- `smoke.js`: runs the addon against a fake WoW API in every language and from 0.1.0 saved data. Passing it does not mean it works in the game.
- Dependencies: `npm install` in `tools/`.

## Publishing

1. Bump `## Version` in `SpeedMeter/SpeedMeter.toc`.
2. Add an entry for that version at the top of `CHANGELOG.md`.
3. Run `python tools/package.py`. It writes `dist/SpeedMeter-<version>.zip` and fails if the changelog or the `.toc` file list does not match.
4. Upload the zip to CurseForge and paste the changelog entry.

## License

MIT. See [LICENSE](LICENSE).

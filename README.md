# Materia UI (FF7) — Discourse Theme

A complete 1997 PlayStation *Final Fantasy VII* theme for Discourse, powered by the design tokens, pixel fonts, sprites, and Web Audio menu sound effects from [`bruceblay/materia-ui`](https://github.com/bruceblay/materia-ui).

![Discovery — Classic Blue](screenshots/discovery-classic.png)

## Features

- **6-Layer Cylindrical Silver Bevel Windows**: Classic FF7 4-corner gradient panes across the header, docked sidebar, Party HUD, navigation bar, topic list, post dialogue boxes, topic timeline, ProseMirror/Markdown composer, modals, popovers, and user cards.
- **6 Classic FF7 Window Color Presets**: `Classic Blue`, `Mako Green`, `Shinra Crimson`, `Midgar Purple`, `Midnight Dark`, and `Gold Saucer` — included as native Discourse color schemes *and* live-switchable with zero reload via the header **CONFIG** menu.
- **Pixel-Authentic Typography**: Bundles `Reactor7` (menu & dialogue text), `Silkscreen` (`Mako Pixel` cyan stat labels), `Press Start 2P` (`Mako Num` wide bitmap counters), and `Encode Sans Condensed` (toggleable post-body font for long-form reading).
- **Pixel-Extracted Sprites**: Gloved pointing hand cursor on sidebar links, nav tabs, topic rows, select dropdowns, and primary buttons; Materia orb sprites; single Materia sockets for checkboxes; and stepped 3-orb Materia loading spinners.
- **Bundled Web Audio Menu SFX**: Zero-latency polyphonic FF7 cursor blips, confirm chimes, cancel ticks, modal opens, and save sounds (toggleable in the header **CONFIG** menu).
- **FF7 Party Status & Sector HUD**: Compact discovery banner displaying the current user's portrait, `LV`, `HP`, `MP`, `LIMIT` gauge (rainbow-pulsing for TL3+ / Staff), active sector/category, and live `TIME` clock.
- **FF7 Materia Syntax Highlighting**: Recessed dark code blocks using `materia-ui`'s neon pink/cyan/yellow/green syntax palette with clean monospace typography.
- **Optional CRT Scanlines**: Subtle scanline overlay toggleable live from **CONFIG**.

## Screenshots

### Live `CONFIG` Menu — Mako Green
![Config Menu — Mako Green](screenshots/config-mako.png)

### Topic View — FF7 Dialogue Windows, Materia Syntax Highlighting & Timeline
![Topic View — Classic Blue](screenshots/topic-classic.png)

### Categories — Shinra Crimson
![Categories — Shinra Crimson](screenshots/categories-crimson.png)

### Reply Composer Drawer
![Composer Drawer](screenshots/composer.png)

### Mobile (`390×844`)
<img src="screenshots/mobile-classic.png" alt="Mobile — Classic Blue" width="390" />

## Installation

1. In Discourse Admin, go to **Appearance → Themes** (or **Customize → Themes**).
2. Click **Install → From a git repository**.
3. Paste:
   ```
   https://github.com/falcosfailsafe/discourse-materia-theme
   ```
4. Select the **Materia Classic** (or any of the 6 bundled Materia palettes) as the theme's color palette, then enable or set as default.

## Theme Settings

| Setting | Default | Description |
| --- | --- | --- |
| `default_window_color` | `classic` | Default Window Color preset (`classic`, `mako`, `crimson`, `amethyst`, `midnight`, `gold`). |
| `enable_sfx_by_default` | `true` | Enable FF7 Web Audio menu sound effects by default. |
| `post_font_style` | `reactor7` | Default `.cooked` post font (`reactor7` or `readable`). |
| `show_party_hud` | `true` | Show the FF7 Party Status & Sector Location HUD on discovery pages. |
| `enable_crt_scanlines` | `false` | Enable subtle CRT scanlines overlay by default. |

## Local Development with `dv`

Sync local edits into a running [`dv`](https://github.com/discourse/dv) container:

```bash
./scripts/sync-dv.sh materia-theme
```

## Credits & License

- Built from [`bruceblay/materia-ui`](https://github.com/bruceblay/materia-ui) (MIT License).
- `Reactor7.woff` is licensed under CC BY-NC-SA 3.0 (see [licenses/Reactor7-LICENSE.txt](licenses/Reactor7-LICENSE.txt)).
- `Silkscreen`, `Press Start 2P`, and `Encode Sans Condensed` are licensed under SIL OFL 1.1 (see [licenses/OFL.txt](licenses/OFL.txt)).
- Unofficial fan-made theme. *Final Fantasy VII* is a trademark of Square Enix Holdings Co., Ltd.

# Star Workspaces

A workspace indicator for the **Umbriel** compositor, as a Noctalia bar widget.

Five stars in one diamond-shaped capsule, one per workspace: **3, 4, 5, 6 and 7 points** for workspaces 1 to 5.

- the diamond uses your theme's **secondary** colour
- the star of the current workspace uses **surface**
- the other stars use **on_secondary**, a little dimmed

Everything follows the theme: change the palette and the widget redraws within a second.

Needs **Noctalia 5.6.0 or newer** (plugin API 54, for the compositor event stream) running on **Umbriel**.
On any other compositor it still shows the diamond, dimmed, with a tooltip saying why.

## Install

```sh
mkdir -p ~/.config/noctalia/plugins
unzip star-workspaces.zip -d ~/.config/noctalia/plugins/
```

You should end up with `~/.config/noctalia/plugins/star-workspaces/plugin.toml` next to `widget.luau`,
`lib/stars.luau` and `translations/en.json`. Enable **Star Workspaces** in Settings → Plugins, then add the
widget to your bar:

```toml
[widget.stars]
type = "you/star-workspaces:stars"

[bar.default]
start = ["stars", "workspaces_you_dont_need_anymore"]   # put "stars" in whichever list you like
```

The widget draws its own capsule. If your bar also draws a capsule behind widgets, turn that off for this
widget (Bar → Widget Capsule in the Noctalia docs), otherwise you get a rounded pill behind the diamond.
The bar's hover highlight is a rectangle and is not shaped like the diamond; turn it off if it bothers you.
If you change `you` in `plugin.toml` to your own handle, use it in `type` above.

## What it shows

Umbriel streams a full list of its workspaces on every change. The widget keeps the ones on **the monitor the
bar is on**, puts them in position order and lights the star of the **active** one. Each monitor's bar shows its
own workspace. Hover for a tooltip (`Workspace 3 of 5`, or `Workspace 2: web` for a named workspace).

- Fewer than five workspaces: the missing stars just stay dim.
- More than five: workspaces 6 and up light no star (the tooltip still tells you where you are).
- Before Umbriel sends its first list: the diamond with every star dim, tooltip "Waiting for Umbriel…".

## Using it

- **Scroll** over the widget to go to the next or previous workspace (all of Umbriel's workspaces, not only the
  five that have stars; no wrap-around). `scroll_reverse` flips the direction.
- **Click** does nothing by default. `click_action = overview` toggles the Umbriel overview.

Stars cannot be clicked one by one: a bar widget draws a single image here, and the UI has no way to tell which
part of an image was clicked.

## Settings

| Setting | Default | Notes |
|---|---|---|
| `height` | 26 | Thickness of the diamond across the bar, in px (12 to 48). The default bar capsule is about 76% of the bar height. |
| `length` | 0 | 0 = 3.8 times the height. A longer diamond adds empty tip, not bigger stars. |
| `capsule_color` | `secondary` | A palette role, or `#rrggbb`. |
| `active_color` | `surface` | Same. |
| `inactive_color` | `on_secondary` | Same. |
| `inactive_opacity` | 0.6 | Opacity of the other stars (0.15 to 1). |
| `show_occupied` | off | Stars of workspaces that have windows are drawn a bit stronger than empty ones. |
| `scroll_switch` | on | Scroll to change workspace. |
| `scroll_reverse` | off | |
| `click_action` | `none` | `none` or `overview`. |

An unknown colour role or a malformed `#rrggbb` falls back to the default for that setting, so a typo never
leaves the widget blank.

Vertical bars work: the diamond stands up and the stars run top to bottom (workspace 1 at the top).

## How it works

There is no polygon control and no tinting of images in Noctalia's UI, so the widget writes one small SVG (the
diamond and the five stars, with the current colours and the active star baked in) into the plugin's data
folder and shows it with `ui.image`. Every distinct look gets its own file name, so the host can never show a
stale cached image, and files from an old palette are deleted when the palette changes. A palette change is
noticed by a once-a-second check that costs three colour lookups and does nothing when nothing changed.

Redrawing only happens when the active workspace (or, with `show_occupied`, the occupancy) changes; other
changes in Umbriel's workspace list, such as windows opening elsewhere, cost nothing.

## Troubleshooting

- **Logs:** `tail -f ~/.cache/noctalia/noctalia.log | grep -i star-workspaces`.
- **"the Umbriel compositor was not detected":** the line names the compositor Noctalia reports. The widget only
  speaks to Umbriel.
- **"Umbriel refused the subscription":** Umbriel's answer is in the log line.
- **Diamond shows but no star ever lights up:** open the log. The widget expects each workspace to carry `output`,
  `index`, and an `active` (or `focused`) flag, as in Umbriel's IPC documentation. If your Umbriel build uses
  different names, tell me what `umbriel msg workspaces` prints.
- **Nothing is drawn, glyph "stars" only:** the plugin has no data directory to write the SVG into.

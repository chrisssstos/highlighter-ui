# HighlighterUI

My control-panel look for Qt Quick apps: a dark grey page, lime fills and
values, chunky bar sliders with step arrows at the fill's edge. One QML module
(`import HighlighterUI`) that any Qt 6 project can link, so every app's tuning panel
looks and works the same.

## See it

`run-gallery.bat` opens the gallery with Qt's `qml.exe`, so there's nothing to
build. It shows every control in its normal and awkward states. The scale
picker resizes the whole kit, the swatches change the accent, and "disable everything" shows the disabled
states.

<table>
<tr>
<td width="50%"><img src="docs/screenshots/sliders.png" alt="Sliders"><br>Sliders: step arrows at the fill's edge, a click-to-type value box</td>
<td width="50%"><img src="docs/screenshots/animation.png" alt="Animation"><br>Animation: any slider can loop, bounce or hold between two values</td>
</tr>
<tr>
<td><img src="docs/screenshots/knobs.png" alt="Knobs"><br>Knobs</td>
<td><img src="docs/screenshots/xy-pad.png" alt="XY pad"><br>XY pad: Shift for fine, Ctrl snaps</td>
</tr>
<tr>
<td><img src="docs/screenshots/curve.png" alt="Curve editor"><br>Curve editor: click to add, drag to move, right-click to remove</td>
<td><img src="docs/screenshots/meters.png" alt="Meters"><br>Meters, gauges and levels for live values</td>
</tr>
<tr>
<td><img src="docs/screenshots/tables.png" alt="Tables"><br>Tables: pickable rows, logs</td>
<td><img src="docs/screenshots/settings-toml.png" alt="Settings as TOML"><br>Values ready to paste into the app's settings file</td>
</tr>
</table>

## The slider

- The lime fill grows from `origin`, which is `from` by default. Set it to 0
  for a centred range like "from screen centre".
- **◀ ▶ at the fill's edge:** click to step by 1 (Shift: by 10), hold to
  repeat, or drag them to slide as usual (Shift while dragging slides finely).
  They're always there: with no room on the bar they jump out clear of its
  end, and at a limit they grey out.
- **Min / max:** sliders start minimised: a thin bar with no arrows (click
  or drag it, or type in its box). The − / + by the
  label (next to ↺, both appear on hover) maximises one, and the panel
  remembers which ones between runs, in `highlighterui.ini` in the app's
  config folder. Give each slider a unique `key` (its setting's key) for
  that; it falls back to the label.
- **The default:** while the value is off its `defaultValue`, a dotted line
  marks where the default sits. `saveDefault()` makes the value the new
  default (call it on every slider from your "Save as defaults").
- **The bar:** click anywhere else to jump there and drag. Double-click to
  reset to `defaultValue`. The ↺ by the label also resets.
- **The value box** sits under the edge. Click it to type a value. It accepts
  the unit (`46px`) and simple sums (`40+6`). Up and Down step, Enter keeps the
  value and Esc drops it.
- **Past the ends:** the bar spans `from..to`, but the arrows and typing can go
  past it, up to `limitFrom..limitTo` (no limit by default). A full bar can
  still be nudged; it shows a notch and the ▶ sits outside the bar.
- **Keyboard:** Tab in, then use the arrow keys, PgUp/PgDn, Home/End. Enter
  starts typing and Delete resets.

The knob works the same way: drag up or right, double-click to reset, and the
value box sits between its step arrows.

## Controls

| | |
|---|---|
| `ParamSlider` | the bar slider above |
| `ParamKnob` | rotary, same value rules |
| `ParamXY` | a grid with a dot, to place something on a canvas: drag (Shift fine, Ctrl snaps), arrow keys, typed x / y, footprint and ghosts of other elements. Minimised (the default, remembered like sliders) it is the same grid as a thumbnail, x / y beside it |
| `ParamButton` | `accent`, `danger`, `checkable`, `icon` |
| `ParamToggle`, `ParamCheck` | on/off |
| `ParamChoice` | a row of options (presets 1/2, shader), wraps |
| `ParamCombo` | drop-down |
| `ParamField` | one-line text |
| `ParamMeter` | read-only live value with peak |
| `ParamGauge` | read-only half-dial with a warning zone |
| `ParamLevel` | read-only segmented level (sound, signal) |
| `ParamLight` | a small square lit while something is on (a sound playing) |
| `ParamText` | the panel's own text: a note, a status, a path, or (`caps`) a column's name over rows |
| `ParamGrid` | equal columns, as many as fit, for short alike controls |
| `ParamSection` | an always-open titled section (no bracket: only what folds has one) |
| `ParamHeading` | small caps heading with a rule |
| `ParamGroup` | folding group in a lime bracket |
| `ParamCode` | copyable block (TOML to paste), folded to its title and a Copy button until opened |
| `ParamPage` | scrolling column on the page colour |
| `ParamSwatches` | a row of colour swatches (a colour setting, or the accent) |
| `PanelMemory` | remembers which sliders are maximised |
| `Theme` | colours, sizes (`groupInset`: where a folding group's controls start, `sectionInset`: a section's, either side), font, `scale`, `compact`, `accent`, `slidersStartMinimised` |

`Theme.compact` shrinks knobs and spacing; `Theme.slidersStartMinimised`
(on) is whether sliders the user hasn't maximised start thin.
`Theme.skin` picks the look:

- **"classic"** (the default), shown as "old FL studio": slate-blue plugin
  windows with a gradient title bar, a grip and a fold button over a raised,
  bevelled body; small Tahoma type; glossy dark plastic knobs with a white
  pointer; raised gradient buttons with an LED when they stay down; dark inset
  channels for the bars, LCD value boxes, raised preset cells.
- **"flat"**: plain grey, hard-edged.
- **"hardware"**: a warm grey faceplate with bevelled panels, dark screens (slider
  tracks, value boxes, the XY pad) and dark keys with light labels; whatever is on
  glows like a backlit display (`ParamGlow`: lit buttons, the chosen option, a slider's
  fill, lit meter segments, lights, the XY dot). `ParamLCD` is a reflective LCD to put
  readouts in (a `ParamSevenSeg` with `ink: Theme.lcdInk`, `ghost: Theme.lcdGhost`).

`ParamPlate` and `ParamBevel` are the pieces for a panel's own surfaces. The
knob sprite is rendered for the kit (`tools/render_assets.py`); see
`HighlighterUI/textures/CREDITS.txt`.
`Theme.smooth` (off) turns antialiasing back on for arrows, knobs, gauges and
round shapes; off gives the kit its hard, nearest-neighbour edges.
`Theme.accent` recolours everything; the darker shades follow it, and
`Theme.accents` lists ones that read well on the grey. A window, or any item
inside one (a section, a deck's panel), that declares its own
`property color accent` draws its controls in that colour instead, so two
panels in one app, even in one window, can look apart:

```qml
Window { property color accent: "#ff79c6"   // this panel in pink
    ParamPage { ... } }
```

CLAUDE.md says when each layout piece and meter is the right one.

Value controls behave like Qt's `Slider`: bind `value`, write back in
`onMoved`:

```qml
ParamSlider {
    width: parent.width
    label: "ring, from screen centre"; unit: " mm"
    from: -400; to: 400; origin: 0; defaultValue: 0
    value: Tuning.read("particles.ringMm")
    onMoved: v => Tuning.set("particles.ringMm", v)
}
```

## Use it in a project

The repo is private: https://github.com/chrisssstos/highlighter-ui

Either add it as a submodule (updates come with `git submodule update --remote`):

```
git submodule add https://github.com/chrisssstos/highlighter-ui external/highlighter-ui
```

or copy the `HighlighterUI/` folder into the project (for client work whose
builds shouldn't need access to this repo). Then:

```cmake
add_subdirectory(<path>/highlighter-ui/HighlighterUI ${CMAKE_BINARY_DIR}/HighlighterUI)
target_link_libraries(<app> PRIVATE HighlighterUIplugin)
```

Then `import HighlighterUI` in QML. `tests/build-check.bat` builds the gallery as
a compiled app this way, to prove the module works.

It uses Segoe UI and Consolas, which every Windows PC has (Helvetica Neue and
Menlo on a Mac), so nothing needs bundling.

## OutputMapper: Resolume-style output mapping

`OutputMapper/` is a second module beside the kit: an app's content rendered
**once**, offscreen, and drawn onto each output (a projector, an LED wall) as
slices, like Resolume's Advanced Output.

- **Slice:** a rectangle of the content (Input) drawn onto one output (Output),
  either as a 4-corner pin (true perspective) or a smooth grid warp (3 × 3 up to
  6 × 6), with an optional mask polygon (everything outside it black).
- **Cheap:** the content renders once into a texture; each slice is one
  textured mesh read from it (`WarpMesh`, C++). Nothing renders twice.
- **Editor** (`MappingWindow`, drawn with HighlighterUI): slices list, Input (the
  whole picture) and Output (one display) views with a live preview, drag points
  or a whole slice, bars outside its edges to stretch it, Size (Fit, Fill,
  Stretch, 1:1; a slice put on a display starts fitted), Output and Input as
  numbers in pixels (as Resolume's Output Transformation and Input Selection), Undo / Redo
  (Ctrl+Z, Ctrl+Y; a drag or a run of nudges is one step), Shift for fine,
  Ctrl to stop snapping, arrow keys to nudge a pixel (Shift: ten), Tab for the
  next point; mask mode (click to add, drag, right-click to remove); test card;
  "Show on output" draws outlines, points and names on the outputs themselves.
- **Outputs, as Resolume's:** `DisplayOutputs` lists every display the PC
  has (live: plugged in, unplugged); an app can add areas of its window too.
  Give a slice a display and `OutputWindow` puts the output window over the
  displays in use, borderless, so each goes full screen by itself (one window
  spanning them: windows can't share a rendered picture, so the content stays
  rendered once). A slice's output can be None; while no slice is on a
  display, MappedOutput shows the source plain at `plainRect` (the app as it
  is unmapped) and the window goes back to how it was.
  A window with a frame (the app's full-screen toggle) is left to the user: the source
  shows plain in it (`onOutputs: !outputWindow.windowed`), and it goes back
  over the displays once borderless again.
  A slice keeps its display by id, so an unplugged one comes back.
- **Saving is the app's:** `OutputMap.toJson()` / `load(json)`, on `saveRequested`.

Link it with the kit, then `import OutputMapper`:

```cmake
add_subdirectory(<path>/HighlighterUI ${CMAKE_BINARY_DIR}/HighlighterUI)
add_subdirectory(<path>/OutputMapper  ${CMAKE_BINARY_DIR}/OutputMapper)
target_link_libraries(<app> PRIVATE HighlighterUIplugin OutputMapperplugin)
```

```qml
Item { id: content; width: 7680; height: 2160 /* the app's content */ }
OutputMap {
    id: mapping
    sourceWidth: 7680; sourceHeight: 2160
    outputs: displays.outputs   // the displays (and any areas the app adds)
    defaults: [slice("Whole", displays.outputs[0]?.id, { x: 0, y: 0, width: 7680, height: 2160 })]
    Component.onCompleted: load(savedJson)
    onSaveRequested: { save(toJson()); saved() }
}
// straight in the window, not inside anything that scales it: 1:1 on the displays
MappedOutput { id: out; parent: Window.contentItem; anchors.fill: parent; source: content; map: mapping
               onOutputs: !outWindow.windowed }
DisplayOutputs { id: displays; item: out.parent }
OutputWindow { id: outWindow; window: out.Window.window; map: mapping; displays: displays }
MappingWindow { map: mapping; previewSource: out.thumbnail }
```

Needs C++ (it isn't in the gallery, which runs without a build).

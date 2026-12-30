Panes rise from a bright lower edge, and text stands sharp on top. It suits an app with a scene of its own, such as science fiction, the night sky or a game.

## Change the colour

Everything is cyan. Another hue makes a whole palette in which text can be read:

```dart
HologramApp(
  theme: HologramThemeData.light(
    hue: 150,
    chroma: 0.12,
  ),
  darkTheme: HologramThemeData.dark(
    hue: 150,
    chroma: 0.12,
  ),
  home: const HomePage(),
)
```

## Change the light

`HologramEffects.fullProjection` turns everything up and `HologramEffects.plain` leaves flat panes with a bright edge:

```dart
HologramApp(
  effects: HologramEffects.fullProjection,
  home: const HomePage(),
)
```

Each value can also be set by itself, where 1 is as designed:

| Value | What it changes |
| --- | --- |
| `raster`, `pitch` | How strong the scan lines are, and how far apart. |
| `bloom` | How far the light spreads. |
| `rise` | How much light rises from the lower edge. |
| `instability` | How much the light flickers, such as on an error. |
| `depth` | How much the light under a raised pane moves with the page. |
| `fill` | How much of a pane shows. At 0 only its outline is left. |
| `outline` | How much of the outline shows. At 0 only the corners are left. |

`asStyle()` sets them for one component or, from the theme, for all of its kind:

```dart
HologramButton(
  style: HologramEffects.plain.asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

`HologramDensity.compact` as the theme's `density` makes controls lower.

## Build an app

`HologramScaffold` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a sidebar from 1024. With `HologramScaffold.branches` each keeps its own pages.

There is no component for a whole page: put a `HologramAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form.

## On the web

The light is a shader, and `HologramApp` prepares it before the first frame. For a build with WebAssembly in Safari too, allow it in `web/flutter_bootstrap.js`:

```js
_flutter.loader.load({
  config: {
    wasmAllowList: {
      blink: true,
      webkit: true,
      gecko: false,
      unknown: false,
    },
  },
});
```

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- The focused control shines brighter. Tab and the arrow keys reach every control.
- Reduce Motion stops all movement.
- The area that takes a tap is at least 32 by 32. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` round the app.

In a widget test that draws text, load the fonts first: `setUpAll(hologramLoadFonts)`.

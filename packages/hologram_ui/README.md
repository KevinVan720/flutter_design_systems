# hologram_ui

Flutter controls drawn as projected light: every surface is a pane of light rising from its own bottom edge, the
emitter, with a thin lit edge, a soft bloom that fades past its shape, faint raster lines and, at full projection, light
pooled under it and a little instability. Words stay crisp on top. Dark mode is the native room; light mode is a lit
studio with the same light.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/desktop_light.webp" width="71.9%" alt="Hologram on a 1024 × 768 desktop in light mode: the running timer on a pane of blue light with a thin lit edge, over questions from agents.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/phone_light.webp" width="26%" alt="Hologram on a 402 × 874 phone in light mode: the week's hours as columns of light, today's the brightest.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Hologram on a 1024 × 768 desktop in dark mode: three projects as panes of light, filled up to the hours used, the one over its budget in red.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/hologram_ui/screenshots/phone_dark.webp" width="26%" alt="Hologram on a 402 × 874 phone in dark mode: the running timer on a pane of light in the dark, over questions from agents.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=hologram) · [API
reference](https://pub.dev/documentation/hologram_ui/latest/)

## Install

```sh
flutter pub add hologram_ui
```

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Hologram:
`dart run skills@ get --skill hologram-ui-screens` puts it in your app. In an app with no folder of your agent yet, add
`--agent claude`, `cursor`, `codex` or another the command lists.

Sora, Azeret Mono for code, and Lucide's icons come with the package.

## A first app

```dart
import 'package:hologram_ui/hologram_ui.dart';

void main() => runApp(
  HologramApp(
    title: 'Hello',
    theme: HologramThemeData.light(),
    darkTheme: HologramThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: HologramButton.primary(
          onPressed: () => showHologramToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Surfaces

A dialog's or a command palette's route materialises the piece of light it opens: `HologramMaterialize.maybeOf(context)`
gives how far it has built, null outside one, and the dialog's panel and the palette's window rise from their emitter
with it. That is a choice, `HologramMerge`: `separate` stands the part built from its first frame. Choose it for a
subtree or one part (`HologramMergeScope`), or by kind in the theme. An app's own route wraps what it shows in a
`HologramMaterialize` of its animation, and a dialog inside builds with it:

```dart
HologramThemeData.dark().copyWith(
  merges: const HologramMerges(byKind: {HologramDialog: HologramMerge.separate}),
);

HologramMaterialize(animation: animation, child: HologramDialog(title: const Text('Saved')))
```

## Effects

`HologramEffects` has five dials, each 1 at the default (Calm): `raster`, `bloom`, `rise`, `instability` and `depth`.
`HologramEffects.fullProjection` turns them up (denser raster bands, a wider bloom, light pooled under raised panels,
a faint ghost of each edge, a jitter on error and a dimmed raster row on press, more parallax); `HologramEffects.plain` turns them down to a flat panel with a
lit edge. Reduce Motion stops every motion, and at rest nothing draws a frame.

Three more change the drawing itself. `pitch` is how far apart the scan lines stand: 3 is fine, 6 is coarse. `fill` is how
much of its plane a part shows at rest: at 0 only its outline is left, and a hover, a press and a choice still light it.
`outline` is how much of that outline stands between the corners: at 0 a bracket is left at each, as in a head-up display.

```dart
HologramApp(effects: HologramEffects.fullProjection, home: home)

HologramThemeData.dark(effects: const HologramEffects(pitch: 6, fill: 0))
```

Effects can also be for one kind of part or for one part alone, in its style:

```dart
theme.copyWith(cardStyle: const HologramEffects(fill: 0).asStyle());

HologramButton(style: HologramEffects.plain.asStyle(), onPressed: save, child: const Text('Save'))
```

`HologramThemeData.density` sets how compact the controls stand: `HologramDensity.compact` for a screen read with a mouse.

## Your own light

One default palette, cyan in dark and light mode. A hue and a chroma of your own give a whole palette that still reads:

```dart
HologramThemeData.dark(hue: 150, chroma: 0.12)
```

## Tap targets

A finger's tap reaches 32 by 32 at the least, the height of Hologram's menu bar, and a pointer's 24 by 24
(`HologramThemeData.tapTargets`, `HologramThemeData.defaultTapTargets` unless given). A control drawn smaller (a
checkbox's box, a page dot, a field's key) takes a tap over that much round its face; the rest keep their drawn size and
spacing. For a platform's guideline put ui_core's `RawTapTargetScope` round the app, and Hologram keeps it:

```dart
RawTapTargetScope(
  targets: RawTapTargets.material, // 48 for a finger; RawTapTargets.cupertino is 44
  child: HologramApp(theme: HologramThemeData.light(), home: const Today()),
)
```

## On the web

The light is one fragment shader. `HologramApp` holds the first frame until it is loaded. The plain shapes that only a
touch needs are drawn once soon after the first page stands, too faint to be seen, so a first press doesn't wait for
them. Safari runs the WebAssembly build (Skwasm) only when the app's `web/flutter_bootstrap.js` allows WebKit; the
example's does:

```js
_flutter.loader.load({
  config: { wasmAllowList: { blink: true, webkit: true, gecko: false, unknown: false } },
});
```

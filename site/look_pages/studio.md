Controls are on the metal, what people read is behind glass, and one lamp colour says what is live. It suits an app for sound or film, such as a recorder, a mixer or a player.

## Change the colours

The lamps are amber, on silver in light mode and on dark grey in dark mode. `indicator` changes the lamps and `finish` the metal:

```dart
StudioApp(
  theme: StudioThemeData.from(
    indicator: const Color(0xFF2CD4C0),
    finish: const Color(0xFF7FA8AC),
    brightness: Brightness.light,
  ),
  darkTheme: StudioThemeData.from(
    indicator: const Color(0xFF2CD4C0),
    finish: const Color(0xFF7FA8AC),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`StudioThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `textureStrength` | How brushed the metal is: 0 smooth, 1 as designed. |
| `shapeScheme` | The corners. |
| `typeface` | Your own typeface. |
| `density` | How tall controls and rows are. |
| `glyphs` | Your own icons. |
| `motion` | How things move. |

A `style` changes one component or, from the theme, all of its kind:

```dart
// Every checkbox.
StudioThemeData.light().copyWith(
  checkboxStyle: StudioStyle.from(
    fixedSize: const Size.square(28),
  ),
)

// One knob.
StudioKnob(
  value: gain,
  onChanged: setGain,
  semanticLabel: 'Gain',
  style: StudioStyle.from(
    fixedSize: const Size.square(64),
  ),
)
```

To change more, copy a component into your app and import `package:studio_ui/studio_parts.dart`, which has what it is drawn with.

## Build an app

`StudioAppShell` shows an app's main pages in a row of buttons at the bottom of a phone, in a rail from 600 wide and in a panel at the side from 1024. With `StudioAppShell.branches` each keeps its own pages.

Each page is a `StudioScreen`: a top bar, the content, at most 1200 wide, and a `footer` for the button of a form. Its body scrolls by itself; give a form `maxWidth: 760`.

In a `StudioForm`, `StudioForm.submit(context)` checks every `StudioTextFormField`, shows each error under its field and moves the focus to the first.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- An icon button's `tooltip` is also its name for a screen reader. Give other controls without text a `semanticLabel`.
- The focused control's own light, or its edge, lights up. Tab and the arrow keys reach every control.
- The few texts that only Studio has are in English. Extend `DefaultStudioLocalizations` for another language.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(studioLoadFonts)`.

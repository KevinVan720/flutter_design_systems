One block of flat colour marks the most important thing on a page, and a button sinks into its shadow when it is pressed. It suits an app that wants to be loud, such as events, music or a shop.

## Change the colours

The main button is orange and the block lime. Take your own; `blue`, `pink` and `violet` change the other blocks:

```dart
BrutalApp(
  theme: BrutalThemeData.from(
    signal: const Color(0xFF4F7BFF),
    brightness: Brightness.light,
  ),
  darkTheme: BrutalThemeData.from(
    signal: const Color(0xFF6B8FFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change lines and shadows

`BrutalThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `borderWidth`, `borderColor` | The lines: 2 wide and in the colour of the text at first; 0 draws none. |
| `borderLine` | `BrutalBorderLine.single` or `double`. |
| `shadow` | The hard shadow, with `BrutalShadow`: how far it falls and its colour. |
| `press` | What a button does: `BrutalPress.sink`, `lift` or `none`. |
| `focusStyle` | How the focus shows: a bar in the control, an outline round it or nothing. |
| `shape` | The corners, which are square at first. |
| `typeface` | Your own typeface. |
| `motion` | How things move. |

`density` on `BrutalApp` makes controls lower: `BrutalDensity.comfortable` or `compact`. A `style` changes one component or, from the theme, all of its kind:

```dart
BrutalButton(
  style: BrutalButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:brutal_ui/brutal_parts.dart`, which has what it is drawn with.

## Build an app

`BrutalAppShell` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a list at the side from 1024. With `BrutalAppShell.branches` each keeps its own pages.

Each page is a `BrutalScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself. On a block of colour give text `theme.colors.onBlock`, which can be read on it in light and dark mode.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- An icon button's `tooltip` is also its name for a screen reader. Give other controls without text a `semanticLabel`.
- A bar inside the control shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(brutalLoadFonts)`.

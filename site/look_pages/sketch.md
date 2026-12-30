What matters is drawn twice or hatched, not filled. It suits an app that should feel personal or unfinished on purpose, such as notes, a recipe book or an early version to show people.

## Change the colours

The paper is warm, the pencil dark grey and the accent blue. For an accent of your own make a theme for light and one for dark mode:

```dart
SketchApp(
  theme: SketchThemeData.from(
    accent: const Color(0xFF0F766E),
    brightness: Brightness.light,
  ),
  darkTheme: SketchThemeData.from(
    accent: const Color(0xFF6FD1C4),
    onAccent: const Color(0xFF07211E),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the drawing

`SketchThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `pen` | What the lines are drawn with. |
| `paper` | The page: `SketchPaper.plain`, `ruled(gap:, margin:)`, `grid(gap:)`, `dots(gap:)` or `image(picture)`. |
| `effects` | The decoration, and with its `hatch` the hatching: its pattern, spacing, weight and angle. |
| `shadow` | A drawn shadow under cards and dialogs. There is none at first. |
| `shapes` | The corners, which are square at first. |
| `metrics` | The sizes of buttons, fields, checkboxes and switches. |
| `density` | How tall controls and rows are. |

`typeface` and `handTypeface` on `SketchThemeData.from` set your own typefaces. Every component has a `style`, which changes one of them or, from the theme, all of its kind.

To change more, copy a component into your app and import `package:sketch_ui/sketch_parts.dart`, which has what it is drawn with.

## Icons

A component that shows an icon takes its `IconData` and draws it in pencil. `SketchIcons` has about a hundred. Icons from another package, such as lucide_icons_flutter, work too and are drawn as they are.

## Build an app

`SketchScaffold` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a column at the side from 1024. With `SketchScaffold.branches` each keeps its own pages.

Each page is a `SketchScreen`: a top bar, the content and a `footer` for the button of a form. Its body scrolls by itself.

Fields take part in a `RawForm`, whose `submit()` checks them and shows each error under its field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A focused control is drawn differently instead of having a ring. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(sketchLoadFonts)`.

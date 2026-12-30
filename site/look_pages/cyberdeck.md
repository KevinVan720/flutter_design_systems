Yellow is for the main action and what is chosen, and dark mode comes first. It suits an app that runs or watches something, such as servers, a fleet or a game.

## Change the colours

`fill` is the yellow and `line` the cyan of outlines and the focus:

```dart
CyberdeckApp(
  theme: CyberdeckThemeData.from(
    fill: const Color(0xFF00A86B),
    line: const Color(0xFF5B3FC4),
    brightness: Brightness.light,
  ),
  darkTheme: CyberdeckThemeData.from(
    fill: const Color(0xFF7CFFB2),
    line: const Color(0xFFB49BFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`colors.copyWith` changes any other colour.

## Change lines and corners

`CyberdeckThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `cutStyle` | The corners: cut off (`RawCornerStyle.bevel`), `notch`, `step`, `concave`, `round` or `continuous`. |
| `lineStyle` | The edges: `CyberdeckLineStyle.solid`, `dashed`, `doubled`, `brackets`, `rail` or `glow`. |
| `selection` | What is chosen: a block of colour (`CyberdeckSelection.invert`), `underline` or `bracket`. |
| `focusIndicator` | The focus: marks at the corners (`CyberdeckFocus.pips`), `outline`, `bracket` or `none`. |
| `shapeScheme` | How large the cuts and how thick the lines are. |
| `motion` | How things move. |

`typeface` on `CyberdeckThemeData.from` sets your own typeface. A `style` changes one component or, from the theme, all of its kind:

```dart
CyberdeckButton(
  style: CyberdeckButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:cyberdeck_ui/cyberdeck_parts.dart`, which has what it is drawn with.

## Build an app

`CyberdeckScaffold` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a column at the side from 1024. With `CyberdeckScaffold.branches` each keeps its own pages.

Each page is a `CyberdeckScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give panels side by side `maxWidth: 1200` and a form 760. Its body scrolls by itself.

Fields take part in a `RawForm`, whose `submit()` checks them and shows each error under its field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- Small marks at the corners show the focus, for the keyboard only. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(cyberdeckLoadFonts)`.

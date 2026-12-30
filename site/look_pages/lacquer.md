One framed card is the showpiece of a page, and the rest are plain rows. It suits an app for an occasion, such as a hotel, a theatre or a wedding.

## Change the colours

Dark mode is black lacquer, light mode pale wood, both with brass lines and a red for what is chosen. Take your own:

```dart
LacquerApp(
  theme: LacquerThemeData.from(
    background: const Color(0xFFE3E7EE),
    metal: const Color(0xFF7A6230),
    lacquer: const Color(0xFFA8283A),
    brightness: Brightness.light,
  ),
  darkTheme: LacquerThemeData.from(
    background: const Color(0xFF0D1A3A),
    metal: const Color(0xFFCDAE6A),
    lacquer: const Color(0xFFC23A48),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`LacquerThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `ornament` | How much ornament there is. `LacquerOrnament.full` is the default. |
| `shapeScheme` | The corners and the thickness of the lines. |
| `metrics` | The sizes of buttons, chips, checkboxes and switches. |
| `glyphs` | Your own icons. |
| `motion` | How things move. |

`text` and `display` on `LacquerThemeData.from` set your own typefaces. Every component has a `style`, which changes one of them or, from the theme, all of its kind:

```dart
LacquerButton(
  style: const LacquerStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 32),
    ),
  ),
  onPressed: book,
  child: const Text('Book a table'),
)
```

In a card a button leaves the ornament to the card. To draw it as on the page, put it in a `LacquerMergeScope` with `LacquerMerge.separate`.

To change more, copy a component into your app and import `package:lacquer_ui/lacquer_parts.dart`, which has what it is drawn with.

## Build an app

`LacquerScaffold` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a column at the side from 1024. With `LacquerScaffold.branches` each keeps its own pages.

Each page is a `LacquerScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give a page with two columns `maxWidth: 1200` and a form 640. Its body scrolls by itself.

Fields take part in a `RawForm`, whose `submit()` checks them and shows each error under its field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A brass line inside the control shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(lacquerLoadFonts)`.

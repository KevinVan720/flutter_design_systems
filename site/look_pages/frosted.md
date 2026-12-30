Numbers are set large, and the solid button is for the main action. It suits an app with few things on a page and a calm look, such as money, weather or health.

## Change the colours

Make a theme from one accent colour, for light and for dark mode:

```dart
FrostedApp(
  theme: FrostedThemeData.from(
    accent: const Color(0xFF00834A),
    brightness: Brightness.light,
  ),
  darkTheme: FrostedThemeData.from(
    accent: const Color(0xFF00834A),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the glass

`FrostedThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `thickness` | How much the glass blurs and how milky it is, from `FrostedGlassThickness.ultraThin` to `ultraThick`. |
| `backdrop` | What is behind the glass: `FrostedBackdrop.dawn()`, `night()`, `plain(color)`, `image(provider)` or `decoration(decoration)`. |
| `shapeScheme` | The corners. |
| `density` | How tall controls are: `FrostedDensity.standard`, `comfortable` or `compact`. |
| `typeface`, `displayTypeface` | Your own typefaces, for text and for titles. |
| `motion` | How things move. `FrostedMotion.still` stops it. |
| `components` | A style for every component of one kind. |

A component's own `style` changes that one. On a card, glass is a little brighter and doesn't blur again; `merge: FrostedMerge.separate` on a `FrostedGlass` draws it as on the page.

To change more, copy a component into your app and import `package:frosted_ui/frosted_parts.dart`, which has what it is drawn with.

## How much glass

The panels of a page share one blur, so ten cards cost a phone about as much as one. Put rows in one `FrostedListSection` rather than in a card each. Every bar, menu and sheet over the page adds a blur of its own.

For a panel of your own use a `FrostedSurface`. A `BackdropFilter` in the page is blurred by a browser in every frame.

## Build an app

`FrostedAppShell` shows an app's main pages in a floating bar at the bottom of a phone and in a sidebar from 1024 wide. Each keeps its own pages.

Each page is a `FrostedScaffold`: a top bar, the content and a `footer` for its buttons. `maxWidth` holds all three to one column. Its body scrolls by itself, so a `Row` in it can't stretch to the height of the page.

`FrostedTextFormField` takes part in Flutter's `Form` and shows its error under the field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- The glass of a focused control clears and its edge lights up. Tab and the arrow keys reach every control.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(frostedLoadFonts)`.

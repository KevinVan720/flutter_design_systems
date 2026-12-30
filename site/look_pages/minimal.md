It suits an app that people work in for hours, with lists, tables and forms. Order and weight show what matters most, not frames or colours.

## Change the colours

The accent is blue. For your own, make a theme for light and one for dark mode:

```dart
MinimalApp(
  light: MinimalThemeData.from(
    primary: const Color(0xFF2F7D5B),
  ),
  dark: MinimalThemeData.from(
    primary: const Color(0xFF5FB98E),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`MinimalThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `density` | How tall controls and rows are: `MinimalDensity.standard`, `comfortable` or `compact`, which a desktop has. |
| `shapeScheme` | The corners, such as `MinimalShapes(radius: 12).scheme`. |
| `cardTreatment` | Cards: `MinimalCardTreatment.outlined`, `flat`, `inset`, `raised` or `tinted`. |
| `hairline`, `borderWidth`, `focusWidth` | How thick the lines, the borders and the focus ring are. |
| `elevation` | The shadow under menus, dialogs and toasts. `MinimalElevation.none` has none. |
| `typeface`, `glyphs` | Your own typefaces and icons. |
| `motion` | How things move. |

Every component also has a `style`. It changes one of them or, from the theme, all of its kind:

```dart
const round = MinimalStyle(
  borderRadius: WidgetStatePropertyAll(
    BorderRadius.all(Radius.circular(20)),
  ),
);

// One button.
MinimalButton(
  style: round,
  onPressed: save,
  child: const Text('Save'),
)

// Every main button.
MinimalThemeData.standard().copyWith(
  components: const MinimalComponentThemes(
    primaryButton: round,
  ),
)
```

To change more, copy a component into your app and import `package:minimal_ui/minimal_parts.dart`, which has what it is drawn with.

## Build an app

`MinimalAppShell` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a sidebar from 960. With `branches` each keeps its own pages.

Each page is a `MinimalScaffold`: a top bar, the content and a `footer` for its main action. Give the content of a wide window the width of `MinimalLayout.contentWidth(context)`, and a form that of `MinimalLayout.formWidth(context)`.

In a `MinimalForm`, `MinimalForm.submit(context)` checks every `MinimalTextFormField`, shows each error under its field and moves the focus to the first.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give a button that only has an icon, and any other control without text, a `semanticLabel`.
- A ring in the accent colour shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(minimalLoadFonts)`.

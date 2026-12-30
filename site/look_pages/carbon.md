It follows Carbon v11: its four themes, sizes, spacing and icons. It suits software for work, such as an admin page, a dashboard or a tool with large tables.

## Carbon's names in Flutter

Most components have Carbon's name. These have the name that Flutter developers look for:

| In Carbon | Here |
| --- | --- |
| Text input | `CarbonTextField` |
| Dropdown | `CarbonSelect` |
| Toggle | `CarbonSwitch` |
| Content switcher | `CarbonSegmentedButton` |
| Modal | `CarbonDialog` |
| Contained list | `CarbonListGroup` |
| Tile | `CarbonCard` |
| Ghost button | `CarbonButton.text` |
| UI shell | `CarbonAppBar` and `CarbonSideNavigation` |

Carbon has nothing for a phone's bottom navigation, sheets, swipe actions, wheel pickers or pull to refresh. Those are drawn with its colours and sizes.

## Themes and layers

The themes are `CarbonThemeData.white()`, `g10()`, `g90()` and `g100()`. An app has White in light mode and Gray 100 in dark mode unless you choose others.

A card, a list, a dialog and a menu are one layer above the page, and a field in them changes its colour by itself. `CarbonLayer` does that for something of your own.

## Change the colours

`primary` changes buttons, links, the focus and what is chosen, and keeps Carbon's greys:

```dart
CarbonApp(
  theme: CarbonThemeData.from(
    primary: const Color(0xFF8A3FFC),
    brightness: Brightness.light,
  ),
  darkTheme: CarbonThemeData.from(
    primary: const Color(0xFFA56EFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`CarbonColors` has every colour under its Carbon name, such as `layer01` or `textPrimary`.

## Change the rest

`metrics` holds the heights of buttons, fields, tags and tabs, `motion` how things move and `glyphs` the icons. A `style` changes one component or, from the theme, all of its kind:

```dart
CarbonThemeData.white().copyWith(
  metrics: CarbonMetrics.standard.copyWith(
    buttonHeight: 40,
  ),
  motion: CarbonMotion.off,
)
```

To change more, copy a component into your app and import `package:carbon_ui/carbon_parts.dart`, which has what it is drawn with.

## Build an app

`CarbonScaffold` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in Carbon's side navigation from 1024. With `CarbonScaffold.branches` each keeps its own pages.

Each page is a `CarbonScreen`. Its body scrolls by itself; give a form `maxWidth: 760`. Put fields in a `RawForm`, whose `submit()` checks them and shows each error under its field.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A blue border inside the control shows the focus. Tab and the arrow keys reach every control.
- Controls are as large for a finger as for a mouse, as in Carbon. `RawTapTargetScope` makes the area that takes a tap larger.

In a widget test that draws text, load the fonts first: `setUpAll(carbonLoadFonts)`.

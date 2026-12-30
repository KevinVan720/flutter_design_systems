Size and shape say what matters most, and the rest of a page stays plain Material. It suits an Android app, or any app that should feel lively.

## Change the colours

One colour makes a whole scheme, as in Material:

```dart
ExpressiveApp(
  theme: ExpressiveThemeData.from(
    seed: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ExpressiveThemeData.from(
    seed: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`variant` picks another of Material's nine ways to do that, and `contrastLevel` goes from -1 to 1. The colours for success and warning don't change, unless `harmonizeStatus` is true.

## Change the rest

`ExpressiveThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `motion` | `ExpressiveMotion(scheme:)`: `expressive`, whose springs go a little too far, `standard` or `none`. |
| `shapeScheme` | The corners: how round they are, and round, cut off, notched or stepped. |
| `density` | How tall controls are: `ExpressiveDensity.comfortable` or `compact`. |
| `type` | The text styles. `ExpressiveTextTheme.robotoFlex` and `jost` come with the package. |
| `glyphs` | Your own icons. |

A `style` changes one component or, from the theme, all of its kind. Any of the 35 shapes can be a component's, and it still changes when it is pressed:

```dart
ExpressiveFilledButton(
  style: const ExpressiveComponentThemeData(
    shape: WidgetStatePropertyAll(
      ExpressiveMaterialShapeBorder(
        ExpressiveMaterialShape.cookie9Sided,
      ),
    ),
  ),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:material_expressive_ui/material_expressive_parts.dart`, which has what it is drawn with.

## Build an app

`ExpressiveAppShell` shows an app's main pages in a bar at the bottom of a phone, in a rail from 600 wide and in a rail with labels from 1200. With `ExpressiveAppShell.branches` each keeps its own pages.

Each page is an `ExpressiveScaffold`. Its body scrolls by itself, so a `Row` in it can't stretch to the height of the page. A page's main action is its `floating` button, or in the `footer` of a form.

`ExpressiveSwipeActions` hides a row's actions behind it, so give people with a mouse a button for them too.

`ExpressiveTextField` takes part in a `Form` when it has a `validator`. For other controls check the value when the form is sent and give the problem to `errorText`; a picker takes it from an `ExpressiveFormField` round it.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A ring round the control shows the focus. Tab and the arrow keys reach every control.
- Roboto Flex has Latin, Greek and Cyrillic letters. Other scripts take the typefaces of the device.
- The area that takes a tap is at least 48 by 48, as in Material; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(expressiveLoadFonts)`.

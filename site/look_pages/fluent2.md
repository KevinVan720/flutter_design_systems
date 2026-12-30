The blue is for the one thing that a page is for, and people are shown by their faces. It suits an app for work with others, such as mail, a calendar, tasks or files.

## Change the colours

`brand` takes the place of Fluent's blue, in all the shades that Fluent uses:

```dart
Fluent2App(
  light: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
  ),
  dark: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Web or Windows

Fluent looks a little different on the web and in Windows. The components have the web's look; for that of Windows:

```dart
Fluent2App(
  flavor: Fluent2Flavor.windows,
  home: const HomePage(),
)
```

## Change the rest

`customize` changes the light and the dark theme at once:

```dart
Fluent2App(
  customize: (theme) => theme.copyWith(
    motion: Fluent2MotionTokens.none,
  ),
  home: const HomePage(),
)
```

| Value | What it changes |
| --- | --- |
| `shapeScheme` | The corners. |
| `strokes` | How thick lines, borders and the focus ring are. |
| `shadows`, `brandShadows` | The shadows. `Fluent2Shadows.flat` has none. |
| `typeface`, `monoTypeface` | Your own typefaces. |
| `motion` | How things move. |
| `components` | A style for every component of one kind. |

`density` on `Fluent2App` makes controls lower, and a component's own `style` changes that one.

To change more, copy a component into your app and import `package:fluent2_design_ui/fluent2_design_parts.dart`, which has what it is drawn with.

## Build an app

`Fluent2AppShell` shows an app's main pages in a bar at the bottom of a phone, in a rail from 640 wide and in a pane at the side from 1024. With `Fluent2AppShell.branches` each keeps its own pages.

Each page is a `Fluent2Scaffold`: a top bar, the content, at most 1120 wide, and a `footer` for its buttons. Its body scrolls by itself.

In a `Fluent2Form`, `Fluent2Form.submit(context)` checks every `Fluent2TextFormField`, shows each error under its field and moves the focus to the first.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A double ring shows the focus, on light and dark backgrounds. Tab and the arrow keys reach every control.
- The few texts that only Fluent has are in English. Extend `Fluent2LocalizationsEn` for another language.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(fluent2LoadFonts)`.

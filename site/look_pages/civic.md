Nothing is there only to decorate, and one filled button says what happens next. It suits a service that everybody has to be able to use, such as a permit, a booking or a health app.

## A service, page by page

A service is a row of pages: a start page with `CivicButton.start`, one page for each question, one to check the answers and one that says it is done.

`CivicPageBody` is such a page: the way back, the errors, the heading, what is asked and its one `action`. It scrolls by itself.

## Change the colours

The buttons, links and marks are blue. For a colour of your own make a theme for light and one for dark mode; `danger`, `success` and `focus` are for the colours that carry a meaning:

```dart
CivicApp(
  theme: CivicThemeData.from(
    action: const Color(0xFF00586A),
    brightness: Brightness.light,
  ),
  darkTheme: CivicThemeData.from(
    action: const Color(0xFF66C8DA),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`CivicThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `edge` | The solid edge under a button: how deep it is, its colour and whether a press sinks onto it. `CivicEdge.flat` has none. |
| `fieldSide` | The border of a field, a select and a date. |
| `noticeRule` | How thick the line beside a hint, a warning or an error is. |
| `underline` | The line under a link, and when it shows. |
| `tabForm`, `tagForm` | Tabs with a line or a box, tags tinted or solid. |
| `shapeScheme` | The corners. Fields and checkboxes stay square until the small one is over 4. |
| `density` | How tall controls and rows are. |
| `glyphs` | Your own icons. |

A `style` changes one component or, from the theme, all of its kind:

```dart
CivicButton(
  style: CivicButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component into your app and import `package:civic_ui/civic_parts.dart`, which has what it is drawn with.

## Build an app

For an app with several main pages, `CivicAppShell` shows them in a bar at the bottom of a phone, in a rail from 600 wide and in a navigation at the side from 1024. With `CivicAppShell.branches` each keeps its own pages. A page that lists things is a `CivicScreen`.

Civic's fields don't take part in a `Form`: check the answers when the button is pressed and give each problem to its field's `errorText`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- Yellow over a dark bar shows the focus, in light and dark mode. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(civicLoadFonts)`.

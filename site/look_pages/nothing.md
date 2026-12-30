One accent colour marks the one thing that matters on a page. It suits an app that says little and says it large, such as a clock, a recorder or the weather.

## Use dots for numbers

`textTheme.figure` draws numbers with dots: hours, days, counts. Don't set words in it, as dots are slow to read.

## Change the colours and the rest

```dart
NothingThemeData.dark(
  accent: const Color(0xFFD71921),
  // Titles in the typeface of the text.
  titles: NothingTitles.plain,
  // Numbers without dots.
  figures: NothingFigures.plain,
  corners: const NothingCorners.all(8),
  density: NothingDensity.compact,
  typeface: const RawTypeface(family: 'Inter'),
)
```

Without a `density` controls are lower on a desktop than on a phone. A `style` changes one component or, from the theme, all of its kind:

```dart
// Every card.
NothingThemeData.light(
  cardStyle: NothingStyle.from(
    borderRadius: BorderRadius.circular(12),
  ),
)

// One card.
NothingCard(
  style: NothingStyle.from(
    backgroundColor: const Color(0xFFFFFFFF),
  ),
  child: const Text('Studio B'),
)
```

## Build an app

`NothingScaffold` shows an app's main pages in a floating bar at the bottom of a phone, in a rail from 600 wide and in a sidebar from 1024. With `NothingScaffold.branches` each keeps its own pages.

A page that scrolls is a `CustomScrollView` with a `NothingSliverAppBar` and a `NothingSliverPage`. Its content is at most 1200 wide; give both `maxWidth: 760` for a form or a page of settings.

Give a page one `NothingButton.primary`. `NothingTextField` takes part in Flutter's `Form`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- An outline shows the focus. Tab and the arrow keys reach every control.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 36; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(nothingLoadFonts)`.

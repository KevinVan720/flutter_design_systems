A page starts with its title in an empty upper third, so that what people press is lower down. It suits an app for a large phone, such as settings, health or a gallery.

## Change the colours

`OneColors.from` makes all colours from one, as a phone does from its wallpaper. With `page: true` the page and the groups take a little of it too:

```dart
OneThemeData.light(
  colors: OneColors.from(
    const Color(0xFF3F8F5B),
    page: true,
  ),
)
```

## Change the rest

`OneFeel` holds the corners, the lines between rows, the empty space over a page, how thick a slider is, how much a press darkens and how deep the shadows are. Set it for the whole app, for one kind of component or for one:

```dart
// The whole app: no empty space over a page.
OneThemeData.light(
  feel: const OneFeel(headroom: 0),
)

// Every slider.
OneThemeData.light(
  sliderStyle: const OneFeel(track: 28).asStyle(),
)

// One group.
OneListGroup(
  style: const OneFeel(
    corners: 0.5,
    lines: false,
  ).asStyle(),
  children: rows,
)
```

The theme also takes a `density`, a `typeface` of your own and `bar: OneBarPlace.fixed`, which puts a phone's bar at the bottom edge instead of floating.

## Build an app

`OneScaffold` shows an app's main pages in a floating bar at the bottom of a phone, with the main action beside it, in a column of icons from 760 wide and in a list with names from 1100. With `OneScaffold.branches` each keeps its own pages.

Each page is a `OneScreen`, whose large title shrinks into the bar as it scrolls. Its content is at most 1200 wide; give a form or a page of settings `maxWidth: OneScreen.forms`. The main action of a page floats at the bottom, as `OneFootButtons` in `foot`.

`OneTextField` takes part in Flutter's `Form`.

## Languages and accessibility

- For more languages set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. The components' own texts come in 30 of them, and dates and numbers follow.
- Give every control without text a `semanticLabel`.
- A ring round the control shows the focus. Tab and the arrow keys reach every control.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(oneLoadFonts)`.

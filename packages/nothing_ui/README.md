# nothing_ui

Flutter controls in black, white and grey: pills and discs, figures made of dots, page names in a slab serif that shrink
into the bar. One accent marks the one thing that matters.

The look follows the interface of Nothing OS 5. The package is independent: Nothing Technology neither made nor endorsed
it.

## Install

```sh
flutter pub add nothing_ui
```

The typefaces come with the package: Geist for words, Geist Mono for clocks and code, one face of dots for figures and
one slab serif for the names of pages.

## A first app

```dart
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    title: 'Hello',
    theme: NothingThemeData.light(),
    darkTheme: NothingThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: NothingButton.primary(
          onPressed: () => showNothingToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Making it yours

```dart
NothingThemeData.dark(
  accent: const Color(0xFFD71921),
  titles: NothingTitles.plain, // the names of pages in the words' typeface
  figures: NothingFigures.plain, // figures without dots
  corners: const NothingCorners.all(8),
  density: NothingDensity.compact, // a desktop's sizes on every screen
  typeface: const RawTypeface(family: 'Inter'), // from ui_core
)
```

Without a `density` the parts take a phone's sizes on a phone and smaller ones on a desktop. A style changes one kind of
part in the theme, or one part where it stands, and the nearest one wins:

```dart
// Every card.
NothingThemeData.light(
  cardStyle: NothingStyle.from(borderRadius: BorderRadius.circular(12)),
)

// One card.
NothingCard(
  style: NothingStyle.from(backgroundColor: const Color(0xFFFFFFFF)),
  child: const Text('Studio B'),
)
```

## Using it well

- Give a page one `NothingButton.primary`, for what the page is for.
- Set hours, days and counts in `textTheme.figure`, and words never: dots are read slowly.
- Keep the accent for one thing on a page: the day that is picked, the hand of a timer.

## Wide windows

What stands in a `NothingSliverPage` is at most 1200 wide, in the middle of the window, and the bar over it puts its name
and buttons at the same edges. Give both `maxWidth: 760` for a form or a page of settings, or `double.infinity` to fill the
window.

## Tap targets

A finger's tap reaches at least 40 by 36, a pointer's 24 by 24, also where a part is drawn smaller. For a platform's own guideline
put ui_core's `RawTapTargetScope` round the app.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, scaffold, page route, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
| Actions | button, icon button, floating action button, button group, toggle group, split button, link |
| Forms | text field, search, password, number, one-time code and tag fields, select, combobox, checkbox, checkbox group, radio group, switch, slider, range slider, rating, segmented button, chip, file upload, colour picker, dial, wheel and ruler pickers |
| Dates and times | calendar, date field, time field, and pickers for a date, a range of dates, and a date with its time |
| Lists and data | card, list tile, list group, section header, disclosure, accordion, table, data table, description list, reorderable list, swipe actions, refresh indicator, tree, timeline, chat bubble |
| Containers | scroll area, split view, carousel, media, avatar, avatar group, tag, divider, keyboard key |
| Overlays | dialog, sheet, side sheet, action sheet, popover, hover card, tooltip, tour, menu, context menu, command palette, toast |
| Feedback | banner, badge, status view, progress bar, spinner, skeleton, meter |
| Chats and work | arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line chart, bar chart, area chart, scatter chart, donut chart, heatmap, gauge, sparkline, stat |

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) and the icons (Apache License 2.0) carry their own
licences; see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

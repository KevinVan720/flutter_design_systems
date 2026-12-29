# nothing_ui

Flutter controls in black, white and grey: pills and discs, figures made of dots, page names in a slab serif that shrink
into the bar. One accent marks the one thing that matters.

An independent Flutter look after Nothing OS 5, not affiliated with or endorsed by Nothing Technology.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/nothing_ui/screenshots/desktop_dark.webp" width="72.7%" alt="The Nothing OS look on a 1024 × 768 desktop in dark mode: a dial with a yellow hand, the day's hours in figures made of dots, and the day's plan.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/nothing_ui/screenshots/phone_dark.webp" width="25.2%" alt="The Nothing OS look on a 375 × 812 phone in dark mode: projects on tiles, each with a row of dots for the hours used.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/nothing_ui/screenshots/desktop_light.webp" width="72.7%" alt="The Nothing OS look on a 1024 × 768 desktop in light mode: the week's hours as columns of dots, and a row of dots for the weekly target.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/nothing_ui/screenshots/phone_light.webp" width="25.2%" alt="The Nothing OS look on a 375 × 812 phone in light mode: the running timer as a dial of fine strokes with a yellow hand, over questions from agents.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=nothing) · [API
reference](https://pub.dev/documentation/nothing_ui/latest/)

## Install

```sh
flutter pub add nothing_ui
```

The typefaces come with the package: Geist for words, Geist Mono for clocks and code, one face of dots for figures and
one slab serif for the names of pages.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Nothing OS:
`dart run skills@ get --skill nothing-ui-screens` puts it in your app. In an app with no folder of your agent yet, add
`--agent claude`, `cursor`, `codex` or another the command lists.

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

## Pages

`NothingApp` is the whole app, and `NothingApp.router` takes a router. `NothingScaffold` puts the app's places in a
floating bar at a phone's foot, in a rail or in a sidebar, by the window's width; `NothingScaffold.branches` keeps a
navigator for each of them. A page opens with `NothingPageRoute`, or as a `NothingPage` in a router's list, and on iOS a
swipe from the edge closes it.

In an app that stands on another app widget, one `NothingHost` goes round every page:

```dart
CupertinoApp(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  builder: (context, page) => NothingHost(child: page!),
  home: const Today(),
)
```

## Using it well

- Give a page one `NothingButton.primary`, for what the page is for.
- Set hours, days and counts in `textTheme.figure`, and words never: dots are read slowly.
- Keep the accent for one thing on a page: the day that is picked, the hand of a timer.

## Wide windows

What stands in a `NothingSliverPage` is at most 1200 wide, in the middle of the window, and the bar over it puts its
name and buttons at the same edges. Give both `maxWidth: 760` for a form or a page of settings, or `double.infinity` to
fill the window.

## Without a pointer

- Every part is used from the keyboard, and an outline shows where the focus is.
- A screen reader hears each control by its own name, also one that stands in a row or on a card. A button with only an
  icon needs a `semanticLabel`.
- Under a right-to-left `Directionality` every part mirrors. The parts speak ui_core's languages; an app adds its own
  words in `localizationsDelegates`.
- Text up to 200 % makes a control taller; it does not cut its words.
- With Reduce Motion pages fade in place, and the marks of running work stand still.

## Tap targets

A finger's tap reaches at least 40 by 36, a pointer's 24 by 24, also where a part is drawn smaller. For a platform's own
guideline put ui_core's `RawTapTargetScope` round the app.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, scaffold, page route, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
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

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) and the icons (Apache License 2.0) carry their own
licences; see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

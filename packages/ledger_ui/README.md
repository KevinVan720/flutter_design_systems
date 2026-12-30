# ledger_ui

A design system for Flutter that looks like an account book: warm paper, thin lines in place of boxes, serif headings
and amounts in columns. One large number is what a page is about, and dots lead from a name to its amount. It suits an
app with money or records, such as a budget, invoices or a reading list.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/desktop_light.webp" width="71.9%" alt="Ledger on a 1024 × 768 desktop in light mode: a week as an open book, the hours of each day on one page and the entries on the other.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/phone_light.webp" width="26%" alt="Ledger on a 402 × 874 phone in light mode: a running timer in large serif numbers on ruled paper, the hours in columns, a question in blue ink.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Ledger on a 1024 × 768 desktop in dark mode: the day's hours in ruled columns on dark paper, the running timer, and what an agent asks in blue.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/phone_dark.webp" width="26%" alt="Ledger on a 402 × 874 phone in dark mode: a week's report in ruled rows, the hours of people and agents in serif numbers, then who worked on what.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger) · [API reference](https://pub.dev/documentation/ledger_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger), a sample app, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

## Install

```sh
flutter pub add ledger_ui lucide_icons_flutter
```

`lucide_icons_flutter` has the icons that the examples use.

For a coding agent, the package has a skill: `dart run skills@ get --skill ledger-ui-screens` puts it in your app.

## A first app

```dart
import 'package:ledger_ui/ledger_ui.dart';

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: LedgerScreen(
      topBar: LedgerTopBar(title: Text('Books')),
      body: LedgerRows(children: [LedgerRow(title: Text('Middlemarch'))]),
    ),
  ),
);
```

`LedgerApp` is the whole app, with the theme, page transitions and toasts. In a `MaterialApp`, `CupertinoApp` or
`WidgetsApp`, put a `LedgerHost` in the `builder:`.

## Components

| Group | Components |
|---|---|
| Actions | button, icon button, floating action button, button group, toolbar, toggle group, split button, slide to confirm, link, keyboard key |
| Inputs | text field, text area, mentions, search field, password field, input group, one-time code, number field, select, combobox, multi-select, checkbox, checkbox group, radio group, switch, slider, range slider, segmented control, chips, rating, file upload, date picker, date range picker, time picker, date-time picker, inline calendar, wheel picker, ruler picker, dial picker, color picker, form field |
| Navigation | app bar, bottom navigation bar, navigation rail, navigation drawer, tabs, breadcrumbs, pagination, step progress, page indicator dots, menu bar, command palette, app shell |
| Containers | card, list row, grouped list, section header, disclosure, accordion, table, data table, divider, scroll area, resizable panels, carousel, reorderable list, board, animated rows, swipe actions, pull to refresh, tree view, timeline, chat bubble, followed list, arriving text, code block, sound bars, avatar, avatar group, count badge, tag, media with fallback, empty state, description list |
| Overlays | dialog, bottom sheet, side sheet, action sheet, popover, hover card, tooltip, tour, image viewer, menu, toast or snackbar, banner |
| Feedback | linear progress, circular progress, skeleton, status view, work mark, swap, meter |
| Charts | line chart, bar chart, area chart, scatter chart, pie or donut chart, heatmap, gauge, sparkline, stat tile, counter |

It also has `LedgerFigure`, `LedgerAmount` and `LedgerLeader` for money, `LedgerMonthRule` and `LedgerSeal`.

## Documentation

- [Ledger's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/): its colours, what else can be changed, and how to build an
  app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/ledger_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. Instrument Serif, Inter Tight and IBM Plex Mono come with the package under the SIL Open Font License
1.1, and the icons are Lucide's (ISC and MIT). See [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

# ant_design_ui

Ant Design for Flutter: white cards on pale grey, thin lines, one blue for what matters, and the wave after a click. A
wide window gets Ant Design's parts, a phone gets Ant Design Mobile's.

An independent Flutter version of the open-source Ant Design, not affiliated with or endorsed by Ant Group.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ant_design_ui/screenshots/desktop_light.webp" width="71.9%" alt="Ant Design on a 1024 × 768 desktop in light mode: a board of tasks in four grey columns of white cards, beside a deep blue side menu.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ant_design_ui/screenshots/phone_light.webp" width="26%" alt="Ant Design on a 402 × 874 phone in light mode: the week's total on a round gauge, and the hours of each day as blue bars.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ant_design_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Ant Design on a 1024 × 768 desktop in dark mode: questions from agents on dark cards, with one blue button each, beside the side menu.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ant_design_ui/screenshots/phone_dark.webp" width="26%" alt="Ant Design on a 402 × 874 phone in dark mode: projects on cards with a tag for the stage, bars for their hours, people and agents.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ant) · [API
reference](https://pub.dev/documentation/ant_design_ui/latest/)

## Install

```sh
flutter pub add ant_design_ui
```

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Ant Design:
`dart run skills@ get --skill ant-design-ui-screens` puts it in your app. In an app with no folder of your agent yet, add
`--agent claude`, `cursor`, `codex` or another the command lists.

The words are in the device's own typeface, as Ant Design's are. 563 of its icons come with the package.

## A first app

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

void main() => runApp(
  AntApp(
    title: 'Hello',
    theme: AntThemeData.light(),
    darkTheme: AntThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: AntButton(
          type: AntButtonType.primary,
          onPressed: () => showAntMessage(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Making it yours

```dart
AntThemeData.light(
  primary: AntHue.purple.color, // or any colour: its ten steps are worked out
  density: AntDensity.compact, // the compact look, on a computer
  formFactor: AntFormFactor.desktop, // the same parts at every width
)
```

A style changes one kind of part in the theme, or one part where it stands, and the nearest one wins:

```dart
// Every card.
AntThemeData.light(
  cardStyle: AntStyle.from(borderRadius: BorderRadius.circular(4)),
)

// One card.
AntCard(
  style: AntStyle.from(backgroundColor: const Color(0xFFFAFAFA)),
  title: const Text('Harbour film'),
)
```

## Using it well

- Give a page one button of `AntButtonType.primary`, for what the page is for. The others keep the plain edge, or are
  `AntButtonType.text` in a row of tools.
- Put what belongs together in an `AntCard`, and leave the page behind the cards pale grey.
- Say what happened with `showAntMessage`, a line at the top that goes by itself. Keep `AntAlert` for what must stay on
  the page, and `showAntConfirm` for what can't be undone.
- Use the state colours only for what they say: green for done, yellow for care, red for wrong.

## Pages

`AntApp` is the whole app, and `AntApp.router` takes a router. `AntLayout` puts the app's places in a side menu and a
header, and on a phone in a bar at the foot. `AntLayout.branches` makes both from one list and keeps the pages opened in
each place. A page opens with `AntPageRoute`, or as an `AntPage` in a router's list.

In an app that stands on another app widget, one `AntHost` goes round every page:

```dart
CupertinoApp(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  builder: (context, page) => AntHost(child: page!),
  home: const Today(),
)
```

A page's content reads best at most 1200 wide, in the middle of a wide window, and a form at most 760.

## Computer and phone

Below 600 the window has the phone's parts and sizes; `formFactor` keeps one of the two at every width. The code stays the
same: an `AntSelect` opens a list on a computer and a wheel in a sheet on a phone.

- Every part is used from the keyboard, with a line round what has the focus, as in Ant Design.
- A screen reader hears each control by its own name. A button with only an icon needs a `semanticLabel`.
- Under a right-to-left `Directionality` every part mirrors. The parts speak ui_core's languages; an app adds its own
  words in `localizationsDelegates`.
- Text up to 200 % makes a control taller; it does not cut its words.
- With Reduce Motion pages and dialogs change without moving. With more contrast asked for, lines and words get stronger.

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, host, layout, side menu, page route, menu, menu bar, nav bar, tab bar, tabs, breadcrumb, pagination, steps, toolbar, action bar |
| Actions | button, button group, link, dropdown, float button, slide and hold to confirm |
| Forms | form, input, search, password, number, one-time code, mentions, sender, select, multi-select, autocomplete, checkbox, checkbox group, radio group, switch, slider, range slider, rate, segmented, checkable tag, upload, colour picker, wheel, dial and ruler pickers |
| Dates and times | calendar, date picker, range picker, time picker |
| Lists and data | card, list, collapse, table, data table, descriptions, statistic, tree, timeline, board, reorderable list, swipe actions, pull to refresh |
| Pictures and small parts | avatar, avatar group, badge, tag, divider, key, image viewer, carousel, scroll area, splitter |
| Over the page | modal, confirm, drawer, popup, action sheet, popover, tooltip, tour, context menu, command palette, message |
| Feedback | alert, result, empty, progress, spin, skeleton, meter |
| People and agents | chat bubble, arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line, bar, area, scatter and pie chart, heatmap, gauge, sparkline |

Most of them are Ant Design's own. Those it does not have, such as the board and the heatmap, are drawn with its colours,
sizes and movements.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. The values, shapes and icons come from [Ant Design](https://github.com/ant-design/ant-design), [Ant Design
Mobile](https://github.com/ant-design/ant-design-mobile) and [Ant Design
Icons](https://github.com/ant-design/ant-design-icons), all under the MIT licence; the typeface for code is DejaVu Sans
Mono. Their licences are in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

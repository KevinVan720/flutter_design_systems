# backlit_ui

Backlit is a design system for Flutter lit from behind: buttons and panels stand in front of a wall with a lamp behind
them, and fields, sliders and switches are openings in it with light inside.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/desktop_light.webp" width="72.7%" alt="Backlit on a 1024 × 768 desktop in light mode: the running task on a panel with a lamp behind it, questions from agents and the day's plan.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/phone_light.webp" width="25.2%" alt="Backlit on a 375 × 812 phone in light mode: the week's hours as openings in the wall, filled with amber light.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Backlit on a 1024 × 768 desktop in dark mode: three projects on panels, with light behind the one that waits for an answer.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/phone_dark.webp" width="25.2%" alt="Backlit on a 375 × 812 phone in dark mode: the running task lit from behind, over questions from agents.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit) · [API reference](https://pub.dev/documentation/backlit_ui/latest/)

Stint, a sample app, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=settings"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/settings_light.webp" width="96" alt="Settings, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=backlit&page=settings"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/backlit_ui/screenshots/stint/settings_dark.webp" width="96" alt="Settings, dark mode"></a>
</p>

## Install

```sh
flutter pub add backlit_ui
```

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Backlit:
`dart run skills@ get --skill backlit-ui-screens` puts it in your app. In an app with no folder of your agent yet, add
`--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(),
    darkTheme: BacklitThemeData.dark(),
    home: Center(
      child: BacklitButton.primary(onPressed: () {}, child: const Text('Save')),
    ),
  ),
);
```

`BacklitApp` is the whole app, with no other import. `BacklitEffects` says how much light there is: `full`, `quiet`,
`plain` with none, or values of your own, for the app, for one kind of component or for a single one.

## Components

| Group | Components |
|---|---|
| Shell and navigation | app, scaffold, page route, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
| Actions | button, icon button, floating action button, button group, toggle group, split button, link |
| Forms | text field, search, password, number, one-time code and tag fields, select, combobox, checkbox, checkbox group, radio group, switch, slider, range slider, rating, segmented button, chip, file upload, colour picker, and pickers for a date, a range of dates and a time |
| Lists and data | card, list tile, list group, section header, disclosure, accordion, table, data table, scroll area, split view, carousel, reorderable list, swipe actions, tree, timeline, chat bubble, avatar and more |
| Overlays | dialog, sheets, action sheet, popover, hover card, tooltip, tour, menu, context menu, command palette, toast |
| Feedback | banner, badge, status view, progress bar, spinner, skeleton, meter |
| Chats and work | arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line chart, bar chart, area chart, scatter chart, donut chart, heatmap, gauge, sparkline, stat |

## Documentation

- [Backlit's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit/): when to use it, the colours of the light and how to turn it down.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/backlit_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

## Licence

BSD 3-Clause. The typefaces, Hanken Grotesk and Overpass Mono, come with the package under the SIL Open Font License
1.1; see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

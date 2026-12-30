# liquid_glass_design_ui

A design system for Flutter in the manner of Apple's Liquid Glass: controls of glass that bend and blur the page under
them. The page itself is still and opaque, and only what controls it is glass. It suits an app that should feel at home
on a new iPhone, with pictures, maps or lists under its bars.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/desktop_light.webp" width="71.9%" alt="Liquid Glass on a 1024 × 768 desktop in light mode: a project's chat with three pictures under glass tabs, beside a glass sidebar.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/phone_light.webp" width="26%" alt="Liquid Glass on a 402 × 874 phone in light mode: questions from agents on white cards, the running timer and the main pages on bars of glass over them.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Liquid Glass on a 1024 × 768 desktop in dark mode: the week's hours as blue bars, the running timer on a bar of glass, beside a glass sidebar.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/phone_dark.webp" width="26%" alt="Liquid Glass on a 402 × 874 phone in dark mode: tasks that show through the glass of the running timer and the bar of main pages.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass) · [API reference](https://pub.dev/documentation/liquid_glass_design_ui/latest/)

[Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass), a sample app, in light and dark mode:

<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/today_light.webp" width="96" alt="Today, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/tasks_light.webp" width="96" alt="Tasks, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/detail_light.webp" width="96" alt="A task, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/projects_light.webp" width="96" alt="Projects, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/time_light.webp" width="96" alt="Time, light mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/chats_light.webp" width="96" alt="Chats, light mode"></a>
</p>
<p>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=today"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/today_dark.webp" width="96" alt="Today, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=tasks"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/tasks_dark.webp" width="96" alt="Tasks, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=detail"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/detail_dark.webp" width="96" alt="A task, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=projects"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/projects_dark.webp" width="96" alt="Projects, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=time"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/time_dark.webp" width="96" alt="Time, dark mode"></a>
<a href="https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=liquid_glass&page=chats"><img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/liquid_glass_design_ui/screenshots/stint/chats_dark.webp" width="96" alt="Chats, dark mode"></a>
</p>

An independent package, not affiliated with or endorsed by Apple. Liquid Glass is Apple's name for the material of its own
platforms.

## Install

```sh
flutter pub add liquid_glass_design_ui
```

In a browser it needs WebAssembly: `flutter run -d chrome --wasm`.

For a coding agent, the package has a skill: `dart run skills@ get --skill liquid-glass-design-ui-screens` puts it in your app.

## A first app

```dart
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() => runApp(
  const GlassApp(
    home: Column(
      children: [
        GlassNavigationBar(title: Text('Books')),
        GlassListSection(
          children: [GlassListRow(title: Text('Middlemarch'))],
        ),
      ],
    ),
  ),
);
```

`GlassApp` is the whole app, with the theme, page transitions and toasts. In a `MaterialApp`, `CupertinoApp` or
`WidgetsApp`, put a `GlassHost` in the `builder:`.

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

It also has `Glass`, `GlassGroup` and `GlassUnfold`, for glass of your own. The icons are yours to choose.

## Documentation

- [Liquid Glass's page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/): the glass, colours, speed, the web and how to
  build an app with it.
- [Components](https://wenkaifan0720.github.io/flutter_design_systems/docs/): each one live, with its code.
- [API reference](https://pub.dev/documentation/liquid_glass_design_ui/latest/)

It needs Flutter 3.47.0 or later and runs on Android, iOS, macOS and the web. It has not been
tried on Windows and Linux.

## Licence

BSD 3-Clause, in [LICENSE](LICENSE).

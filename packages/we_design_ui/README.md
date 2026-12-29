# we_design_ui

WeUI for Flutter: white rows from edge to edge on pale grey, one green button in the middle of the page, half-screen
dialogs, wheels and a dark toast. A phone gets WeUI's own sizes; a wide window gets the same parts in blocks and columns.

An independent Flutter version of the open-source WeUI, not affiliated with or endorsed by Tencent.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/we_design_ui/screenshots/desktop_light.webp" width="72.7%" alt="A project's talk on a light desktop: white bubbles on pale grey, with a rail of places and the list of projects at its side.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/we_design_ui/screenshots/phone_light.webp" width="25.2%" alt="Today on a light phone: white cards on pale grey, each question with its two answers at its foot, and the running timer over a bar of five places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/we_design_ui/screenshots/desktop_dark.webp" width="72.7%" alt="The board of tasks on a dark desktop: four columns of near-black cards and one green button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/we_design_ui/screenshots/phone_dark.webp" width="25.2%" alt="The same talk on a dark phone, a question with its answers in a card, and the field for a message at the foot.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=weui) · [API
reference](https://pub.dev/documentation/we_design_ui/latest/)

## Install

```sh
flutter pub add we_design_ui
```

The words are in the device's own typeface, as WeUI's are. Its icons come with the package.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like WeUI:
`dart run skills@ get --skill we-design-ui-screens` puts it in your app. In an app with no folder of your agent yet,
add `--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:we_design_ui/we_design_ui.dart';

void main() => runApp(
  WeApp(
    title: 'Hello',
    theme: WeThemeData.light(),
    darkTheme: WeThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: WeButton.primary(
          onPressed: () => showWeToast(
            context,
            const Text('Saved'),
            icon: const WeIcon(WeIcons.doneFilled),
          ),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Making it yours

```dart
WeThemeData.light(
  accent: const Color(0xFF0A7CFF), // the main button, the open place, what is on
  care: true, // WeUI's care mode: words and colours stand out more
  corners: const WeCorners(control: 4), // of buttons and fields
)
```

A reader who asks their device for more contrast gets care mode by itself.

A style changes one kind of part in the theme, or one part where it stands, and the nearest one wins:

```dart
// Every card.
WeThemeData.light(
  cardStyle: WeStyle.from(borderRadius: BorderRadius.circular(4)),
)

// One card.
WeCard(
  style: WeStyle.from(backgroundColor: const Color(0xFFFAFAFA)),
  child: const Text('Harbour film'),
)
```

## Using it well

- Give a page one `WeButton.primary`, for what the page is for, in the middle of the page and not from side to side.
- Put rows and fields into a `WeListGroup`. On a phone it goes from edge to edge, so the page needs no margin; words and
  controls that stand on the page itself get a `Padding` of 16.
- Keep `showWeToast` for what went well. What went wrong is said beside the field or in a `WeDialog`.
- Ask for one choice in a half-screen dialog (`showWeBottomSheet`) and for one of a few actions in `showWeActionSheet`. In
  a wide window they are a dialog in the middle and a menu where the reader pressed.
- Words to press are blue-grey, not green. Green is the main button, the open place and what is on.

## Pages

`WeApp` is the whole app, and `WeApp.router` takes a router. `WeScaffold` puts the app's places in a bar at the foot, and in
a window from 640 on at the side. A page opens with `WePageRoute`, or as a `WePage` in a router's list.

In an app that stands on another app widget, one `WeHost` goes round every page:

```dart
CupertinoApp(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  builder: (context, page) => WeHost(child: page!),
  home: const Today(),
)
```

A page's content is at most 1200 wide, in the middle of a wide window; a form reads best at most 760.

## For every reader

- Every part is used from the keyboard, with a line in the colour of the text round what has the focus.
- A screen reader hears each control by its own name. A button with only an icon needs a `semanticLabel`.
- Under a right-to-left `Directionality` every part mirrors. The parts speak ui_core's languages; an app adds its own
  words in `localizationsDelegates`.
- Text up to 200 % makes a control taller; it does not cut its words.
- With Reduce Motion pages and dialogs change without moving.

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, host, scaffold, navigation bar, rail and side bar, app bar, large title, page route, tab bar, menu bar, breadcrumb, pagination, page dots, step progress, toolbar |
| Actions | button, icon button, button group, toggle group, split button, link, menu, context menu, floating button, slide and hold to confirm |
| Forms | text field, search, password, number, one-time code, mentions, select, combobox, tag input, checkbox, checkbox group, radio group, switch, slider, range slider, rating, segmented button, chip, file upload, colour picker, wheel, dial and ruler pickers |
| Dates and times | calendar, date field, date picker, date range picker, time field |
| Lists and data | list group, list tile, card, accordion, table, data table, description list, stat, tree, timeline, board, reorderable list, swipe actions, pull to refresh |
| Pictures and small parts | avatar, avatar group, badge, tag, divider, key, image viewer, carousel, scroll area, split view |
| Over the page | dialog, half-screen dialog, side sheet, action sheet, popover, tooltip, tour, command palette, toast |
| Feedback | banner, status view, progress bar, spinner, skeleton, meter, gauge |
| People and agents | chat bubble, arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line, bar, area, scatter and donut chart, heatmap, sparkline |

WeUI has about a third of them. The others are drawn with its colours, lines, corners and sizes.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. The values, shapes and most of the icons come from [WeUI](https://github.com/Tencent/weui) and [WeUI for mini
programs](https://github.com/wechat-miniprogram/weui-miniprogram), both under the MIT licence; the typeface for code is
DejaVu Sans Mono. Their licences are in [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

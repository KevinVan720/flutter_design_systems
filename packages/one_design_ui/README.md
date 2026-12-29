# one_design_ui

Flutter controls for one hand: a page rests with its name in an empty upper third, and what you press stands within
reach of the thumb. White groups on pale grey, one blue for what is on, and buttons that float over the page.

An independent Flutter look after One UI 9, not affiliated with or endorsed by Samsung. It has none of Samsung's artwork,
icons or typefaces.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/one_design_ui/screenshots/desktop_light.webp" width="71.9%" alt="The One UI look on a 1024 × 768 desktop in light mode: projects with their hours on the left, the talk of the open one on the right, on pale grey.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/one_design_ui/screenshots/phone_light.webp" width="26%" alt="The One UI look on a 402 × 874 phone in light mode: the running timer in the upper third, the buttons within reach of the thumb.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/one_design_ui/screenshots/desktop_dark.webp" width="71.9%" alt="The One UI look on a 1024 × 768 desktop in dark mode: the running timer, the week's hours as bars, and questions from agents on dark cards.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/one_design_ui/screenshots/phone_dark.webp" width="26%" alt="The One UI look on a 402 × 874 phone in dark mode: the week's total alone in the upper third, the days as bars under it, and a floating bar.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=one_ui) · [API reference](https://pub.dev/documentation/one_design_ui/latest/)

## Install

```sh
flutter pub add one_design_ui
```

The typefaces come with the package: Figtree, and Geist Mono for code.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like One UI:
`dart run skills@ get --skill one-design-ui-screens` puts it in your app. In an app with no folder of your agent yet,
add `--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:one_design_ui/one_design_ui.dart';

const tasks = ['Water the plants', 'Call the printer'];

void main() => runApp(
  OneApp(
    title: 'Hello',
    home: OneScreen(
      appBar: const OneSliverAppBar(title: Text('Today')),
      slivers: [
        OneSliverListGroup(
          itemCount: tasks.length,
          itemBuilder: (context, index) =>
              OneListTile(title: Text(tasks[index])),
        ),
      ],
    ),
  ),
);
```

`OneApp` follows the system's light or dark look unless you give it a `brightness`.

## Making it yours

`OneFeel` holds what you can turn: the accent, how round the corners are and how far they run into the sides, the
lines between rows, the empty part over a page, how solid the floating bars are, how thick a slider is, how much a
press darkens and how deep the shadows are. The same object goes in three places, and the nearest one wins, value by
value:

```dart
// The whole app: no empty part over a page.
OneThemeData.light(feel: const OneFeel(headroom: 0))

// One kind of part.
OneThemeData.light(sliderStyle: const OneFeel(track: 28).asStyle())

// One part.
OneListGroup(
  style: const OneFeel(corners: 0.5, lines: false).asStyle(),
  children: rows,
)
```

`OneColors.from` makes a set of colours from one, as a phone does from its wallpaper; with `page: true` the page and
the groups take a breath of it too:

```dart
OneThemeData.light(colors: OneColors.from(const Color(0xFF3F8F5B), page: true))
```

The theme has three more settings: `bar` puts a phone's bar at its foot in place of floating (`OneBarPlace.fixed`),
`density` brings the parts closer together, and `typeface` sets your own typeface.

## Phones and wide windows

`OneScaffold` holds an app's places. On a phone they are a floating bar as wide as its tabs, with the main action
beside it. From 760 wide they are icons at the side, and from 1100 a list with names. A dialog opens near what was
pressed there, and at the foot of a phone.

`OneScaffold.branches` keeps a navigator for each place. A page opens with `OnePageRoute`, or as a `OnePage` in a
router's list. In an app that stands on another app widget, one `OneHost` goes round every page:

```dart
MaterialApp(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  builder: (context, page) => OneHost(child: page!),
  home: const Today(),
)
```

A page doesn't run over a wide window: `OneScreen` keeps its content 1200 wide in the middle of the room, and
`maxWidth: OneScreen.forms` makes it 760 for a form or settings. Any other width goes too.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.19.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) and the icons (Lucide, ISC; Phosphor, MIT) carry their own
licences; see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
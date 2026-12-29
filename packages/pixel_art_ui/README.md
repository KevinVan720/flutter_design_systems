# pixel_art_ui

Flutter controls drawn as pixel art: one chunky grid snapped to the device's pixels, stepped corners, hard bevels,
dithered light, pixel fonts and icons, in Pixel's palette or yours. Every art pixel lands on whole device pixels at
any density, text included, so nothing blurs: not on a 2.625× phone, not at 200% text, not while it scrolls.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/desktop_light.webp" width="72.7%" alt="Pixel on a 1024 × 768 desktop in light mode: questions from agents with pixel faces, the three agents and the running timer on a strip below.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/phone_light.webp" width="25.2%" alt="Pixel on a 375 × 812 phone in light mode: projects with bars of small blocks for their hours, and the faces of people and agents.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Pixel on a 1024 × 768 desktop in dark mode: the week's hours as bars, today's in yellow, over a strip with three agents and the timer.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/pixel_art_ui/screenshots/phone_dark.webp" width="25.2%" alt="Pixel on a 375 × 812 phone in dark mode: questions from agents with pixel faces, over a strip with the running timer.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=pixel_art) · [API
reference](https://pub.dev/documentation/pixel_art_ui/latest/)

## Install

```sh
flutter pub add pixel_art_ui
```

The pixel faces and icons come with the package.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Pixel:
`dart run skills@ get --skill pixel-art-ui-screens` puts it in your app. In an app with no folder of your agent yet,
add `--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() => runApp(
  PixelApp(
    title: 'Hello',
    theme: PixelThemeData.light(),
    darkTheme: PixelThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: PixelButton(
          onPressed: () => showPixelToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

The pictures are Stint's Today screen in the example, `example/lib/stint/today.dart`.

## Settings

One pixel is 2 logical pixels large. `pixelSize` changes it, and the lines, corners, icons, letters and gaps change with
it, so everything stays on one grid: 1.5 is fine, 3 is chunky, 4 is for a title screen or a kiosk. A phone holds about 20
letters across at 3, so set number tiles and buttons in fewer columns there.

```dart
PixelThemeData(
  pixelSize: 3,
  relief: const PixelRelief(band: 3, light: false), // the band under a key, the bevels, the light, a window's drop
  density: const PixelDensity(horizontal: 1, vertical: 1), // a pixel more room on every side of a control's words
)
```

`PixelEffects.full`, `quiet` and `plain` are three ready reliefs. A relief can also be for one kind of part or for one
part alone, in its style:

```dart
theme.copyWith(cardStyle: PixelEffects.plain.asStyle());

PixelButton(style: const PixelRelief(band: 4).asStyle(), onPressed: start, child: const Text('Start'))
```

`example/lib/presets/pixel_presets.dart` builds five presets from these settings, as code to copy: Quiet, Plain, Chunky
(a pixel of 3), Handheld (the four greens of a handheld console's screen) and One ink (a receipt printer's one ink on
bare paper).

## Tap targets

A finger's tap reaches 32 by 32 at the least, the height of Pixel's menu, navigation and menu bar rows, and a pointer's
24 by 24 (`PixelTheme.tapTargets`). A control drawn smaller (a checkbox's box, a page dot, a field's key) takes a tap
over that much round its face; the rest keep their drawn size and spacing. For a platform's guideline put ui_core's
`RawTapTargetScope` round the app, and Pixel keeps it:

```dart
RawTapTargetScope(
  targets: RawTapTargets.material, // 48 for a finger; RawTapTargets.cupertino is 44
  child: PixelApp(theme: PixelThemeData.light(), home: const Today()),
)
```

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, scaffold, page route, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar |
| Forms | button, icon button, button group, toggle group, split button, link, text field, search field, password field, select, combobox, checkbox, checkbox group, radio group, switch, slider, date-time picker, ruler picker, dial picker, colour picker and more |
| Lists and data | card, list tile, list group, section header, disclosure, accordion, table, data table, scroll area, split view, carousel, reorderable list, swipe actions, tree, timeline, chat bubble, avatar, animated rows, followed list, code block, sound bars and more |
| Overlays | dialog, popover, hover card, tooltip, tour, menu, toaster |
| Feedback | banner, badge, status view, progress bar, spinner, skeleton, meter, work mark, swap, counter, arriving text |
| Charts | line chart, bar chart, area chart, scatter chart, donut chart, heatmap, gauge, sparkline, stat |

## Scripts

Pixel's faces draw Latin, Greek, Cyrillic and Vietnamese (Pixel Art 10 and 12, from Fusion Pixel), and combining marks,
Hebrew, Arabic and Thai (Pixel Art Unifont, from GNU Unifont), on the same grid. Code has a face of its own (Pixel Art
Mono 10, Latin alone). Other scripts, Chinese, Japanese, Korean and Devanagari among them, fall back to the platform's
fonts, which are smooth beside the pixel faces.

To set them in a face of your own, such as a pixel CJK face the app bundles, declare its family in the app's
`pubspec.yaml` and give it to Pixel's type as a fallback. A pixel face falls back to its own Unifont grid first, then
to yours, at every text size:

```dart
final type = PixelTextTheme.standard().apply(
  fontFamilyFallback: const ['My Pixel CJK'],
);

PixelApp(
  theme: PixelThemeData.light().copyWith(textTheme: type),
  darkTheme: PixelThemeData.dark().copyWith(textTheme: type),
  home: const Home(),
)
```

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. The fonts (SIL Open Font License 1.1) and the icons (MIT) carry their own licences; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).

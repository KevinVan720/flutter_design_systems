# spectrum_ui

Flutter controls after Adobe's Spectrum 2: grey frames round white panels, black headings, pills for what a page is for
and square boxes for its tools. Colour comes with the work, not with the frame.

An independent Flutter look after Adobe's Spectrum, not affiliated with or endorsed by Adobe.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/desktop_light.webp" width="72.7%" alt="The Spectrum look on a 1024 × 768 desktop in light mode: a project's talk on a white sheet over a grey workspace, faint coloured light in the message field.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/phone_light.webp" width="25.2%" alt="The Spectrum look on a 375 × 812 phone in light mode: the running timer on a grey card with a black Stop button, and questions from agents.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/desktop_dark.webp" width="72.7%" alt="The Spectrum look on a 1024 × 768 desktop in dark mode: the week's hours as bars on a near-black sheet, today's in blue.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/spectrum_ui/screenshots/phone_dark.webp" width="25.2%" alt="The Spectrum look on a 375 × 812 phone in dark mode: a chat with an agent, with coloured light in the message field at the foot.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=spectrum) · [API
reference](https://pub.dev/documentation/spectrum_ui/latest/)

## Install

```sh
flutter pub add spectrum_ui
```

The typefaces come with the package: Frame Sans, made from Source Sans 3, and Frame Code, made from Source Code Pro. So
do 374 icons and 86 pictures for empty pages.

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Adobe
Spectrum: `dart run skills@ get --skill spectrum-ui-screens` puts it in your app. In an app with no folder of your
agent yet, add `--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    title: 'Hello',
    theme: SpectrumThemeData.light(),
    darkTheme: SpectrumThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: SpectrumButton(
          variant: SpectrumButtonVariant.accent,
          onPressed: () => showSpectrumToast(
            context,
            const Text('Saved'),
            variant: SpectrumToastVariant.positive,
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
SpectrumThemeData.light(
  accent: SpectrumHue.indigo, // one of Spectrum's eighteen hues
  corners: const SpectrumCorners.all(4),
  scale: SpectrumScale.medium, // a pointer's sizes on every device
  typeface: const RawTypeface(family: 'Inter'), // from ui_core
)
```

For a colour of your own give `accentColor` in place of `accent`. A style changes one kind of part in the theme, or one
part where it stands, and the nearest one wins:

```dart
// Every card.
SpectrumThemeData.light(
  cardStyle: SpectrumStyle.from(borderRadius: BorderRadius.circular(4)),
)

// One card.
SpectrumCard(
  style: SpectrumStyle.from(backgroundColor: const Color(0xFFF3F3F3)),
  title: const Text('Harbour film'),
)
```

## Using it well

- Give a page one button with `SpectrumButtonVariant.accent`, for what the page is for. Others are `primary` or
  `secondary`.
- Use `SpectrumButton`, the pill, for what decides something, and `SpectrumActionButton`, the box, for tools.
- Keep the frame grey and quiet: the colours belong to what people make in the app.
- Use a tone only for what it says: `positive` for done, `notice` for care, `negative` for wrong.

## Pages

`SpectrumApp` is the whole app, and `SpectrumApp.router` takes a router. `SpectrumScaffold` puts the app's places at a
phone's foot, in a column of icons from 600 wide and with their names from 1000; `SpectrumScaffold.branches` keeps a
navigator for each of them. A page opens with `SpectrumPageRoute`, or as a `SpectrumPage` in a router's list.

In an app that stands on another app widget, one `SpectrumHost` goes round every page:

```dart
CupertinoApp(
  localizationsDelegates: RawWidgetsLocalizations.delegates,
  builder: (context, page) => SpectrumHost(child: page!),
  home: const Today(),
)
```

What stands in a `SpectrumSliverPage` is at most 1200 wide, in the middle of a wide window. Give it `maxWidth: 760` for a
form or a page of settings.

## Pointer and finger

Spectrum has two sizes, one for a pointer and one a quarter larger for a finger. The parts take the one the device is
mainly used with: a phone and a tablet get the larger. `scale` sets it for an app.

- Every part is used from the keyboard, and a blue ring shows where the focus is.
- A screen reader hears each control by its own name. A button with only an icon needs a `semanticLabel`.
- Under a right-to-left `Directionality` every part mirrors, and figures are in the reader's digits. The parts speak
  ui_core's languages; an app adds its own words in `localizationsDelegates`.
- Text up to 200 % makes a control taller; it does not cut its words.
- With Reduce Motion pages and dialogs fade in place. With more contrast asked for, lines and words get stronger.

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, host, scaffold, page route, app bar, navigation bar, side navigation, tabs, breadcrumbs, pagination, page dots, step progress, menu bar, toolbar, action bar |
| Actions | button, button group, action button, action button group, toggle button, toggle button group, split button, link, close button, floating action button, slide and hold to confirm |
| Forms | form, text field, search, password, number, one-time code and tag fields, picker, combo box, checkbox, checkbox group, radio group, switch, slider, range slider, rating, segmented control, select boxes, drop zone, colour picker and swatches, dial, wheel and ruler pickers |
| Dates and times | calendar, date field, time field, and pickers for a date, a range of dates, and a date with its time |
| Lists and data | card, list, list tile, section header, disclosure, accordion, table, data table, labeled value, reorderable list, swipe actions, refresh indicator, tree, timeline, board |
| Pictures and small parts | avatar, avatar group, badge, notification badge, status light, tag, tag group, divider, keyboard key, media, carousel, image viewer, scroll area, split view |
| Over the page | dialog, alert dialog, bottom sheet, side sheet, action sheet, popover, contextual help, hover card, tooltip, tour, menu, context menu, command palette, toast |
| Feedback | inline alert, illustrated message, progress bar and circle, skeleton, meter |
| People and agents | prompt field with its light, pixel loader, chat bubble, mentions, arriving text, code block, sound bars, work mark, follow end, animated rows, counter, swap |
| Charts | line, bar, area, scatter and donut chart, heatmap, gauge, sparkline, stat |

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0.

## Licence

BSD 3-Clause. What comes from Adobe's open-source Spectrum (Apache License 2.0) and the typefaces (SIL Open Font License
1.1) keep their own licences; see [THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES). Adobe and Spectrum are trademarks of Adobe.
Its logos and its typeface Adobe Clean are not in this package.

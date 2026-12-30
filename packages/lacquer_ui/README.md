# lacquer_ui

Art Deco is a design system for Flutter in black and red lacquer, eggshell and shagreen, strung with brass as its only
line: cards and dialogs step twice at each corner inside a double brass border that holds their ornament, buttons,
chips and fields stay square with a brass trim at the edge, and keyboard focus is inlaid in brass inside the part
rather than a ring, across a full set of navigation, forms, lists, overlays and charts, in dark mode and in light mode,
in Laque noire or a lacquer of your own.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_light.webp" width="71.9%" alt="Art Deco on a 1024 × 768 desktop in light mode: a clock and the running timer in a stepped brass frame, a red Stop button, and questions from agents.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_light.webp" width="26%" alt="Art Deco on a 402 × 874 phone in light mode: the week's hours as a skyline of brass towers, today's in red, in a stepped frame on cream.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_dark.webp" width="71.9%" alt="Art Deco on a 1024 × 768 desktop in dark mode: three projects in brass frames on black, each with a fan that fills with the hours used.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_dark.webp" width="26%" alt="Art Deco on a 402 × 874 phone in dark mode: a clock and the running timer in a stepped brass frame on black, over a brass Stop button.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer) · [API
reference](https://pub.dev/documentation/lacquer_ui/latest/)

## Install

```sh
flutter pub add lacquer_ui
```

The package carries a skill that tells a coding agent which part to use and what makes a screen look like Art Deco:
`dart run skills@ get --skill lacquer-ui-screens` puts it in your app. In an app with no folder of your agent yet, add
`--agent claude`, `cursor`, `codex` or another the command lists.

## A first app

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

void main() => runApp(
  const LacquerApp(
    home: LacquerScreen(
      topBar: LacquerAppBar(title: Text('Library')),
      body: LacquerListTile(title: Text('Stoner')),
    ),
  ),
);
```

`LacquerApp` is the whole app: Art Deco's theme in dark and light mode, its page change, its toasts, its localized
strings and each language's reading direction, with no other import.

`example/lib/main.dart` grows this into a small app of three places to copy from: a list, a book's page, a form with a
date and a switch row, and settings with Laque noire and a lacquer of the app's own, each with its swatch.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, page route, page, scaffold, screen, app bar, navigation bar, navigation rail, navigation drawer, tab bar, breadcrumb, pagination, step progress, page dots, menu bar, toolbar and more |
| Forms | button, icon button, button group, toggle group, split button, link, kbd, text field, text area, search field, password field, input group, otp field, number field, select, combobox, checkbox group, date-time picker, ruler picker, dial picker, slide to confirm, hold to confirm, mentions and more |
| Lists and data | card, list tile, list group, section header, disclosure, disclosure group, table, data table, divider, scroll area, split view, carousel, reorderable list, swipe row, pull to refresh, tree, accordion, message bubble, animated rows, followed list, code block, sound bars, board, thumbnail and more |
| Overlays | dialog, panel, sheet, popover, hover card, tooltip, menu, context menu, tour, image viewer |
| Feedback | toaster, banner, badge, tag, progress bar, spinner, skeleton, status view, meter, work mark, swap, counter, arriving text |
| Theme | theme, animated lacquer theme, theme data, colors, text theme, ornament |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, scatter chart, heatmap, gauge, stat |

## Colour

Art Deco ships one lacquer, **Laque noire** (`LacquerThemeData.defaultPalette`): black lacquer in dark mode, sycamore in
light mode, strung with brass and choosing in red lacquer.

```dart
const indigo = RawNamedPalette(
  id: 'indigo',
  label: 'Indigo',
  swatches: [Color(0xFFE3E7EE), Color(0xFF7A6230), Color(0xFFA8283A)],
  darkSwatches: [Color(0xFF0D1A3A), Color(0xFFCDAE6A), Color(0xFFC23A48)],
);
```

## Make it yours

Every value Art Deco draws is open.

- **Dark and light mode.** `LacquerApp(brightness:)` (or `LacquerHost(brightness:)`) left null follows the device;
  `Brightness.dark` or `Brightness.light` pins it, and the change moves on a calm spring.
- **Your own lacquer and typefaces.** `LacquerThemeData.from(brightness:, background:, metal:, lacquer:, text:, display:)`
  builds a theme from a brand's colours (see Colour) and its typefaces.
- **Ornament.** `LacquerThemeData.ornament` (or `LacquerHost(ornament:)`) sets the signature layers.
- **Corners.** `shapeScheme:` gives every part its corners and its line, drawn as given.
- **Sizes.** `metrics: LacquerMetrics(controlHeight:, chipHeight:, inlayInset:, checkbox:, radio:, switchTrack:,
  knob:, knobStop:, readingWidth:)` sets the look's measures.
- **Glyphs.** Every glyph a part draws is drawn by role from `glyphs:`, ui_core's `RawGlyphs`;
  `LacquerThemeData.lucide` is the default.
- **Motion.** `motion: LacquerMotion(hover:, press:, release:, toggle:, baton:, focus:, colour:, panel:, theme:)` sets
  each token as ui_core's `RawMotion`, a spring or a time on a curve.
- **Your own tokens.** `extensions: RawThemeExtensions([MyBrand(...)])` carries an app's own values in the theme,
  lerped with it; `LacquerTheme.of(context).extension<MyBrand>()` reads one back.
- **One part, or one subtree.** Every part takes a `style:`, a `LacquerStyle` (ui_core's `RawStyle`), and each kind
  has a part theme.
- **Every part honours its style.** As Material's parts read a `ButtonStyle`, each Art Deco part draws everything its
  style gives.
- **Words and pictures.** Every label, title and message takes a widget.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:lacquer_ui/lacquer_parts.dart`, the shared helpers (the plate, the trim, the frames' painters).
- **Presets.** `example/lib/presets/lacquer_presets.dart` builds six from the public API, as code to copy: Salon,
  Lapis study, Brand house, Cinnabar nacre, Deco office and Silver.

## Surfaces

A frame tells the parts in it where they stand. `LacquerGroundScope.maybeOf(context)` gives the ground (a card, a
dialog and a sheet are `LacquerGround.framed`), null on the page; `LacquerNest.maybeOf(context)` says a part stands
inside a frame's outline, as a row in a group whose rows the theme outlines. In a frame a button keeps its filet and
leaves the corner hardware to the frame, a card takes one string, and a row in a nest draws no outline of its own. That
is a choice, `LacquerMerge`: `separate` wears the part's ornament and outline whole, as on the page. Choose it for a
subtree or one part (`LacquerMergeScope`), or by kind of part in the theme. An app that draws a frame of its own wraps
its content in a `LacquerGroundScope` (and its rows in a `LacquerNest`), and the parts inside step down as in the
look's own:

```dart
LacquerThemeData.light().copyWith(
  merges: const LacquerMerges(byKind: {LacquerCard: LacquerMerge.separate}),
);

LacquerGroundScope(
  ground: LacquerGround.framed,
  child: LacquerButton(onPressed: () {}, child: const Text('Seal')),
)
```

## Good to know

- **Imports.** `package:lacquer_ui/lacquer_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:lacquer_ui/lacquer_parts.dart` carries what a part is
  built from, for parts of your own.
- **The host.** `LacquerHost`, in the app's `builder` above the navigator, is the one mount.
- **The shell.** `LacquerScaffold` puts its destinations (`LacquerDestination`s) at a phone's foot, in a rail from 600
  and in a side column from 1024.
- **Pages and rows.** A `LacquerScreen` holds its top bar, its body and its `footer` on one column, `maxWidth` wide
  (give a form's screen `maxWidth: 640` on a desk), in the middle of a wide window; `alignment` stands it elsewhere.
- **Row actions.** `LacquerSwipeRow` holds a row's actions behind it; confirm a removal in a dialog.
- **Forms.** `LacquerTextField`, `LacquerTextArea`, `LacquerPasswordField` and `LacquerInputGroup` are form fields
  themselves and validate themselves.
- **Charts.** Hover, a finger or the arrow keys pick a point, and a screen reader hears the data.
- **Dialogs, menus and loading.** From 600 wide a `LacquerDialog`'s actions follow its text.
- **Accessibility.** Every part answers its keys, pointer and screen reader, at a 44 px control height and a 40 px
  touch target, with text up to 200%.
- **Languages and right to left.** Give `LacquerApp` the languages it speaks in `supportedLocales`.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.18.0
and lucide_icons_flutter. An app with Material or Cupertino widgets of its own gives their words itself, as the 5.0.0
changelog shows.

## Licence and notices

The package uses the BSD 3-Clause License. Marcellus, Jost, Courier Prime and Amiri use the SIL Open Font License 1.1.
Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.

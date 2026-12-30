---
name: cyberdeck-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the cyberdeck_ui package, the Cyberpunk design system: flat boxes with cut corners, condensed capitals, one acid yellow and readings in figures of one width. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in dark and light, and a checklist to finish with. Use it whenever a Flutter app depends on cyberdeck_ui or imports package:cyberdeck_ui/cyberdeck_ui.dart and any screen, form, list, settings page, dashboard, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with cyberdeck_ui

Cyberpunk is the deck of a machine that somebody runs: flat boxes with their corners cut off, thin cyan lines, readings in
figures, and one block of yellow for what to do. It is dark first; its light side is the same deck on pale paper.

## The order of work

1. **Set up** the app once (below).
2. **List what the screen holds**, region by region, before any code. Find each region's part in
   [references/parts.md](references/parts.md), then read that part's file in `references/parts/`: its constructors, its
   parameters and code that runs. The names there are this version's. Write no name from memory, and read the file of a
   part you add later too: the list alone does not say how a part is written.
3. **Frame** the page: the app's places, then the page with its title and its one main act.
4. **Fill** it with the parts, at first on a phone, 360 wide. Wire every control to real state. Give each region its
   empty, loading and failed state.
5. **Widen** it to 1440: what stood in one column stands in two, and text and fields keep a readable width.
6. **Check** it with the list at the end. Mend what fails and run the list again, until every line passes.

## Set up

```sh
flutter pub add cyberdeck_ui lucide_icons_flutter
```

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const CyberdeckApp(
    title: 'Fleet',
    debugShowCheckedModeBanner: false,
    home: FleetPage(),
  ),
);
```

`CyberdeckApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no
other app widget around it. An app that is dark only gets `brightness: Brightness.dark`. For a brand give it
`CyberdeckThemeData.from(brightness: Brightness.light, fill: …, line: …)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`: the fill takes the yellow's place, the line the cyan's.

`CyberdeckEffects` in the theme holds the marks on the page (grid, stripes, rulers): `CyberdeckEffects.full` as Cyberpunk is
drawn, `CyberdeckEffects.quiet` with fewer, `CyberdeckEffects.plain` with none.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class FleetPage extends StatefulWidget {
  const FleetPage({super.key});

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage> {
  static const drones = [
    ('Heron', 'Harbour round', 82, true),
    ('Kite', 'Dock 3, charging', 34, false),
    ('Swift', 'North gate', 57, true),
  ];
  int place = 0;
  String show = 'all';
  bool called = false;

  Future<void> _callBack() async {
    final sure = await showCyberdeckDialog<bool>(
      context: context,
      builder: (context) => CyberdeckDialog(
        title: const Text('Call Heron back?'),
        content: const Text('It lands at dock 2 in four minutes.'),
        actions: [
          CyberdeckButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Let it fly'),
          ),
          CyberdeckButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => called = true);
    showCyberdeckToast(context, const Text('Heron lands at 14:06'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final theme = CyberdeckTheme.of(context);
    final lead = CyberdeckCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.regular,
        children: [
          Row(
            children: [
              Expanded(child: Text('Heron', style: theme.textTheme.title)),
              CyberdeckTag(
                label: Text(called ? 'Landing' : 'In the air'),
                tone: CyberdeckTagTone.info,
              ),
            ],
          ),
          const Center(
            child: CyberdeckGauge(
              value: 82,
              max: 100,
              label: 'Battery',
              valueFormat: RawChartValueFormat(suffix: ' %'),
            ),
          ),
          Text(
            'Harbour round, lap 3 of 5',
            style: theme.textTheme.body,
          ),
          CyberdeckButton.primary(
            icon: const Icon(LucideIcons.undo2),
            onPressed: called ? null : _callBack,
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    final fleet = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.regular,
      children: [
        CyberdeckSegmentedButton<String>(
          value: show,
          onChanged: (next) => setState(() => show = next),
          segments: const [
            CyberdeckSegment(value: 'all', label: Text('All')),
            CyberdeckSegment(value: 'air', label: Text('In the air')),
            CyberdeckSegment(value: 'dock', label: Text('Docked')),
          ],
        ),
        CyberdeckDataFrame(
          children: [
            for (final (i, (name, where, charge, flies)) in drones.indexed)
              if (show == 'all' || flies == (show == 'air'))
                CyberdeckListTile(
                  index: Text('0${i + 1}'),
                  title: Text(name),
                  subtitle: Text(where),
                  trailing: Text('$charge %', style: theme.textTheme.mono),
                  onTap: () {},
                ),
          ],
        ),
      ],
    );
    return CyberdeckScaffold(
      header: const Text('Fleet'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        CyberdeckDestination(icon: Icon(LucideIcons.radar), label: Text('Now')),
        CyberdeckDestination(icon: Icon(LucideIcons.map), label: Text('Routes')),
        CyberdeckDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Setup'),
        ),
      ],
      body: CyberdeckScreen(
        maxWidth: 1200,
        topBar: const CyberdeckAppBar(title: Text('Now')),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CyberdeckSpacing.large,
                children: [
                  Expanded(child: lead),
                  Expanded(child: fleet),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.large,
                children: [lead, fleet],
              ),
      ),
    );
  }
}
```

- `CyberdeckScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a side
  column from 1024. `CyberdeckScaffold.branches` keeps each place's own pages. One act that belongs to every place is the
  `action:` of `CyberdeckScaffold`.
- `CyberdeckScreen` is every page. Its body scrolls by itself, in the page's margins: put no `ListView` and no
  `Expanded` round it. Panels side by side take `maxWidth: 1200` on the `CyberdeckScreen`, a page that is one form 760.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `CyberdeckScreen`. By itself it is as wide
  as the page on a phone and as wide as its words from 600 wide: put no `SizedBox` round it.
- Another page: `Navigator.of(context).push(CyberdeckPageRoute<void>(builder: (context) => const FleetPage()))`. Its
  `CyberdeckAppBar` takes `onBack: () => Navigator.of(context).pop()`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `CyberdeckSegmentedButton` | `CyberdeckTabBar`: each tab is a section of its own |
| Two or more sections of one page | `CyberdeckTabBar` | `CyberdeckSegmentedButton` |
| The app's 2 to 5 main places | `CyberdeckScaffold` | `CyberdeckTabBar`, or a `CyberdeckScaffold` and a `CyberdeckScaffold` joined by hand |
| One of a few options in a form, each worth reading | `CyberdeckRadioGroup` | `CyberdeckSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `CyberdeckSelect` | `CyberdeckMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `CyberdeckCombobox` | `CyberdeckSelect`: too long to scan |
| Several options of a list | `CyberdeckCheckboxGroup`, or `CyberdeckTagInput` when there are many | a column of `CyberdeckSwitch` |
| A setting that takes effect at once | `CyberdeckSwitch` | `CyberdeckCheckbox` |
| A yes or no that is sent with a form | `CyberdeckCheckbox` | `CyberdeckSwitch` |
| A condition that narrows a list, on or off | `CyberdeckChip` | `CyberdeckTabBar`, `CyberdeckButton` |
| Items of one kind, one under the other | `CyberdeckListTile` in a `CyberdeckDataFrame`; `index:` of the `CyberdeckListTile` where the order counts | a `CyberdeckCard` for each item |
| One subject with its own content and acts | `CyberdeckCard` | a `CyberdeckCard` in a `CyberdeckCard` |
| The facts of one record | `CyberdeckDescriptionList` | `CyberdeckTable` |
| The same facts of several records | `CyberdeckTable`; `CyberdeckDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `CyberdeckCounter` | a text that jumps |
| A headline figure | `CyberdeckStat` | large text in a `CyberdeckCard` |
| Commands on one thing | `CyberdeckMenu` from its button; `showCyberdeckActionSheet` on a phone | `CyberdeckSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showCyberdeckDialog` with a `CyberdeckDialog`, `isDestructiveAction: true` on it where something is lost | `showCyberdeckBottomSheet`, `showCyberdeckToast` |
| A short task or form that leaves the page in place | `showCyberdeckBottomSheet` | `CyberdeckDialog`: it is for one question |
| Details of an item beside the page, on a desktop | `showCyberdeckSideSheet` | `CyberdeckDialog` |
| A few words or one small control beside what they explain | `CyberdeckPopover` | `CyberdeckDialog` |
| The name of an icon | `CyberdeckTooltip` | `CyberdeckPopover` |
| "Saved", "Deleted" with an Undo | `showCyberdeckToast` | `CyberdeckDialog`; `CyberdeckBanner` |
| An answer where the act was made (Copy to Copied) | `CyberdeckSwap` in the button | `showCyberdeckToast` |
| Something that stays true for now (offline, unpaid) | `CyberdeckBanner` | `showCyberdeckToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showCyberdeckToast`, `CyberdeckDialog` |
| Rows that come and go while the list is open | `CyberdeckAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `CyberdeckFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `CyberdeckArrivingText` | a new text at every piece |
| A list with nothing in it yet | `CyberdeckEmptyState`, with the first act on it | a blank space |
| A region that is loading or has failed | `CyberdeckStatusView`, or `CyberdeckSkeleton` in the shape of what comes | `CyberdeckSpinner` alone |
| How far a task has come | `CyberdeckProgressBar` | `CyberdeckMeter` |
| How each of several pieces of work stands (a step, an upload) | `CyberdeckWorkMark` in its row or its `CyberdeckTimeline` | a `CyberdeckSpinner` in every row |
| How much of a limit is used | `CyberdeckMeter`, `CyberdeckGauge` | `CyberdeckProgressBar` |
| Values over time | `CyberdeckLineChart`; `CyberdeckAreaChart` for a running total | `CyberdeckBarChart` with 30 bars |
| Amounts side by side | `CyberdeckBarChart` | `CyberdeckDonutChart` |
| Shares of a whole, up to 6 | `CyberdeckDonutChart` | `CyberdeckDonutChart` with more: use `CyberdeckBarChart` |
| A trend inside a row or a tile | `CyberdeckSparkline` | `CyberdeckLineChart` |
| The one subject of the page | `CyberdeckCard(hero: true)`, one to a page | several of them |
| A reading that is watched | `CyberdeckGauge` in the `CyberdeckCard` it belongs to; `CyberdeckMeter` in a row or a small space | large text in a `CyberdeckCard` |
| A few facts about the whole page (ready, last seen) | up to three `CyberdeckReadout`s in `readouts:` of the `CyberdeckAppBar` | a row of `CyberdeckTag`s |
| How something stands (paid, late) | `CyberdeckTag` with a `tone:`; each tone has its own sign | coloured text |
| A setting with its switch | `CyberdeckSwitchListTile` in a `CyberdeckDataFrame` | `CyberdeckSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with `CyberdeckSpacing.regular` between them; `CyberdeckFormField` round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Cyberpunk's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760. The marks of the page fill both sides by themselves.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `CyberdeckApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves; over a press area
  of your own set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## What makes a screen Cyberpunk

Each rule has a way to check it.

1. **One yellow button.** `CyberdeckButton.primary` is the one thing to press. Other acts are the plain
   `CyberdeckButton`, the least of them `CyberdeckButton.text`. An open dialog counts as a page.
   *Check: at most one `CyberdeckButton.primary` can be seen at a time.*
2. **Chosen is turned over.** A chosen tab, row or place becomes a block of yellow with dark words, by the part itself.
   *Check: nothing else is a block of yellow but the main button, and nothing chosen is only tinted.*
3. **Each colour has one meaning.** Yellow: do this, or this is chosen. Cyan: edges and links. Magenta: counts and charts.
   Green, amber and red come only through `CyberdeckTagTone` or a part's own marks. *Check: nothing is coloured for its looks.*
4. **Capitals are for names.** Titles, buttons and labels are drawn in condensed capitals by the parts: write them as normal
   words. What is read as a sentence stays `theme.textTheme.body`. *Check: no text in the code is typed in capitals.*
5. **Figures in one width.** Times, counts and measures are `theme.textTheme.mono`, with their unit, at the end of a row.
   *Check: the figures of a list stand exactly under each other.*
6. **The cut comes from the part.** Corners are cut at 45°, small on small parts and deep on cards. A box of your own takes
   `CyberdeckCutBorder`. *Check: no `BorderRadius` in the code.*
7. **Marks say something true.** Numbers in front of rows where the order counts, stripes on the first card and on a dialog
   that deletes, readouts for values the app has. *Check: say of each mark what it means.*
8. **Controls side by side are alike.** One height, one line of words, one weight of edge: only the yellow says which is the
   main one. *Check at 360: no button of a pair breaks into two lines.*
9. **Its own distances.** `CyberdeckSpacing.large` between boxes, `CyberdeckSpacing.regular` inside a card,
   `CyberdeckSpacing.small` between an icon and its word. *Check: no other number in a `SizedBox`, a `Padding` or the
   `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:cyberdeck_ui/cyberdeck_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No round corner, no soft shadow, no gradient: the boxes are flat.
- No made up machine talk ("SYS.OK // 0x3F"): every word and figure on the page is true and of use.

## Check until every line passes

Run these, and look at the pictures the test draws:

```sh
dart format lib test
flutter analyze
grep -rnE "material\.dart|cupertino\.dart|material_ui|cupertino_ui" lib
grep -rnE "Color\(0x|Color\.from|(^|[^A-Za-z])Colors\.|BoxShadow|BackdropFilter|Gradient\(|TextStyle\(|fontSize:|fontWeight:" lib
flutter test test/screens_test.dart
```

`test/screens_test.dart` is [assets/screens_test.dart](assets/screens_test.dart), copied into the app with your screens
listed in it. It draws each one at 360 and 1440 wide, in light and dark, left to right and right to left, with text at
100 % and 200 %, fails when something overflows, and saves the pictures in `build/screens/`.

- [ ] `flutter analyze` prints "No issues found".
- [ ] Both searches print nothing. (One colour is fine: the brand's, given to the theme. So is what a painting takes from
      [references/drawing.md](references/drawing.md).)
- [ ] The test passes for every screen, and for every sheet and dialog of your own.
- [ ] Light and dark: every word and every icon can be read.
- [ ] 200 %: no word is cut, no button or field covers another.
- [ ] Right to left: rows, icons and margins are mirrored. No `left:`, `right:`, `centerLeft` or `EdgeInsets.fromLTRB`
      with two different sides; use `EdgeInsetsDirectional`, `AlignmentDirectional` and `PositionedDirectional`.
- [ ] 360 wide: nothing scrolls sideways that shouldn't. 1440 wide: no field, no row and no button runs the whole
      window's width.
- [ ] Keyboard: Tab reaches every control in reading order, Enter or Space works it, Escape closes what opened.
- [ ] Every icon alone on a button has its name in `semanticLabel`.
- [ ] What you painted yourself: nothing else shows it, and beside a chart of cyberdeck_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.

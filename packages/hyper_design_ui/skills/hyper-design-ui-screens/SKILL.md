---
name: hyper-design-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the hyper_design_ui package, a look after Xiaomi's HyperOS: white groups on pale grey, one blue for what is on, large quiet titles that shrink into the bar, and a floating bar. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on hyper_design_ui or imports package:hyper_design_ui/hyper_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with hyper_design_ui

This look is after HyperOS 4, the system on Xiaomi's phones: white groups on a pale ground, no lines between things, thin
large figures, and one blue for what is on. What floats is glass, and a button grows into its menu.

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
flutter pub add hyper_design_ui
```

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  const HyperApp(
    title: 'Sleep',
    debugShowCheckedModeBanner: false,
    home: SleepPage(),
  ),
);
```

`HyperApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no other app
widget around it; an app that has to keep its own puts `HyperHost` in its `builder:`. For a brand give it
`HyperThemeData.light(feel: const HyperFeel(accent: …))` as `theme:` and `HyperThemeData.dark` with the same `feel:` as `darkTheme:`: the accent takes the blue's place, the greys stay.

`HyperFeel` also holds `corners:`, `press:`, `lift:` and `glass:`: how round the corners are, how much a press darkens, how
deep the shadows of what floats are, and the glass. By `asStyle()` it goes to one kind of part in the theme or to one part
as the `style:` of a `HyperCard`.

Icons are `HyperIcon(HyperIcons.add)`: the outlined ones for places that are not open, the filled ones for the open place.

## A page

```dart
class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  int place = 0;
  bool alarm = true;
  bool quiet = true;
  String sound = 'Rain';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < 760;
    final wide = width >= 1024;
    final text = HyperTheme.of(context).textTheme;
    final night = HyperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Last night', style: text.secondary),
          Text('7 h 20 min', style: text.display),
          const SizedBox(height: 16),
          const HyperBarChart(
            semanticLabel: 'Hours slept this week',
            categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
            highlighted: HyperChartPointRef(0, 6),
            valueFormat: HyperChartValueFormat(suffix: ' h'),
            series: [
              HyperChartSeries(
                label: 'Slept',
                points: [
                  HyperChartPoint(0, 6.5),
                  HyperChartPoint(1, 7.1),
                  HyperChartPoint(2, 5.8),
                  HyperChartPoint(3, 7.6),
                  HyperChartPoint(4, 6.9),
                  HyperChartPoint(5, 8.4),
                  HyperChartPoint(6, 7.3),
                ],
              ),
            ],
          ),
        ],
      ),
    );
    final tonight = HyperListGroup(
      children: [
        HyperListTile(
          title: const Text('Wake me at 6:45'),
          subtitle: const Text('In 8 hours'),
          trailing: HyperSwitch(
            value: alarm,
            onChanged: (on) => setState(() => alarm = on),
          ),
        ),
        HyperListTile(
          title: const Text('Keep calls silent'),
          subtitle: const Text('From ten until I get up'),
          trailing: HyperSwitch(
            value: quiet,
            onChanged: (on) => setState(() => quiet = on),
          ),
        ),
        HyperMenu(
          entries: [
            for (final name in const ['Rain', 'Sea', 'Nothing'])
              HyperMenuEntry(
                label: name,
                onPressed: () => setState(() => sound = name),
              ),
          ],
          builder: (context, anchor) => HyperListTile.choice(
            title: const Text('Fall asleep to'),
            value: Text(sound),
            onTap: anchor.toggle,
          ),
        ),
      ],
    );
    return HyperScaffold(
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      floatingAction: HyperFloatingActionButton(
        icon: const HyperIcon(HyperIcons.add),
        semanticLabel: 'New alarm',
        onPressed: () {},
      ),
      destinations: const [
        HyperDestination(icon: HyperIcon(HyperIcons.moon), label: 'Sleep'),
        HyperDestination(icon: HyperIcon(HyperIcons.clock), label: 'Alarms'),
      ],
      body: CustomScrollView(
        slivers: [
          HyperSliverAppBar(
            title: const Text('Sleep'),
            subtitle: const Text('Sunday, 6 December'),
            actions: [
              if (!phone)
                HyperIconButton.plain(
                  icon: const HyperIcon(HyperIcons.add),
                  semanticLabel: 'New alarm',
                  onPressed: () {},
                ),
              HyperIconButton.plain(
                icon: const HyperIcon(HyperIcons.more),
                semanticLabel: 'More',
                onPressed: () {},
              ),
            ],
          ),
          HyperSliverPage(
            sliver: SliverToBoxAdapter(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(child: night),
                        Expanded(child: tonight),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [night, tonight],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- `HyperScaffold` is the app's frame: its places stand in a bar that floats over a phone's foot, with `floatingAction:` beside
  it. From 760 wide they stand in a small bar at the head, from 1180 in a list at the side, and `floatingAction:` is not
  drawn: the same act goes in the page's bar, as above. `HyperScaffold.branches` takes a first page for each place in place
  of `body:`, and each place keeps the pages opened in it.
- Every page is a `CustomScrollView`: first a `HyperSliverAppBar`, whose large name shrinks into the bar, then one
  `HyperSliverPage` with all the rest. That keeps the margins, at most 1200 wide, and leaves room for what floats. A page
  that is one form takes `maxWidth: 760` on both. A long list is a `SliverList.builder` as its `sliver:`.
- A page that must not scroll has a `HyperAppBar` in a `Column`.
- Another page: `Navigator.of(context).push(HyperPageRoute<void>(builder: (context) => const SleepPage()))`. The way back comes
  by itself.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `HyperSegmentedButton` | `HyperTabBar`: each tab is a section of its own |
| Two or more sections of one page | `HyperTabBar` | `HyperSegmentedButton` |
| The app's 2 to 5 main places | `HyperScaffold` | `HyperTabBar`, or a `HyperNavigationBar` and a `HyperNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `HyperRadioGroup` | `HyperSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `HyperSelect` | `HyperMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `HyperCombobox` | `HyperSelect`: too long to scan |
| Several options of a list | `HyperCheckboxGroup`, or `HyperTagInput` when there are many | a column of `HyperSwitch` |
| A setting that takes effect at once | `HyperSwitch` | `HyperCheckbox` |
| A yes or no that is sent with a form | `HyperCheckbox` | `HyperSwitch` |
| A condition that narrows a list, on or off | `HyperChip` | `HyperTabBar`, `HyperButton` |
| Items of one kind, one under the other | `HyperListTile`s in a `HyperListGroup`, without lines | a `HyperCard` for each item |
| One subject with its own content and acts | `HyperCard` | a `HyperCard` in a `HyperCard` |
| The facts of one record | `HyperDescriptionList` | `HyperTable` |
| The same facts of several records | `HyperTable`; `HyperDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `HyperCounter` | a text that jumps |
| A headline figure | `HyperStat` | large text in a `HyperCard` |
| Commands on one thing | `HyperMenu` from its button; `showHyperActionSheet` on a phone | `HyperSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showHyperDialog` with a `HyperDialog`: from the foot of a phone, in the middle of a computer | `showHyperBottomSheet`, `showHyperToast` |
| A short task or form that leaves the page in place | `showHyperBottomSheet` | `showHyperDialog`: it is for one question |
| Details of an item beside the page, on a desktop | `showHyperSideSheet` | `showHyperDialog` |
| A few words or one small control beside what they explain | `HyperPopover` | `showHyperDialog` |
| The name of an icon | `HyperTooltip` | `HyperPopover` |
| "Saved", "Deleted" with an Undo | `showHyperToast` | `showHyperDialog`; `HyperBanner` |
| An answer where the act was made (Copy to Copied) | `HyperSwap` in the button | `showHyperToast` |
| Something that stays true for now (offline, unpaid) | `HyperBanner` | `showHyperToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showHyperToast`, `showHyperDialog` |
| Rows that come and go while the list is open | `HyperAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `HyperFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `HyperArrivingText` | a new text at every piece |
| A list with nothing in it yet | `HyperStatusView`, with the first act on it | a blank space |
| A region that is loading or has failed | `HyperStatusView`, or `HyperSkeleton` in the shape of what comes | `HyperSpinner` alone |
| How far a task has come | `HyperProgressBar` | `HyperMeter` |
| How each of several pieces of work stands (a step, an upload) | `HyperWorkMark` in its row or its `HyperTimeline` | a `HyperSpinner` in every row |
| How much of a limit is used | `HyperMeter`, `HyperGauge` | `HyperProgressBar` |
| Values over time | `HyperLineChart`; `HyperAreaChart` for a running total | `HyperBarChart` with 30 bars |
| Amounts side by side | `HyperBarChart` | `HyperDonutChart` |
| Shares of a whole, up to 6 | `HyperDonutChart` | `HyperDonutChart` with more: use `HyperBarChart` |
| A trend inside a row or a tile | `HyperSparkline` | `HyperLineChart` |
| A setting with its switch | `HyperListTile` with a `HyperSwitch` as `trailing:` | `HyperCheckbox` |
| A setting with a few answers | `HyperListTile.choice` in a `HyperMenu`: the answer stands in the row, the choice opens over it | a page of its own for three answers |
| A setting that opens a page | `HyperListTile` with `showChevron: true` | a button at the end of the row |
| Things to do with what is open | `HyperMenu` from a `HyperIconButton.plain` in the bar | a row of buttons under the title |
| The app's one act (new, write) | `HyperFloatingActionButton` as `floatingAction:` of `HyperScaffold` | `HyperButton.primary` at the head of a page |
| One value of a chart that counts | `highlighted:` of `HyperBarChart`: it is blue, the others grey | a colour for every column |
| The one figure of a page | `theme.textTheme.display` over its chart | `HyperGauge` and the figure once more |
| A weather page, a player, a picture that says where one is | `HyperScene` with a `HyperBackdrop`: all parts on it turn to glass by themselves | clear cards on a plain page |
| Fields of a form | Flutter's `Form` round a `Column` with 12 between them; `HyperField` round a control without a name | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like HyperOS's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `HyperApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves; over a press area
  of your own set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## What makes a screen HyperOS

Each rule has a way to check it.

1. **Groups, not lines.** What belongs together lies on one white `HyperListGroup` or `HyperCard`, and the pale ground is
   between them. Rows are kept apart by their height. *Check: no `HyperDivider` in a list, no edge round a card.*
2. **Blue is what is on.** A switch, the chosen value, the main act: `theme.colors.accent` by the parts themselves. Icons and
   titles are never blue. *Check: point at each blue thing and say what is on or done by it.*
3. **One main act.** The `HyperFloatingActionButton` of the app on a phone, or one `HyperButton.primary` at the foot of a
   page or a dialog; the button beside it is the grey `HyperButton`, as high and as wide.
   *Check: at most one blue button can be seen at a time.*
4. **A large quiet title.** The page's name goes in `HyperSliverAppBar` and shrinks as the page is read; the bar holds at most
   two `HyperIconButton.plain`. *Check: drag the page up; the name stands small in the bar.*
5. **Thin and large for one figure.** `theme.textTheme.display` once to a page, everything else
   `theme.textTheme.bodyStrong` for a row's first line and `theme.textTheme.secondary` for its second.
   *Check: no `TextStyle`, no second large figure.*
6. **Round, and softly.** Corners come from the parts and from `corners:` of `HyperFeel`. *Check: no `BorderRadius` in the
   code.*
7. **Glass only over something.** On a plain page only what floats is glass. Each button in the top bar is a pane of its
   own once the page has scrolled: one or two, no more. *Check: no `BackdropFilter` in the code, and a `HyperScene` only
   with a picture that says something.*
8. **Rows are for thumbs.** A row with an `onTap:` of `HyperListTile` is pressed as a whole. A `HyperSwitch` stands at the
   end of its row and needs no `semanticLabel:` there: the row's words name it. A name is one line.
   *Check at 360: no name in a row breaks into a third line.*
9. **Its own distances.** 12 between groups and 16 inside one; `HyperSliverPage` brings the margins. *Check: no other number in
   a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:hyper_design_ui/hyper_design_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No shadow under a card: only what floats has one.
- No coloured cards and no coloured icons in a list of settings; the words lead.
- None of Xiaomi's names, pictures, icons or typefaces: the look is after their system, not theirs.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of hyper_design_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.

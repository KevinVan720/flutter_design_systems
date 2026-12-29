---
name: backlit-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the backlit_ui package, the Backlit design system: panels with a lamp behind them and fields that are lit openings in a dark wall. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on backlit_ui or imports package:backlit_ui/backlit_ui.dart and any screen, form, list, settings page, player, timer, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with backlit_ui

Backlit is a plain wall with lamps behind it. What is pressed stands a little in front of the wall, and its light falls on
the wall round it; what is filled in (a field, a slider, a bar of a chart) is an opening with light inside. Most of a page
stays dark, so the light says what matters now.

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
flutter pub add backlit_ui
```

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  const BacklitApp(
    title: 'Practice',
    debugShowCheckedModeBanner: false,
    home: PracticePage(),
  ),
);
```

`BacklitApp` is the whole app: light and dark after the device, the wall behind every page, page motion, toasts, the words
of every part. Put no other app widget around it. The light has two colours, one above and one below. For another pair give
`BacklitThemeData.light(lamps: BacklitLamps.reef)` as `theme:` and the same with `BacklitThemeData.dark` as
`darkTheme:`, or `const BacklitLamps(upper: …, lower: …)` for two colours of your own. How much light the
whole app has is `effects:` of `BacklitApp`: `BacklitEffects.full` as Backlit is drawn, `BacklitEffects.quiet` with less,
`BacklitEffects.plain` with none.

Icons are `BacklitIcon(BacklitIcons.play)`. For one it lacks use an icon package with thin lines.

## A page

```dart
class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  int place = 0;
  bool running = true;
  String next = 'Scales in thirds';

  void _choose(String piece) {
    setState(() => next = piece);
    showBacklitToast(context, Text('$piece comes next'));
  }

  @override
  Widget build(BuildContext context) {
    final text = BacklitTheme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    Widget column(Widget child) => Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200 + 2 * 22),
        child: child,
      ),
    );
    final now = BacklitCard(
      running: running,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Nocturne in E flat', style: text.title),
              Text(
                running ? 'Since 14:05' : 'Stopped at 14:29',
                style: text.secondary,
              ),
            ],
          ),
          Text('24:10', style: text.display),
          const BacklitProgressBar(
            value: 24 / 45,
            semanticLabel: '24 of 45 minutes',
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BacklitButton.primary(
              icon: BacklitIcon(running ? BacklitIcons.stop : BacklitIcons.play),
              onPressed: () => setState(() => running = !running),
              child: Text(running ? 'Stop' : 'Go on'),
            ),
          ),
        ],
      ),
    );
    final week = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const BacklitSectionHeader(title: Text('Minutes this week')),
        BacklitBarChart(
          semanticLabel: 'Minutes this week',
          height: 180,
          categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          highlighted: const BacklitChartPointRef(0, 4),
          series: [
            BacklitChartSeries(
              label: 'Minutes',
              points: [
                for (final (i, y) in const [35.0, 50.0, 20.0, 45.0, 24.0].indexed)
                  BacklitChartPoint(i.toDouble(), y),
              ],
            ),
          ],
        ),
      ],
    );
    final pieces = BacklitListGroup(
      header: const Text('What comes next'),
      children: [
        for (final (piece, minutes) in const [
          ('Scales in thirds', '10 min'),
          ('Gymnopédie No. 1', '15 min'),
          ('Sight reading', '10 min'),
        ])
          BacklitListTile(
            title: Text(piece),
            trailing: Text(piece == next ? 'Next, $minutes' : minutes),
            onTap: () => _choose(piece),
          ),
      ],
    );
    return BacklitScaffold(
      header: const Text('Practice'),
      selectedIndex: place,
      onDestinationSelected: (to) => setState(() => place = to),
      destinations: const [
        BacklitDestination(icon: BacklitIcon(BacklitIcons.timer), label: 'Now'),
        BacklitDestination(icon: BacklitIcon(BacklitIcons.chart), label: 'Weeks'),
        BacklitDestination(
          icon: BacklitIcon(BacklitIcons.settings),
          label: 'Settings',
        ),
      ],
      body: Column(
        children: [
          column(const BacklitAppBar(title: Text('Now'))),
          Expanded(
            child: SingleChildScrollView(
              child: SafeArea(
                top: false,
                child: column(
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 48,
                          children: [
                            Expanded(child: now),
                            Expanded(
                              child: Column(
                                spacing: 48,
                                children: [week, pieces],
                              ),
                            ),
                          ],
                        )
                      : Column(spacing: 40, children: [now, week, pieces]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- `BacklitScaffold` is the app's frame: its places are a floating bar on a phone, icons down the side from 600 wide and a
  column with names from 1024. It draws no page margins and does not scroll: each page is a `BacklitAppBar` over a scroll
  view, both in one column at most 1200 wide.
- `BacklitAppBar` starts its title 22 from its edge. Give the page the same 22 and the same column, so that the title
  stands over the cards at every width.
- On a phone the page goes on under the floating bar. A `SafeArea(top: false)` inside the scroll view keeps its end clear
  of it.
- The page's main act is a `BacklitButton.primary` where the thing it acts on stands, mostly in the one `BacklitCard`; a
  form has it under its last field.
- Another page: `Navigator.of(context).push(BacklitPageRoute<void>(builder: (context) => const PracticePage()))`. Its
  `BacklitAppBar` shows the way back by itself.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `BacklitSegmentedButton` | `BacklitTabBar`: each tab is a section of its own |
| Two or more sections of one page | `BacklitTabBar` | `BacklitSegmentedButton` |
| The app's 2 to 5 main places | `BacklitScaffold` | `BacklitTabBar`, or a `BacklitNavigationBar` and a `BacklitNavigationRail` joined by hand |
| One of a few options in a form, each worth reading | `BacklitRadioGroup` | `BacklitSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `BacklitSelect` | `BacklitMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `BacklitCombobox` | `BacklitSelect`: too long to scan |
| Several options of a list | `BacklitCheckboxGroup`, or `BacklitTagInput` when there are many | a column of `BacklitSwitch` |
| A setting that takes effect at once | `BacklitSwitch` | `BacklitCheckbox` |
| A yes or no that is sent with a form | `BacklitCheckbox` | `BacklitSwitch` |
| A condition that narrows a list, on or off | `BacklitChip` | `BacklitTabBar`, `BacklitButton` |
| Items of one kind, one under the other | `BacklitListGroup` with `BacklitListTile`s: one quiet panel without a lamp, its name in `header:` | a `BacklitCard` for each item |
| One subject with its own content and acts | the wall itself, under a `BacklitSectionHeader`; `BacklitCard` for the first of them alone | a `BacklitCard` in a `BacklitCard` |
| The facts of one record | `BacklitDescriptionList` | `BacklitTable` |
| The same facts of several records | `BacklitTable`; `BacklitDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `BacklitCounter` | a text that jumps |
| A headline figure | `BacklitStat` | large text in a `BacklitCard` |
| Commands on one thing | `BacklitMenu` from its button; `showBacklitActionSheet` on a phone | `BacklitSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showBacklitDialog` with a `BacklitDialog`; `isDestructiveAction: true` on its `BacklitButton.primary` where something is lost | `showBacklitBottomSheet`, `showBacklitToast` |
| A short task or form that leaves the page in place | `showBacklitBottomSheet` | `showBacklitDialog`: it is for one question |
| Details of an item beside the page, on a desktop | `showBacklitSideSheet` | `showBacklitDialog` |
| A few words or one small control beside what they explain | `BacklitPopover` | `showBacklitDialog` |
| The name of an icon | `BacklitTooltip` | `BacklitPopover` |
| "Saved", "Deleted" with an Undo | `showBacklitToast` | `showBacklitDialog`; `BacklitBanner` |
| An answer where the act was made (Copy to Copied) | `BacklitSwap` in the button | `showBacklitToast` |
| Something that stays true for now (offline, unpaid) | `BacklitBanner` | `showBacklitToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showBacklitToast`, `showBacklitDialog` |
| Rows that come and go while the list is open | `BacklitAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `BacklitFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `BacklitArrivingText` | a new text at every piece |
| A list with nothing in it yet | `BacklitStatusView`, with the first act on it | a blank space |
| A region that is loading or has failed | `BacklitStatusView`, or `BacklitSkeleton` in the shape of what comes | `BacklitSpinner` alone |
| How far a task has come | `BacklitProgressBar` | `BacklitMeter` |
| How each of several pieces of work stands (a step, an upload) | `BacklitWorkMark` in its row or its `BacklitTimeline` | a `BacklitSpinner` in every row |
| How much of a limit is used | `BacklitMeter`, `BacklitGauge` | `BacklitProgressBar` |
| Values over time | `BacklitLineChart`; `BacklitAreaChart` for a running total | `BacklitBarChart` with 30 bars |
| Amounts side by side | `BacklitBarChart` | `BacklitDonutChart` |
| Shares of a whole, up to 6 | `BacklitDonutChart` | `BacklitDonutChart` with more: use `BacklitBarChart` |
| A trend inside a row or a tile | `BacklitSparkline` | `BacklitLineChart` |
| The one thing on a page that stands apart (what plays, what runs, the next step) | `BacklitCard`, with `running: true` while it goes on | a `BacklitCard` for every section |
| Values of a week or of a few things, one of them now | `BacklitBarChart` with `highlighted:` on the one that counts now | `BacklitLineChart` |
| An amount that is felt more than typed (volume, light) | `BacklitSlider`: it fills with light | `BacklitNumberField` |
| A setting with its switch | `BacklitSwitch` with its words as `label:` | `BacklitSwitch` set beside a text by hand |
| A figure that is read from across the room (a running clock) | a `Text` in `theme.textTheme.display`; `BacklitCounter` when it changes while it is read | `BacklitStat` |
| Fields of a form | a `Column` with 24 between them; `BacklitTextField` checks its text in Flutter's `Form`, `BacklitField` goes round a control without a name | labels written by hand |
| How something stands (done, late) | `BacklitTag` with a `tone:`; `active: true` while it goes on | a light behind the row |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `BacklitApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves; over a press area
  of your own set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## What makes a screen Backlit

Each rule has a way to check it.

1. **Light means now.** What is lit is what runs, what is chosen, or what to press next. Everything else is as dark as the
   wall. *Check: count what glows on the page, the open place in the navigation left out. Three is plenty; name for each
   what it says.*
2. **One lamp for the page's act.** `BacklitButton.primary` stands once on a page. The others are `BacklitButton` or
   `BacklitButton.text`. An open dialog or sheet counts as a page.
   *Check: at most one `BacklitButton.primary` can be seen at a time.*
3. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
4. **Room for the light.** At least 12 stay free round a part that glows, 24 between the parts of a card, 40 or more
   between sections. *Check: no light falls on the words of something else.*
5. **A plain wall.** The page is one colour. Behind parts that glow lies no picture, no gradient and no coloured box. A
   panel of your own that holds such parts is a `BacklitWall` with `color: theme.colors.panel`.
   *Check: no `ColoredBox`, `DecoratedBox` or `Container` with a colour on any page.*
6. **Sections on the wall.** A section is a `BacklitSectionHeader` and what belongs to it, with no box round it. Rows
   alone stand on a panel, that of their `BacklitListGroup`.
   *Check: at most one `BacklitCard` to a page, or a row of equal ones where each is one thing (a project, a room).*
7. **No colour but the light's.** Icons and words are `theme.colors.ink` and `theme.colors.inkMuted`. Red and green say
   wrong and done, through `tone:` on `BacklitTag` and `BacklitBanner`. *Check: no icon and no title is coloured for its looks.*
8. **Large and quiet type.** `theme.textTheme.title` for the card's name, `theme.textTheme.heading` for a section (the
   `BacklitSectionHeader` sets it), `theme.textTheme.secondary` for a second line. One `theme.textTheme.display` to a page.
   *Check: no `TextStyle`, and few words: a page full of text belongs in another look.*
9. **It works without light.** People who ask for more contrast see the page with none. A state is said in words or by its
   part as well. *Check: with `BacklitApp(effects: BacklitEffects.plain)` one can still tell what runs and what is chosen.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:backlit_ui/backlit_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No shadow and no glow of your own: a `BoxShadow` is not this light. `BacklitCard` and the buttons bring theirs.
- No line round a section, no capitals for labels.
- No third colour of light on a page. `BacklitLamps.danger` and `BacklitLamps.success` come with the parts that say so.

## Check until every line passes

Run these, and look at the pictures the test draws:

```sh
dart format lib test
flutter analyze
grep -rnE "material\.dart|cupertino\.dart|material_ui|cupertino_ui" lib
grep -rnE "Color\(0x|Color\.from|Colors\.|BoxShadow|BackdropFilter|Gradient\(|TextStyle\(|fontSize:|fontWeight:" lib
flutter test test/screens_test.dart
```

`test/screens_test.dart` is [assets/screens_test.dart](assets/screens_test.dart), copied into the app with your screens
listed in it. It draws each one at 360 and 1440 wide, in light and dark, left to right and right to left, with text at
100 % and 200 %, fails when something overflows, and saves the pictures in `build/screens/`.

- [ ] `flutter analyze` prints "No issues found".
- [ ] Both searches print nothing. (One colour is fine: the brand's, given to the theme.)
- [ ] The test passes for every screen, and for every sheet and dialog of your own.
- [ ] Light and dark: every word and every icon can be read.
- [ ] 200 %: no word is cut, no button or field covers another.
- [ ] Right to left: rows, icons and margins are mirrored. No `left:`, `right:`, `centerLeft` or `EdgeInsets.fromLTRB`
      with two different sides; use `EdgeInsetsDirectional`, `AlignmentDirectional` and `PositionedDirectional`.
- [ ] 360 wide: nothing scrolls sideways that shouldn't. 1440 wide: no field, no row and no button runs the whole
      window's width.
- [ ] Keyboard: Tab reaches every control in reading order, Enter or Space works it, Escape closes what opened.
- [ ] Every icon alone on a button has its name in `semanticLabel`.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.

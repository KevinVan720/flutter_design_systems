---
name: gloss-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the gloss_ui package, the Gloss design system: glossy jade keys, pearl beads and glass tubes on glazed porcelain. Which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on gloss_ui or imports package:gloss_ui/gloss_ui.dart and any screen, form, list, settings page, tracker, player, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with gloss_ui

Gloss is a well made thing of porcelain and glass: keys that shine, tubes that fill with green, rows laid in a hollow of the
glaze. One key is filled with jade, and it is the one to press.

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
flutter pub add gloss_ui lucide_icons_flutter
```

```dart
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const GlossApp(
    title: 'Cellar',
    debugShowCheckedModeBanner: false,
    home: CellarApp(),
  ),
);
```

`GlossApp` is the whole app: light and dark after the device, the porcelain under every page, page motion, toasts, the words
of every part. Put no other app widget around it. For a brand give it `GlossThemeData.from(gel: …)` as `theme:` and
the same with `brightness: Brightness.dark` as `darkTheme:`: the gel takes the jade's place, the porcelain stays.

`GlossStyle(depth: …)` is how high a part stands, 1 as Gloss is drawn and 0 flat; `glaze:` of `GlossThemeData` is how much the
whole app shines.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
/// The app's places. Each keeps its own pages.
class CellarApp extends StatelessWidget {
  const CellarApp({super.key});

  @override
  Widget build(BuildContext context) => GlossAppShell(
    header: const GlossBrand('Cellar'),
    destinations: const [
      GlossDestination(icon: Icon(LucideIcons.beaker), label: Text('Jars')),
      GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Recipes')),
    ],
    branches: [(_) => const JarsPage(), (_) => const RecipesPage()],
  );
}

class JarsPage extends StatefulWidget {
  const JarsPage({super.key});

  @override
  State<JarsPage> createState() => _JarsPageState();
}

class _JarsPageState extends State<JarsPage> {
  bool tasted = false;

  void _taste() {
    setState(() => tasted = true);
    showGlossToast(context, const Text('Noted: ginger beer, day 5'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = GlossTheme.of(context).textTheme;
    final next = GlossCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GlossSpacing.regular,
        children: [
          Text('Ginger beer', style: text.title),
          const Center(
            child: GlossGauge(
              value: 21,
              min: 10,
              max: 30,
              label: 'In the jar',
              valueFormat: RawChartValueFormat(suffix: ' °C'),
            ),
          ),
          const GlossMeter(
            label: Text('Ready on Friday'),
            value: 5 / 7,
            valueText: Text('Day 5 of 7'),
          ),
          GlossButton.filled(
            onPressed: tasted ? null : _taste,
            child: Text(tasted ? 'Tasted today' : 'Taste it'),
          ),
        ],
      ),
    );
    final others = GlossWell(
      children: [
        for (final (name, day, state, tone) in const [
          ('Kimchi', 'Day 12 of 21', 'On its way', GlossTagTone.neutral),
          ('Pickled plums', 'Day 30 of 30', 'Ready', GlossTagTone.success),
          ('Sauerkraut', 'Day 3 of 28', 'On its way', GlossTagTone.neutral),
          ('Sourdough', 'Fed on Monday', 'Hungry', GlossTagTone.danger),
        ])
          GlossListTile(
            title: Text(name),
            subtitle: Text(day),
            trailing: GlossTag(Text(state), tone: tone),
            onTap: () {},
          ),
      ],
    );
    return GlossScreen(
      topBar: GlossTopBar(
        title: const Text('Jars'),
        large: true,
        actions: [
          GlossIconButton(
            icon: const Icon(LucideIcons.plus),
            tooltip: 'Add a jar',
            onPressed: () {},
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: GlossSpacing.extraLarge,
              children: [
                Expanded(child: next),
                Expanded(child: others),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GlossSpacing.large,
              children: [next, others],
            ),
    );
  }
}

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) => GlossScreen(
    topBar: const GlossTopBar(title: Text('Recipes'), large: true),
    body: GlossStateView(
      state: GlossState.empty,
      title: const Text('No recipes yet'),
      message: const Text('Write down how your best jar was made.'),
      actions: [
        GlossButton.filled(onPressed: () {}, child: const Text('New recipe')),
      ],
    ),
  );
}
```

- `GlossAppShell` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a sidebar
  from 1024, each with its own pages from `branches:`. One act that belongs to every place is a `GlossActKey` as `action:` of
  `GlossAppShell`; a page has no `GlossButton.filled` then.
- `GlossScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1080 wide: put no `ListView` and
  no `Expanded` round it. A page that is one form keeps it in a `ConstrainedBox` of 760. For a long list set `scroll: false`
  on it and give it a `ListView.builder`.
- A page with an act of its own (Save) has it as `footer:` of its `GlossScreen`.
- Another page: `Navigator.of(context).push(GlossPageRoute<void>(builder: (context) => const JarsPage()))`. Its `GlossTopBar`
  takes `onBack: () => Navigator.of(context).pop()`.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `GlossSegmentedButton` | `GlossTabBar`: each tab is a section of its own |
| Two or more sections of one page | `GlossTabBar` | `GlossSegmentedButton` |
| The app's 2 to 5 main places | `GlossAppShell` | `GlossTabBar`, or a `GlossNavigationBar` and a `GlossSidebar` joined by hand |
| One of a few options in a form, each worth reading | `GlossRadio` | `GlossSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `GlossSelect` | `GlossMenu`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `GlossCombobox` | `GlossSelect`: too long to scan |
| Several options of a list | `GlossCheckboxGroup`, or `GlossTagInput` when there are many | a column of `GlossSwitch` |
| A setting that takes effect at once | `GlossSwitch` | `GlossCheckbox` |
| A yes or no that is sent with a form | `GlossCheckbox` | `GlossSwitch` |
| A condition that narrows a list, on or off | `GlossChip` | `GlossTabBar`, `GlossButton` |
| Items of one kind, one under the other | `GlossListTile`s in a `GlossWell` | a `GlossCard` for each item |
| One subject with its own content and acts | `GlossCard` | a `GlossCard` in a `GlossCard` |
| The facts of one record | `GlossDescriptionList` | `GlossTable` |
| The same facts of several records | `GlossTable`; `GlossDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `GlossCounter` | a text that jumps |
| A headline figure | `GlossStat` | large text in a `GlossCard` |
| Commands on one thing | `GlossMenu` from its button; `showGlossActionSheet` on a phone | `GlossSelect`, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | `showGlossDialog` with a `GlossDialog` and its `GlossDialogAction`s | `showGlossSheet`, `showGlossToast` |
| A short task or form that leaves the page in place | `showGlossSheet` | `GlossDialog`: it is for one question |
| Details of an item beside the page, on a desktop | `showGlossSideSheet` | `GlossDialog` |
| A few words or one small control beside what they explain | `GlossPopover` | `GlossDialog` |
| The name of an icon | `GlossTooltip` | `GlossPopover` |
| "Saved", "Deleted" with an Undo | `showGlossToast` | `GlossDialog`; `GlossBanner` |
| An answer where the act was made (Copy to Copied) | `GlossSwap` in the button | `showGlossToast` |
| Something that stays true for now (offline, unpaid) | `GlossBanner` | `showGlossToast`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showGlossToast`, `GlossDialog` |
| Rows that come and go while the list is open | `GlossAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `GlossFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `GlossArrivingText` | a new text at every piece |
| A list with nothing in it yet | `GlossStateView(state: GlossState.empty)`, with the first act on it | a blank space |
| A region that is loading or has failed | `GlossStateView`, or `GlossSkeleton` in the shape of what comes | `GlossSpinner` alone |
| How far a task has come | `GlossProgressBar` | `GlossMeter` |
| How each of several pieces of work stands (a step, an upload) | `GlossWorkMark` in its row or its `GlossTimeline` | a `GlossSpinner` in every row |
| How much of a limit is used | `GlossMeter`, `GlossGauge` | `GlossProgressBar` |
| Values over time | `GlossLineChart`; `GlossAreaChart` for a running total | `GlossBarChart` with 30 bars |
| Amounts side by side | `GlossBarChart` | `GlossPieChart` |
| Shares of a whole, up to 6 | `GlossPieChart` | `GlossPieChart` with more: use `GlossBarChart` |
| A trend inside a row or a tile | `GlossSparkline` | `GlossLineChart` |
| How far a day, a jar or a goal has come | `GlossMeter` with its `label:` and `valueText:` | `GlossGauge`: that is for a reading |
| A reading with a scale (heat, speed) | `GlossGauge` in the `GlossCard` it belongs to | large text in a `GlossCard` |
| How something stands (ready, late) | `GlossTag` with a `tone:` | coloured text |
| A setting with its switch | `GlossListTile` with a `GlossSwitch` as `trailing:`, in a `GlossWell` | `GlossSwitch` set beside a text by hand |
| Things to do with a row | `GlossMenu` as `trailing:` of the `GlossListTile`, and the same acts behind a `GlossSwipeRow` for a finger | `GlossSwipeRow` alone: a mouse can't find it |
| Fields of a form | `GlossForm` with `GlossTextFormField`s, `GlossSpacing.regular` between them | labels written by hand |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Gloss's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

## On every screen

- **Width.** On a wide window the content is at most 1200 wide and stands in the middle, a form at most 760.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `GlossApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves; over a press area
  of your own set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## What makes a screen Gloss

Each rule has a way to check it.

1. **One jade key.** `GlossButton.filled`, or the `GlossActKey` of the frame, is the one thing to press. Other acts are the
   plain `GlossButton` of pearl, the least of them `GlossButton.text`. An open dialog counts as a page.
   *Check: at most one green key can be seen at a time.*
2. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
3. **Raised, sunk or printed.** What is pressed stands up, what holds something is pressed into the glaze (`GlossWell`, a
   field, a tube), words are printed on it. *Check: point at each thing and say which of the three it is.*
4. **Green is full.** Jade gel fills what is done, on or to be pressed: a tube, a switch, the key. Words are never green.
   *Check: every green place is one of the three.*
5. **Rows lie in a well.** One `GlossWell` holds the rows of a list, each a `GlossListTile`; a `GlossCard` holds one subject.
   Neither stands in the other. *Check: no `GlossCard` in a `GlossWell`, no `GlossWell` in a `GlossCard`.*
6. **The light comes from above.** Highlights, shadows and the page's glaze come from the parts and the theme.
   *Check: no `BoxShadow` and no `LinearGradient` in the code.*
7. **Figures by their thing.** A figure stands in the `GlossGauge` or beside the `GlossMeter` it belongs to, with its unit.
   *Check: no figure without a word that says what it is.*
8. **The type of the label.** `theme.textTheme.title` for a card's name, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a second line. *Check: no `TextStyle`, no capitals typed in the code.*
9. **Its own distances.** `GlossSpacing.large` between pieces on a phone, `GlossSpacing.extraLarge` between columns,
   `GlossSpacing.regular` inside a card. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or
   `Column`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:gloss_ui/gloss_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No flat coloured block and no thin outline as a button: a key is glazed.
- No picture or pattern behind the parts: the porcelain is plain.
- No second colour of gel for decoration: ruby is for what is lost, amber for a warning.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of gloss_ui it looks like one of them.
- [ ] The nine rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.

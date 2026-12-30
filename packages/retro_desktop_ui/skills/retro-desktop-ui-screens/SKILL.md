---
name: retro-desktop-ui-screens
description: >-
  Builds, changes and checks Flutter screens with the retro_desktop_ui package, the Retro Desktop design system: which part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a Flutter app depends on retro_desktop_ui or imports package:retro_desktop_ui/retro_desktop_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
metadata:
  install-from: package
---

# Screens with retro_desktop_ui

Retro Desktop is an app as a desktop of the late 1990s: grey windows with striped title bars on a patterned desk, bevels
one pixel wide lit from the top left, white sunken boxes for what is read and written, a pixel face for the machine's own
words and a clear one for yours.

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
flutter pub add retro_desktop_ui
```

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    title: 'Tapes',
    debugShowCheckedModeBanner: false,
    home: TapesPage(),
  ),
);
```

`RetroDesktopApp` is the whole app: light and dark after the device, the desk, the notices, the scroll bars, the words of
every part. Put no other app widget around it. For a brand colour give it two themes:
`RetroDesktopThemeData.from(primary: …, brightness: Brightness.light)` as `theme:` and the dark one as `darkTheme:`.

Icons are `Icon(RetroDesktopGlyphs.folder)`. For one it lacks, run `flutter pub add lucide_icons_flutter` and use
`LucideIcons`.

## A page

```dart
class TapesPage extends StatefulWidget {
  const TapesPage({super.key});

  @override
  State<TapesPage> createState() => _TapesPageState();
}

class _TapesPageState extends State<TapesPage> {
  static const loans = [
    ('Night train', 'Ines, since 3 March', 'Due today'),
    ('Harbour songs', 'Tom, since 1 March', 'Due Friday'),
    ('Field recordings 2', 'Mara, since 28 February', 'Due 14 March'),
  ];

  final back = <String>{};
  int place = 0;

  Future<void> _takeBack(String tape) async {
    final sure = await showRetroDesktopDialog<bool>(
      context,
      builder: (context) => RetroDesktopDialog(
        title: const Text('Take back'),
        message: Text('Is “$tape” back on its shelf?'),
        actions: const [
          RetroDesktopDialogAction(Text('Cancel'), value: false),
          RetroDesktopDialogAction(
            Text('It is back'),
            value: true,
            isDefaultAction: true,
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => back.add(tape));
    showRetroDesktopSnackBar(context, '“$tape” is back on its shelf');
  }

  @override
  Widget build(BuildContext context) => RetroDesktopAppShell(
    brand: 'Tape library',
    destinations: const [
      RetroDesktopNavItem(
        label: 'Loans',
        short: 'Loans',
        icon: Icon(RetroDesktopGlyphs.folder),
      ),
      RetroDesktopNavItem(
        label: 'Shelves',
        short: 'Shelves',
        icon: Icon(RetroDesktopGlyphs.listChecks),
      ),
      RetroDesktopNavItem(
        label: 'People',
        short: 'People',
        icon: Icon(RetroDesktopGlyphs.contacts),
      ),
    ],
    selectedIndex: place,
    onDestinationSelected: (next) => setState(() => place = next),
    body: RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Loans')),
      body: _desk(),
    ),
  );

  Widget _desk() => RetroDesktopDesktop(
    active: 'On loan',
    tiles: [
      RetroDesktopWindowColumn(
        span: 7,
        windows: [
          RetroDesktopWindow(
            title: const Text('On loan'),
            icon: const Icon(RetroDesktopGlyphs.folder),
            toolbar: RetroDesktopToolbar(
              children: [
                RetroDesktopButton(
                  const Text('Lend a tape'),
                  isDefaultAction: true,
                  onPressed: () {},
                ),
                RetroDesktopButton(
                  const Text('Print the list'),
                  onPressed: () {},
                ),
              ],
            ),
            status: [Text('${loans.length - back.length} tapes out')],
            child: RetroDesktopWell(
              child: RetroDesktopList(
                children: [
                  for (final (tape, who, due) in loans)
                    RetroDesktopListTile(
                      leading: const Icon(RetroDesktopGlyphs.microphone),
                      title: Text(tape),
                      subtitle: Text(who),
                      trailing: RetroDesktopTag(
                        Text(back.contains(tape) ? 'Back' : due),
                      ),
                      onPressed: back.contains(tape)
                          ? null
                          : () => _takeBack(tape),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      const RetroDesktopWindowColumn(
        span: 5,
        windows: [
          RetroDesktopWindow(
            title: Text('Lent this week'),
            icon: Icon(RetroDesktopGlyphs.calendar),
            child: RetroDesktopDayBars(
              semanticLabel: 'Tapes lent on each day of this week',
              values: [4, 7, 3, 9, 6],
              labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            ),
          ),
          RetroDesktopWindow(
            title: Text('The shelves'),
            icon: Icon(RetroDesktopGlyphs.listChecks),
            child: RetroDesktopStats([
              ('Tapes', '412', null),
              ('Shelves', '9', null),
              ('Missing', '2', null),
            ]),
          ),
        ],
      ),
    ],
  );
}
```

- `RetroDesktopDesktop` tiles its windows on 12 columns from 1024 wide: give each `RetroDesktopWindowColumn` its share as
  `span:`, together 12. On a phone the windows stand under each other, the active one first. It scrolls by itself: put
  no `ListView` or `SingleChildScrollView` round it.
- Name the window the page is about in `active:` of `RetroDesktopDesktop`, by its title. Only that one has the striped bar.
- `RetroDesktopScaffold` needs its `appBar:` also where no bar is seen: it names the page's window when `body:` is no
  `RetroDesktopDesktop`, and holds the way back on a page that was pushed.
- A window's commands stand in its `toolbar:`, its counts in its `status:`, both on `RetroDesktopWindow`. There is no
  floating button.
- `RetroDesktopAppShell` holds the app's places: a strip at a phone's foot, the menu bar across the top from 1024. With
  `RetroDesktopAppShell.branches` each place keeps its own pages.
- Another page: `Navigator.of(context).push(RetroDesktopPageRoute<void>(builder: (context) => const TapesPage()))`. The
  bar shows its way back by itself.
- A form is checked when it is sent: `RawForm` stands round the page, `RetroDesktopTextField` takes a `validator:`, and
  the button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its field,
  and the first one takes the focus.

## Which part

| You need | Use | Not |
| --- | --- | --- |
| One of 2 to 5 short values that change what is shown (week, month, year) | `RetroDesktopSegmentedButton` | `RetroDesktopTabBar`: each tab is a section of its own |
| Two or more sections of one page | `RetroDesktopTabBar` | `RetroDesktopSegmentedButton` |
| The app's 2 to 5 main places | `RetroDesktopAppShell` | `RetroDesktopTabBar`, or a `RetroDesktopNavigationBar` and a `RetroDesktopNavigationDrawer` joined by hand |
| One of a few options in a form, each worth reading | `RetroDesktopRadioGroup` | `RetroDesktopSelect`: it hides them |
| One of about 5 to 15 fixed options in a form | `RetroDesktopSelect` | `RetroDesktopMenuAnchor`: it runs commands and keeps no value |
| One of many options, or one that is looked up | `RetroDesktopCombobox` | `RetroDesktopSelect`: too long to scan |
| Several options of a list | `RetroDesktopCheckboxGroup` in a `RetroDesktopWell` | `RetroDesktopChip` |
| A setting that takes effect at once | `RetroDesktopSwitch` | `RetroDesktopCheckbox` |
| A yes or no that is sent with a form | `RetroDesktopCheckbox` | `RetroDesktopSwitch` |
| A condition that narrows a list, on or off | `RetroDesktopChip` | `RetroDesktopTabBar`, `RetroDesktopButton` |
| Items of one kind, one under the other | `RetroDesktopListTile` in a `RetroDesktopListSection` | a `RetroDesktopCard` for each item |
| One subject with its own content and acts | `RetroDesktopCard` | a `RetroDesktopCard` in a `RetroDesktopCard` |
| The facts of one record | `RetroDesktopDescriptionList` | `RetroDesktopTable` |
| The same facts of several records | `RetroDesktopTable`; `RetroDesktopDataTable` to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | `RetroDesktopCounter` | a text that jumps |
| A headline figure | `RetroDesktopStat` | large text in a `RetroDesktopCard` |
| Commands on one thing | `RetroDesktopMenuAnchor` from its button, or a right click | buttons on every row |
| An answer that is needed before going on (delete, discard) | `RetroDesktopDialog` | `RetroDesktopBottomSheet`, `showRetroDesktopSnackBar` |
| A short task or form that leaves the page in place | `RetroDesktopBottomSheet` | `RetroDesktopDialog`: it is for one question |
| Details of an item beside the page, on a desktop | `showRetroDesktopSheet` | `RetroDesktopDialog` |
| A few words or one small control beside what they explain | `RetroDesktopPopover` | `RetroDesktopDialog` |
| The name of an icon | `RetroDesktopTooltip` | `RetroDesktopPopover` |
| "Saved", "Deleted" with an Undo | `showRetroDesktopSnackBar` | `RetroDesktopDialog`; `RetroDesktopBanner` |
| An answer where the act was made (Copy to Copied) | `RetroDesktopSwap` in the button | `showRetroDesktopSnackBar` |
| Something that stays true for now (offline, unpaid) | `RetroDesktopBanner` | `showRetroDesktopSnackBar`: it is gone in seconds |
| What is wrong with a field | the field's own error text | `showRetroDesktopSnackBar`, `RetroDesktopDialog` |
| Rows that come and go while the list is open | `RetroDesktopAnimatedRows` | rows that jump |
| A chat, a log or a feed that grows at its end | `RetroDesktopFollowEnd` round the list | scrolling to the end by hand |
| Words that come in pieces | `RetroDesktopArrivingText` | a new text at every piece |
| A list with nothing in it yet | `RetroDesktopEmptyState`, with the first act on it | a blank space |
| A region that is loading or has failed | `RetroDesktopStatusView`, or `RetroDesktopSkeleton` in the shape of what comes | `RetroDesktopCircularProgressIndicator` alone |
| How far a task has come | `RetroDesktopLinearProgressIndicator` | `RetroDesktopMeter` |
| How each of several pieces of work stands (a step, an upload) | `RetroDesktopWorkMark` in its row or its `RetroDesktopTimeline` | a `RetroDesktopCircularProgressIndicator` in every row |
| How much of a limit is used | `RetroDesktopMeter`, `RetroDesktopGauge` | `RetroDesktopLinearProgressIndicator` |
| Values over time | `RetroDesktopLineChart`; `RetroDesktopAreaChart` for a running total | `RetroDesktopBarChart` with 30 bars |
| Amounts side by side | `RetroDesktopBarChart` | `RetroDesktopPieChart` |
| Shares of a whole, up to 6 | `RetroDesktopPieChart` | `RetroDesktopPieChart` with more: use `RetroDesktopBarChart` |
| A trend inside a row or a tile | `RetroDesktopSparkline` | `RetroDesktopLineChart` |
| A part of a page | a `RetroDesktopWindow` in a `RetroDesktopWindowColumn` | a `RetroDesktopCard` on the bare desk |
| Rows people read or press | `RetroDesktopListTile` in a `RetroDesktopList` in a `RetroDesktopWell`, or a `RetroDesktopListTable` where they have columns | rows on the window's grey |
| A page of settings | a `RetroDesktopGroupBox` for each subject, with `RetroDesktopSwitchRow`, `RetroDesktopCheckRow` or a `RetroDesktopSelect` in it | a window for each setting |
| Fields of a form | `RetroDesktopTextField` in a `RawForm`, its buttons at the end of the window's foot | a dialog for each field |
| Items with a place of their own (folders, files) | `RetroDesktopFolderGrid`, `RetroDesktopFileGrid` | a `RetroDesktopCard` for each |
| All commands of a large app | `RetroDesktopMenuBar` | `RetroDesktopToolbar` with twenty tools |
| What stands still at the foot of the desk (synced, the hour) | `RetroDesktopDeskStrip` | a `RetroDesktopBanner` |

Every part, by group, is in [references/parts.md](references/parts.md). A part missing there is missing in the package:
build it from the parts that exist, in the theme's colours and text styles. Paint one only for a shape that nothing else
shows, such as a tide or the plan of a garden. [references/drawing.md](references/drawing.md) says how, so that it looks
like Retro Desktop's own. A painting goes by that page, its distances and its fills too: the rules and the searches below are
for all other code.

## On every screen

- **Width.** A window is as wide as what is in it needs, and stands on the desk where someone puts it; a form in one is at most 760 wide.
  Nothing is stretched to fill the room that is left.
- **One line, one height.** A field, a select and a button beside each other have the same size.
- **A dialog** stands in the middle of a computer's window. What rises from the foot is for a phone.
- **A phone's edges.** No word and no control lies under the clock or the home bar, or behind the keyboard: the page's
  bars see to it, and a page without them stands in a `SafeArea`.
- **Languages.** Name the languages the app speaks in `supportedLocales:` of `RetroDesktopApp`. The parts' own words and the
  direction of reading then follow the device; without it a reader of Arabic gets the page from left to right.
- **The hand.** A mouse shows it over everything that can be pressed. The parts do so by themselves; over a press area
  of your own set `SystemMouseCursors.click`.
- **The app's own colours** (a brand's, a project's, a person's) stay as they are given: not tinted, not darkened.

## What makes a screen Retro Desktop

Each rule has a way to check it.

1. **Every part of a page is a window.** It has a title, an icon and, where there is something to count, a line in
   `status:` of `RetroDesktopWindow`. Nothing else lies on the desk but `RetroDesktopDeskIcon`. Words outside a window
   take the desk's ink, white in light mode: over a ground of your own, set their colour with it.
   *Check: no words and no control stand straight on the desk's pattern, and no `ColoredBox` stands in for a window.*
2. **One active window.** `active:` of `RetroDesktopDesktop` names it. *Check: one striped title bar on the page.*
3. **Grey is the machine, white is yours.** Text to read, rows and fields stand in a white sunken box: put
   text and a `RetroDesktopList` in a `RetroDesktopWell`; tables and fields bring their own. Buttons, labels and figures stand on the grey.
   *Check: no paragraph and no list on the window's grey, no button in a white box.*
4. **One default button.** `isDefaultAction: true` on `RetroDesktopButton` marks the act Enter runs, once in a window with
   buttons and in the active one only; in a dialog it is on a `RetroDesktopDialogAction`, at the end of the row. Buttons
   side by side have one height and their words on one line. *Check: at most one can be seen; an open dialog counts as a
   page of its own.*
5. **Bevels, not shadows.** Raised can be pressed, sunken holds something. The parts draw both; a surface of your own is a
   `RetroDesktopSurface` or a `RetroDesktopWell`. *Check: no `BoxShadow`, `BorderRadius`, `Gradient` or `Opacity` in the
   app, and nothing raised that can't be pressed.*
6. **Named groups.** Controls that belong together stand in a `RetroDesktopGroupBox`, one deep.
   *Check: no group box in a group box, and no group of controls without a name.*
7. **Nothing slides.** Windows, menus and pages stand there at once. *Check: no `AnimatedContainer`, `SlideTransition` or
   `AnimatedOpacity`; a wait shows a `RetroDesktopCircularProgressIndicator`, the watch.*
8. **Two faces.** The machine's words (titles, buttons, menus, heads) come in the pixel face by themselves; what people
   wrote takes `theme.textTheme.body`, `theme.textTheme.read` for a long text, `theme.textTheme.note` for a small one,
   `theme.textTheme.figure` for figures in a column. *Check: no `TextStyle(`, and no text of a sentence in the pixel face.*
9. **The highlight means the act or the choice.** A state is a word in a `RetroDesktopTag` or a `RetroDesktopFlag`, with a
   glyph where it matters. *Check: no row, title or window is coloured for its looks.*
10. **Its own distances.** `RetroDesktopSections` sets what one window holds; between things in a row
    `RetroDesktopSpacing.s8`. A form is one window of `span: 7` on `RetroDesktopWindowColumn` or less, never the whole
    desk. *Check at 1440: no field is wider than 760, and no other number in a `SizedBox` or the `spacing:` of a `Row`.*

## Never

- No Material and no Cupertino: no import of `material.dart`, `cupertino.dart`, `material_ui` or `cupertino_ui`, so no
  `Scaffold`, `Card`, `ListTile`, `Icons`, `Colors` or `showDialog`. `package:retro_desktop_ui/retro_desktop_ui.dart` brings
  Flutter's widgets with it. `DateUtils`, `TimeOfDay` and `showDatePicker` are Material's as well: a day without its
  time is `DateTime(day.year, day.month, day.day)`.
- No class of your own called `Category`, `Visibility`, `Action` or `Page`: Flutter has these names already, and the code
  no longer compiles. `ExpenseCategory` is clear as well.
- No copy by hand of a part that exists: no `GestureDetector` or `Container` made into a button, a chip, a card, a tag or
  a bar. The part brings the keyboard, the screen reader, the states and the touch size; the copy brings none.
- No colour, shadow, gradient, corner, font size or font weight of your own where the theme has one.
- No card grids, no large pictures behind words, no round avatars in rows.
- No swiping a row aside, no pulling to refresh, no button floating over the page: this desktop had none of them.
- No jokes about old computers in the words: no fake errors, no "loading…" that isn't true.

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
- [ ] What you painted yourself: nothing else shows it, and beside a chart of retro_desktop_ui it looks like one of them.
- [ ] The ten rules above, each by its own check.

Tell the user what you built, which data is made up, and any line of this list that does not pass.

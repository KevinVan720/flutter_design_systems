---
look: retro_desktop
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the retro_desktop_ui package, the Retro Desktop design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on retro_desktop_ui or imports
  package:retro_desktop_ui/retro_desktop_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  RetroDesktopTextTheme: theme.textTheme.body
  RetroDesktopColors: theme.colors.textSecondary
  RetroDesktopSpacing: RetroDesktopSpacing.s12
  RetroDesktopTone: RetroDesktopTone.warning
  RetroDesktopGlyphs: Icon(RetroDesktopGlyphs.folder)
width: >-
  A window is as wide as what is in it needs, and stands on the desk where someone puts it; a form in one is at most 760
  wide.
---

## Intro

Retro Desktop is an app as a desktop of the late 1990s: grey windows with striped title bars on a patterned desk, bevels
one pixel wide lit from the top left, white sunken boxes for what is read and written, a pixel face for the machine's own
words and a clear one for yours.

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

## Choices

| A part of a page | a `RetroDesktopWindow` in a `RetroDesktopWindowColumn` | a `RetroDesktopCard` on the bare desk |
| Rows people read or press | `RetroDesktopListTile` in a `RetroDesktopList` in a `RetroDesktopWell`, or a `RetroDesktopListTable` where they have columns | rows on the window's grey |
| A page of settings | a `RetroDesktopGroupBox` for each subject, with `RetroDesktopSwitchRow`, `RetroDesktopCheckRow` or a `RetroDesktopSelect` in it | a window for each setting |
| Fields of a form | `RetroDesktopTextField` in a `RawForm`, its buttons at the end of the window's foot | a dialog for each field |
| Several options of a list | `RetroDesktopCheckboxGroup` in a `RetroDesktopWell` | `RetroDesktopChip` |
| Items with a place of their own (folders, files) | `RetroDesktopFolderGrid`, `RetroDesktopFileGrid` | a `RetroDesktopCard` for each |
| Commands on one thing | `RetroDesktopMenuAnchor` from its button, or a right click | buttons on every row |
| All commands of a large app | `RetroDesktopMenuBar` | `RetroDesktopToolbar` with twenty tools |
| What stands still at the foot of the desk (synced, the hour) | `RetroDesktopDeskStrip` | a `RetroDesktopBanner` |

## Rules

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

- No card grids, no large pictures behind words, no round avatars in rows.
- No swiping a row aside, no pulling to refresh, no button floating over the page: this desktop had none of them.
- No jokes about old computers in the words: no fake errors, no "loading…" that isn't true.

## Check

- [ ] The ten rules above, each by its own check.

## Theme

context.retroDesktopTheme

## App in the test

## More parts

### Page
- RetroDesktopApp: The app itself: Retro Desktop in light and dark mode, the desk, the notices.
- RetroDesktopScaffold: Every page: its bar, and its body in a window on a desktop.
- RetroDesktopDesktop: A page of several windows on the desk.
- RetroDesktopWindow: One window: each part of a page is one.
- RetroDesktopWindowColumn: Windows under each other in one column of the desk.
- RetroDesktopWell: The sunken white box that holds what people read and write.
- RetroDesktopPageRoute: Pushes a page.
- RetroDesktopNavItem: One place of the app shell.
- RetroDesktopDeskIcon: An icon on the desk for a place of the app.
- RetroDesktopSurface: A bevelled plate for something of your own that is pressed.
- RetroDesktopFlag: A dark chip for what cannot wait.
- RetroDesktopDeskStrip: A desktop's small live facts at the screen's foot.

### Rows and forms
- RetroDesktopGroupBox: A named group of controls inside a window: an etched frame.
- RetroDesktopFieldset: Controls that answer one question together, in a group box.
- RetroDesktopSwitchRow: A setting with its switch; the whole row turns it.
- RetroDesktopCheckRow: A setting with a checkbox and its text.
- RetroDesktopPopupButton: Shows what is chosen, and opens the menu it was chosen from.
- RetroDesktopDateField: A day in a form.
- RetroDesktopList: Rows in a sunken box, one under the other.
- RetroDesktopListTable: A list in sorted columns, each row with an icon, a name and a line.
- RetroDesktopTaskRow: A task: a checkbox, its name, when it is due.
- RetroDesktopSections: What one window holds, one part under the other at the window's distance.
- RetroDesktopHoldToConfirm: A button that is held down, for what can't be undone.

### Figures and files
- RetroDesktopStats: Three or four figures in a row.
- RetroDesktopFigureHero: The one figure a page is about, with what it means.
- RetroDesktopDayBars: A few days as hatched bars, the figure on top of each.
- RetroDesktopThumbGauge: How much of a whole, as the thumb of a scroll bar.
- RetroDesktopFolderGrid: Folders as icons.
- RetroDesktopFileGrid: Files as icons.
- RetroDesktopTreeBars: What takes the space: a tree with a bar for each share.

### Over the page
- showRetroDesktopDialog: Opens a dialog and waits for its answer.
- RetroDesktopDialogAction: One button of a dialog and the answer it gives.
- RetroDesktopAlert: A warning with an icon, a line and its buttons, in a page or a dialog.
- showRetroDesktopBottomSheet: Opens a sheet.

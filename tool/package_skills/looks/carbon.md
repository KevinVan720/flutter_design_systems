---
look: carbon
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the carbon_ui package, IBM's Carbon Design System for Flutter: which
  part to use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in the White
  and the Gray 100 theme, and a checklist to finish with. Use it whenever a Flutter app depends on carbon_ui or imports
  package:carbon_ui/carbon_ui.dart and any screen, form, table, list, settings page, dialog, menu, chart, dashboard,
  navigation or theme is to be made, changed or reviewed, or when a page has to follow IBM Carbon.
lists:
  CarbonTextTheme: theme.textTheme.bodyCompact01
  CarbonColors: theme.colors.textSecondary
  CarbonSpacing: CarbonSpacing.spacing05
  CarbonTone: CarbonTone.success
  CarbonTagType: CarbonTagType.blue
  CarbonIcons: CarbonIcon(CarbonIcons.add)
width: >-
  On a wide window the content starts at the side navigation, as Carbon's grid does, and is at most 1200 wide, a form at
  most 760.
---

## Intro

Carbon is IBM's system for work software: square planes of grey that stand apart by a step of shade, thin lines, IBM Plex,
and one blue for what can be done. Its names here are Carbon's own, so what you know of Carbon v11 holds.

## Set up

```sh
flutter pub add carbon_ui
```

```dart
import 'package:carbon_ui/carbon_ui.dart';

void main() => runApp(
  const CarbonApp(
    title: 'Backups',
    debugShowCheckedModeBanner: false,
    home: BackupsPage(),
  ),
);
```

`CarbonApp` is the whole app: Carbon's White theme in light mode and Gray 100 in dark mode, page motion, toasts, the words of every
part. Put no other app widget around it. For Carbon's other two themes give it `CarbonThemeData.g10()` as `theme:` and
`CarbonThemeData.g90()` as `darkTheme:`; for a brand `CarbonThemeData.from(brightness: …, primary: …)` as both.

Icons are `CarbonIcon(CarbonIcons.add)`, 16 at first, 20 with `size: 20`.

## A page

```dart
class BackupsPage extends StatefulWidget {
  const BackupsPage({super.key});

  @override
  State<BackupsPage> createState() => _BackupsPageState();
}

typedef Backup = ({String name, int size, String last});

class _BackupsPageState extends State<BackupsPage> {
  static bool _named(Backup backup, String words) =>
      backup.name.contains(words.toLowerCase());

  int place = 0;
  final failed = {'customers'};
  final table = CarbonTableController<Backup>(
    rowKey: (backup) => backup.name,
    filter: _named,
    rows: const [
      (name: 'customers', size: 84, last: 'Yesterday, 03:00'),
      (name: 'invoices', size: 36, last: 'Today, 03:25'),
      (name: 'orders', size: 212, last: 'Today, 03:10'),
      (name: 'sessions', size: 9, last: 'Today, 03:31'),
    ],
    columns: [
      CarbonDataColumn(
        id: 'name',
        label: 'Database',
        flex: 2,
        sortKey: (backup) => backup.name,
      ),
      CarbonDataColumn(id: 'last', label: 'Last backup', flex: 2),
      CarbonDataColumn(id: 'state', label: 'State'),
      CarbonDataColumn(
        id: 'size',
        label: 'Size',
        numeric: true,
        sortKey: (backup) => backup.size,
      ),
    ],
  );

  @override
  void dispose() {
    table.dispose();
    super.dispose();
  }

  Future<void> _run(String name) async {
    final sure = await showCarbonDialog<bool>(
      context: context,
      builder: (context) => CarbonDialog(
        title: Text('Back up $name now?'),
        content: const Text('It takes about four minutes. Writes wait so long.'),
        actions: [
          CarbonButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CarbonButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Back up'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => failed.remove(name));
    showCarbonToast(
      context,
      '$name is backed up',
      tone: CarbonTone.success,
      lowContrast: true,
    );
  }

  Widget _state(String name) => failed.contains(name)
      ? const CarbonTag(label: Text('Failed'), tone: CarbonTone.danger)
      : const CarbonTag(label: Text('Done'), tone: CarbonTone.success);

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 672;
    return CarbonScaffold(
      header: const Text('Storage'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        CarbonDestination(icon: CarbonIcon(CarbonIcons.archive), label: 'Backups'),
        CarbonDestination(icon: CarbonIcon(CarbonIcons.renew), label: 'Restores'),
        CarbonDestination(
          icon: CarbonIcon(CarbonIcons.settings),
          label: 'Settings',
        ),
      ],
      body: CarbonScreen(
        maxWidth: 1200,
        topBar: phone ? const CarbonAppBar(title: Text('Backups')) : null,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CarbonSpacing.spacing06,
          children: [
            if (!phone)
              Text(
                'Backups',
                style: CarbonTheme.of(context).textTheme.heading04,
              ),
            for (final name in failed)
              CarbonBanner(
                tone: CarbonTone.danger,
                lowContrast: true,
                title: Text('$name was not backed up'),
                message: const Text('The disk was full at 03:00.'),
                actions: [
                  CarbonButton.text(
                    small: true,
                    onPressed: () => _run(name),
                    child: const Text('Run again'),
                  ),
                ],
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CarbonToolbar(
                  semanticLabel: 'Databases',
                  children: [
                    Expanded(
                      child: CarbonSearchField(
                        hintText: 'Find a database',
                        onChanged: (words) =>
                            setState(() => table.query = words),
                      ),
                    ),
                    CarbonButton.primary(
                      icon: const CarbonIcon(CarbonIcons.add),
                      onPressed: () {},
                      child: const Text('Add'),
                    ),
                  ],
                ),
                if (phone)
                  CarbonListGroup(
                    children: [
                      for (final backup in table.rows)
                        if (_named(backup, table.query))
                          CarbonListTile(
                            title: Text(backup.name),
                            subtitle: Text(
                              '${backup.last} · ${backup.size} GB',
                            ),
                            trailing: _state(backup.name),
                            onTap: () => _run(backup.name),
                          ),
                    ],
                  )
                else
                  CarbonDataTable<Backup>(
                    controller: table,
                    selectable: false,
                    onActivate: (backup) => _run(backup.name),
                    cell: (backup, column) => switch (column) {
                      'name' => backup.name,
                      'last' => backup.last,
                      'size' => '${backup.size} GB',
                      _ => failed.contains(backup.name) ? 'Failed' : 'Done',
                    },
                    cellBuilder: (context, backup, column) => switch (column) {
                      'name' => Text(backup.name),
                      'last' => Text(backup.last),
                      'size' => Text('${backup.size} GB'),
                      _ => _state(backup.name),
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

- `CarbonScaffold` is the app's frame: its places are a bar at a phone's foot, a rail from 600 wide and Carbon's side
  navigation from 1024. `CarbonScaffold.branches` keeps each place's own pages.
- `CarbonScreen` is every page. Its body scrolls by itself, in the page's margins, and starts at the side navigation, as
  Carbon's grid does: put no `ListView` and no `Expanded` round it. A page that is one form takes `maxWidth: 760` on its
  `CarbonScreen`. For a long list set `scroll: false` on it and give it a `ListView.builder`.
- The page's name stands in a `CarbonAppBar` on a phone; on a wide window it is the first line of the page, in
  `theme.textTheme.heading04`.
- A table stands straight on the page with its `CarbonToolbar` on it; the toolbar's main button is the page's. In a form
  the buttons stand under the last field, on a wide window at its start.
- Another page: `Navigator.of(context).push(CarbonPageRoute<void>(builder: (context) => const BackupsPage()))`. Its
  `CarbonAppBar` takes `onBack: () => Navigator.of(context).pop()`.

## Choices

| The same facts of several records | `CarbonDataTable` with its `CarbonTableController`, under a `CarbonToolbar`; on a phone a `CarbonListGroup` | a `CarbonCard` for each record |
| How something stands (done, failed) | `CarbonTag` with a `tone:` | coloured text |
| What kind of thing it is (a region, a team) | `CarbonTag` with a `type:`, one colour for each kind | `CarbonTag` with a `tone:`: green says that something is well |
| Something that stays true for now (offline, unpaid) | `CarbonBanner` with `lowContrast: true`, over what it is about | `showCarbonToast`: it is gone in seconds |
| Where the reader is, three pages down or more | `CarbonBreadcrumb` over the page's name | a row of `CarbonLink` |
| A headline figure | `CarbonStat`; two to four of them in a `Row` | large text in a `CarbonCard` |
| A setting with its switch | `CarbonSwitchListTile` in a `CarbonListGroup` | `CarbonSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with `CarbonSpacing.spacing07` between them; `CarbonTextField` checks its text, `CarbonField` goes round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showCarbonDialog` with a `CarbonDialog`; `isDestructiveAction: true` on its last `CarbonButton.primary` where something is lost | `showCarbonBottomSheet`, `showCarbonToast` |

## Rules

Each rule has a way to check it.

1. **One primary button.** `CarbonButton.primary` is the page's one main act. `CarbonButton` stands beside a primary one as
   its other choice, `CarbonButton.tertiary` alone where an act matters less, `CarbonButton.text` in rows and bars. An open
   dialog counts as a page. *Check: at most one `CarbonButton.primary` can be seen at a time.*
2. **Layers, not shadows.** What lies on something is one step of grey away from it: `CarbonCard`, `CarbonListGroup` and
   `CarbonLayer` take that step. Only what floats over the page (a menu, a dialog) has a shadow, its own.
   *Check: no `BoxShadow`, and no part's colour set by hand to set it apart.*
3. **Square.** Boxes, fields and buttons have square corners; only a tag, a switch and a radio button are round.
   *Check: no `BorderRadius` in the app.*
4. **Blue is for doing.** Blue is what can be pressed or what is chosen. Titles, figures and icons are
   `theme.colors.textPrimary` and `theme.colors.textSecondary`. *Check: press each blue thing; something happens.*
5. **A state has its sign.** Red, yellow and green come with words, in a `CarbonTag`, a `CarbonBanner` or a toast.
   *Check: in a grey copy of the picture one still knows what failed.*
6. **Words at the start, icon at the end.** The words of a `CarbonButton` begin at its start and its `icon:` stands at its
   end: the part does so. A button names the act (Back up, not OK). *Check: no centred text in a button, no button called Yes or OK.*
7. **A dialog's buttons fill its foot.** Two halves, the main one last. The title asks the question, the text says what
   follows. *Check: the last of `actions:` of a `CarbonDialog` is the `CarbonButton.primary`.*
8. **Small and even type.** `theme.textTheme.bodyCompact01` for rows and labels of controls, `theme.textTheme.body01` for
   text to read, `theme.textTheme.label01` for what is over a value, `theme.textTheme.headingCompact01` for a group's name.
   *Check: no `TextStyle`, and no size over `theme.textTheme.heading04` but in a figure.*
9. **Carbon's steps.** `CarbonSpacing.spacing05` inside a box, `CarbonSpacing.spacing06` between the parts of a page,
   `CarbonSpacing.spacing07` between fields and between sections; a table touches its toolbar.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No round button that floats over the page: the main act stands in the page.
- No box round a table and no zebra stripes with rules: one of them is enough.
- No illustration to fill an empty corner; space is part of the grid.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

CarbonTheme.of(context)

## App in the test

## More parts

### Page
- CarbonApp: The app itself: theme, dark theme, toasts, page motion.
- CarbonScreen: Every page: its bar, its scrolling body, its footer.
- CarbonPageRoute: Pushes a page.
- CarbonLayer: One step of grey for a region of your own; the parts on it follow.

### Tables and forms
- CarbonTableController: Holds a CarbonDataTable's rows, its order, its filter and its pages.
- CarbonField: A name, a help text and an error round a control that has none.
- CarbonSwitchListTile: A setting in one row with its switch.

### Over the page
- showCarbonDialog: Shows a dialog and gives back its answer.
- CarbonContextMenu: Commands on a right click or a long press.

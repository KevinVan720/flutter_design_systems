---
look: minimal
fontLoader: minimalLoadFonts
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the minimal_ui package, the Minimal design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on minimal_ui or imports
  package:minimal_ui/minimal_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  MinimalTextTheme: theme.text.body
  MinimalColors: theme.colors.mutedForeground
  MinimalSpacing: MinimalSpacing.s16
  MinimalLayout: MinimalLayout.formWidth(context)
  MinimalFormat: MinimalFormat.money(context, 1250)
  MinimalTone: MinimalTone.success
  MinimalTaskStatus: MinimalTaskStatus.active
---

## Intro

Minimal is neutral surfaces, thin lines in place of boxes, small dense type and one accent colour. Rows and forms stand
straight on the page; what a page is about is said by order, weight and figures that align, not by frames or colour.

## Set up

```sh
flutter pub add minimal_ui lucide_icons_flutter
```

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(
    title: 'Issues',
    debugShowCheckedModeBanner: false,
    home: IssuesPage(),
  ),
);
```

`MinimalApp` is the whole app: light and dark after the device, page motion, toasts, the words of every part. Put no
other app widget around it. For a brand colour give it two themes: `MinimalThemeData.from(primary: …)` as `light:` and
the same with `brightness: Brightness.dark` as `dark:`.

Icons are `LucideIcons`, handed to a part as `Icon(LucideIcons.plus)`: the part sets their size, stroke and colour.

## A page

```dart
class IssuesPage extends StatefulWidget {
  const IssuesPage({super.key});

  @override
  State<IssuesPage> createState() => _IssuesPageState();
}

class _IssuesPageState extends State<IssuesPage> {
  static const issues = [
    ('Login code arrives late', MinimalPriority.urgent, 'Today'),
    ('Search forgets the filter', MinimalPriority.high, 'Wed'),
    ('Receipts print twice', MinimalPriority.medium, 'Fri'),
    ('Maps are too dim at night', MinimalPriority.low, '12 Jan'),
    ('Export leaves out notes', MinimalPriority.low, '15 Jan'),
  ];

  final closed = <String>{'Receipts print twice'};

  Future<void> _close(String issue) async {
    final sure = await showMinimalDialog<bool>(
      context,
      builder: (context) => MinimalDialog(
        title: const Text('Close this issue?'),
        message: Text('“$issue” leaves the open list.'),
        confirmLabel: const Text('Close issue'),
        cancelLabel: const Text('Keep open'),
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => closed.add(issue));
    showMinimalSnackBar(
      context,
      'Issue closed',
      actionLabel: 'Undo',
      onAction: () => setState(() => closed.remove(issue)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final figures = MinimalStatRow.joined(
      children: [
        MinimalStat(label: 'Open', value: '${issues.length - closed.length}'),
        const MinimalStat(label: 'Due today', value: '1'),
        const MinimalStat(label: 'Median age', value: '2 d'),
      ],
    );
    final list = MinimalListSection(
      gutter: false,
      children: [
        for (final (issue, priority, due) in issues)
          MinimalListTile(
            leading: MinimalStatusIcon(
              closed.contains(issue)
                  ? MinimalTaskStatus.done
                  : MinimalTaskStatus.todo,
            ),
            title: Text(issue),
            meta: Text(due),
            metaWidth: 48,
            trailing: MinimalPriorityIcon(priority),
            muted: closed.contains(issue),
            onTap: closed.contains(issue) ? null : () => _close(issue),
          ),
      ],
    );
    const week = MinimalSection(
      title: 'Closed this week',
      count: Text('24'),
      child: MinimalBarChart(
        [3, 6, 4, 7, 4],
        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
        height: 180,
        semanticLabel: 'Issues closed on each day of this week',
      ),
    );
    final wide = MediaQuery.sizeOf(context).width >= MinimalLayout.expanded;
    return MinimalScaffold(
      maxWidth: wide ? 1200 : null,
      topBar: MinimalAppBar(
        title: 'Issues',
        actions: [
          MinimalButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () {},
            child: const Text('New issue'),
          ),
        ],
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: MinimalSpacing.s40,
              children: [
                Expanded(flex: 3, child: list),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: MinimalSpacing.s24,
                    children: [figures, week],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s24,
              children: [figures, list, week],
            ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `MinimalScaffold` and give it a `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A page to look through has its act at the end of `MinimalAppBar`, in `actions:`. A form has it in the `footer:` of
  `MinimalScaffold`; with a sum or a count beside it, as a `MinimalActionBar`. There is no floating button.
- Two to five main places: `MinimalAppShell.branches` with a `MinimalScaffold` for each. It is a tab bar on a phone, a
  rail from 600 and a sidebar from 960.
- Another page: `Navigator.of(context).push(MinimalPageRoute<void>(builder: (context) => const IssuesPage()))`. The bar
  shows its way back by itself.

## Choices

| A page of settings | `MinimalFormSection` for each subject, with `MinimalFormRow` in it: the label, and a `MinimalSwitch` or the value as `trailing:` | a `MinimalCard` for each setting |
| One of two to four short words, all in view | `MinimalSegmentedButton` | `MinimalSelect`: it hides them |
| One of a few options that need a line of words each | `MinimalSelectionGroup` with `MinimalChoiceRow` | `MinimalSegmentedButton` |
| Fields of a form | `MinimalTextFormField` in a `MinimalForm`, sent with `MinimalForm.submit(context)` | `MinimalTextField` with checks of your own |
| The properties of a new thing (due, priority, project) | `MinimalPropertyBar` with `MinimalPropertyPill` | a field with a label for each |
| Filters over a list | `MinimalFilterBar` | `MinimalTabBar` |
| Where a piece of work stands | `MinimalStatusIcon` before its title | a coloured row or a coloured title |
| How one record stands (Paid, Late) | `MinimalTag` or `MinimalStatusBadge` with a `tone:` | words in a colour |
| The figures of a page | `MinimalStatRow.joined` with two to four `MinimalStat` | a `MinimalCard` for each figure |

## Rules

Each rule has a way to check it.

1. **Lines, not boxes.** `MinimalListSection`, `MinimalFormSection`, `MinimalSection`, `MinimalTable` and charts stand
   straight on the page. `MinimalCard` is for one thing that stands apart (a plan, a note, an order's sum).
   *Check: no list, form, table or chart stands in a `MinimalCard`, and no card in a card.*
2. **The accent is spent once.** The plain `MinimalButton` is the page's one act. Others take
   `variant: MinimalButtonVariant.secondary` or `variant: MinimalButtonVariant.ghost`; what deletes takes
   `variant: MinimalButtonVariant.destructive`. *Check: on any page at most one plain `MinimalButton` can be seen.*
3. **Colour says a state.** It comes from a `MinimalTone` on a `MinimalTag`, a `MinimalStatusBadge` or a `MinimalStat`,
   always with a word or a figure. *Check: no row, title or surface is coloured for its looks.*
4. **Figures align.** Money, days and times come from `MinimalFormat`; an id, a time or a code stands in
   `theme.text.mono`, a leading figure in `theme.text.figure`. In a list they stand in `meta:` of `MinimalListTile`, with one
   `metaWidth:` for all rows, so that what stands before them aligns too. *Check: go down the end of a list: marks stand
   under marks and figures end on one line.*
5. **Small headings.** `MinimalSection`, `MinimalFormSection` and `MinimalSectionHeader` print their title in small
   capitals by themselves: write it as a sentence begins. `theme.text.h1` and larger are for a page that is one text.
   *Check: no words typed in capitals; no heading larger than the bar's title on a page of lists.*
6. **Dense, and the same everywhere.** A `MinimalListTile` is 44 high, with `dense: true` 36; a button, a field and a select in one
   line share their height. For more or less room set `density:` on `MinimalApp`, never a height on one part.
   *Check: no `SizedBox` with a height and no `Padding` round a row, a field or a button.*
7. **Quiet words are quiet by role.** A second line, a note and a caption take `theme.text.caption` or
   `theme.colors.mutedForeground`; no third grey. *Check: no `TextStyle(`, no opacity on words.*
8. **Its own distances.** `MinimalSpacing.s24` between parts of a page, `MinimalSpacing.s16` between fields,
   `MinimalSpacing.s8` between things in a row, `MinimalSpacing.s40` between two columns.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **A width for reading.** `MinimalScaffold` takes `maxWidth: MinimalLayout.contentWidth(context)` for one list and
   `maxWidth: MinimalLayout.formWidth(context)` for a form or settings; a page of two columns goes to 1200.
   *Check at 1440: a label and its control are never more than 640 apart, and no page of several parts is one narrow
   column beside an empty half.*

## Never

- No shadow on the page: only what floats (a menu, a dialog, a toast) casts one, and it brings its own.
- No filled panel behind a group, no icon in a coloured square, no emoji, no gradient.
- No second accent. A colour of a category stands in a small dot or a chart.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.minimalTheme

## App in the test

## More parts

### Page
- MinimalApp: The app itself: Minimal in light and dark mode, page motion, toasts.
- MinimalScaffold: Every page: its top bar, its body, its footer for the page's buttons.
- MinimalPageRoute: Pushes a page.
- MinimalNavItem: One place of the app shell.
- MinimalSection: A region of a page with its small heading, for what isn't a list.
- MinimalActionBar: A strip at a page's foot with a sum or a count beside the one act.
- MinimalLayout: The widths the layout changes at, and how wide a page's content stands.

### Rows and forms
- MinimalForm: The fields of a form, checked together when it is sent.
- MinimalTextFormField: A text field that is checked in a MinimalForm.
- MinimalFormSection: Form rows under a small heading and a line, without a card.
- MinimalFormRow: A setting or a form row: a label with its control at the end.
- MinimalInputRow: A text field inside a row of a form.
- MinimalSelectionGroup: One choice out of a few, as rows with a line between them.
- MinimalChoiceRow: One option of a MinimalSelectionGroup.
- MinimalPropertyBar: The properties of a new thing (due, priority, project) as small pills in a row.
- MinimalPropertyPill: One property of a MinimalPropertyBar.
- MinimalFilterBar: The filters over a list in one strip.
- MinimalMetaRow: Small facts of one thing on one quiet line.

### Marks and figures
- MinimalStatRow: Figures beside each other, equally high.
- MinimalStatusBadge: A small bordered word with a dot: how one record stands.
- MinimalPriorityIcon: How pressing a piece of work is, as three bars.
- MinimalSegmentBar: A count out of a small whole.
- MinimalFormat: Money, days and times as the reader's language writes them.

### Over the page
- showMinimalDialog: Opens a dialog and waits for its answer.
- MinimalComposer: The field a message is written in, growing line by line.
- MinimalHoldToConfirm: A button that fills while it is held, for what can't be undone.

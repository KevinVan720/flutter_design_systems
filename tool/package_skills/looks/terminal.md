---
look: terminal
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the terminal_ui package, the Terminal design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on terminal_ui or imports
  package:terminal_ui/terminal_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  TermTone: TermTone.success
  TermGlyphs: context.termGlyphs.check
---

## Intro

Terminal is a well-made terminal program: everything stands on a grid of characters, frames are drawn in lines with their
names cut into the top one, buttons stand in brackets, the chosen row is turned inside out, and every act shows its key.

## Set up

```sh
flutter pub add terminal_ui
```

```dart
import 'package:flutter/services.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(
  const TermApp(
    title: 'backups',
    debugShowCheckedModeBanner: false,
    home: BackupsPage(),
  ),
);
```

`TermApp` is the whole app: a dark screen or paper after the device, the change of screens, toasts, the words of every part.
Put no other app widget around it. A brand's colour is the one accent: `TermThemeData.dark(accent: …)` as `darkTheme:` and
`TermThemeData.light(accent: …)` as `theme:`.

A glyph is a character in a `Text`, such as `Text('≡')`; no icon package is needed.

## A page

```dart
class BackupsPage extends StatefulWidget {
  const BackupsPage({super.key});

  @override
  State<BackupsPage> createState() => _BackupsPageState();
}

class _BackupsPageState extends State<BackupsPage> {
  final runs = [
    ('today 04:00', '4.2 gb in 6 min', true),
    ('yesterday 04:00', '3.9 gb in 5 min', true),
    ('friday 04:00', 'the disk was full', false),
    ('thursday 04:00', '4.0 gb in 6 min', true),
  ];

  bool running = false;

  void _run() => setState(() => running = true);

  Future<void> _delete(int i) async {
    final run = runs[i];
    final sure = await showTermConfirmDialog(
      context: context,
      title: const Text('delete backup'),
      message: Text('“${run.$1}” is gone for good.'),
      confirmLabel: 'delete',
      cancelLabel: 'keep',
      isDestructiveAction: true,
    );
    if (sure != true || !mounted) return;
    setState(() => runs.remove(run));
    showTermToast(context, message: 'backup deleted', tone: TermTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final disk = TermPane(
      title: const Text('disk'),
      trailing: const Text('nas-01'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TermMeter(
            value: .72,
            label: const Text('used'),
            reading: const Text('720 of 1000 gb'),
          ),
          SizedBox(height: grid.lines(1)),
          Text(
            running ? 'next: running now' : 'next: tomorrow 04:00',
            style: context.termTheme.dimStyle,
          ),
        ],
      ),
    );
    final list = TermPane.list(
      title: const Text('last runs'),
      children: [
        for (final (i, (time, note, good)) in runs.indexed)
          TermListTile(
            leading: Text(good ? '✓' : '✗'),
            title: Text(time),
            subtitle: Text(note),
            action: TermIconButton(
              glyph: const Text('×'),
              semanticLabel: 'delete the backup of $time',
              onPressed: () => _delete(i),
            ),
          ),
      ],
    );
    const week = TermPane(
      title: Text('size'),
      child: TermBarChart(
        unit: 'gb',
        semanticLabel: 'Size of each backup of this week in gigabytes',
        bars: [
          ('mon', 3.8),
          ('tue', 4.1),
          ('wed', 4),
          ('thu', 4),
          ('sat', 3.9),
        ],
      ),
    );
    // A button shows its key; the page makes the key work.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyR): () {
          if (!running) _run();
        },
      },
      child: Focus(
        autofocus: true,
        includeSemantics: false,
        child: TermScaffold(
          statusLine: TermStatusLine(
            mode: Text(running ? 'RUNNING' : 'IDLE'),
            segments: [TermStatusSegment('${runs.length} backups')],
            keys: const [(keys: 'r', label: 'run now')],
          ),
          body: TermScreen(
            title: const Text('backups'),
            maxCols: 132,
            actions: [
              TermButton.filled(
                label: const Text('run now'),
                shortcut: const SingleActivator(LogicalKeyboardKey.keyR),
                onPressed: running ? null : _run,
              ),
            ],
            body: MediaQuery.sizeOf(context).width >= 1024
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            disk,
                            SizedBox(height: grid.lines(1)),
                            week,
                          ],
                        ),
                      ),
                      SizedBox(width: grid.cols(2)),
                      Expanded(child: list),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      disk,
                      SizedBox(height: grid.lines(1)),
                      list,
                      SizedBox(height: grid.lines(1)),
                      week,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows make the
  `body:` of `TermScaffold` a `Column` of a `TermTopBar` and an `Expanded` `ListView.builder`.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act of a screen is a `TermButton.filled` in the `actions:` of `TermScreen`, with its `shortcut:`, and its key in the
  `TermStatusLine`. A form has it under its last field. Nothing floats over the text.
- Two to five main places: `TermScaffold.branches` with a screen for each. It is a line of windows on a phone, a rail from
  600 and a pane down the side from 1100.
- Another screen: `Navigator.of(context).push(TermPageRoute<void>(builder: (context) => const BackupsPage()))`. The title line
  shows its way back by itself.
- A form is checked when it is sent, not while someone types: the button looks at the answers and gives `TermTextField`
  its `errorText:`; the next edit takes it away.

## Choices

| Something set apart | `TermPane` with its `title:` | a heading over plain text |
| Rows | `TermPane.list` with `TermListTile` | `TermPane` with a `Column` of texts |
| A share or a level | `TermMeter`, with its figure as `reading:` | `TermGauge` |
| Values of a week | `TermBarChart`; `TermSparkline` in one line | `TermLineChart` for five numbers |
| Can this really go? | `showTermConfirmDialog`: a y/N question | `TermDialog` with buttons of your own |
| Fields of a form | `TermTextField.inline`: name and answer on one line, as in a config file; `TermFieldset` round others | `TermTextField` in several columns |
| Where am I and what works here | `TermStatusLine` | a line of small text under the title |
| What someone may do from the keyboard | `TermCommandPalette` | a page of buttons |

## Rules

Each rule has a way to check it.

1. **Everything on the grid.** Widths are `grid.cols(…)`, heights `grid.lines(…)`, from `context.termGrid`. *Check: no
   number of pixels in a `SizedBox`, a `Padding` or a `Row`.*
2. **One size of type.** Weight, dimness and turning inside out say what matters: `theme.textStyle`, `theme.boldStyle`,
   `theme.dimStyle`; `theme.displayStyle` for one large figure at most. *Check: no `TextStyle(`, no `fontSize:`.*
3. **Small letters.** Names, buttons and messages are in small letters and short; capitals are for the `mode:` of
   `TermStatusLine`. *Check: read the buttons; none begins with a capital.*
4. **Every act has a key.** `shortcut:` on a `TermButton` shows the key and the `keys:` of `TermStatusLine` name it,
   written as the button writes it (`^S` for Ctrl and S); what makes it work is a `CallbackShortcuts` round the screen,
   as above. A letter alone is a key only where nothing is typed: beside a field take Ctrl. *Check: do the screen's act
   without the mouse.*
5. **One filled button.** `TermButton.filled` is the screen's act; every other is `TermButton` in its brackets.
   *Check: at most one can be seen; an open question counts as a screen of its own.*
6. **Never by colour alone.** A state has its sign: `✓`, `✗`, `!`, `i`. A `TermTone` on `TermTag`, `TermBanner` and
   `showTermToast` brings it. *Check: turn the screen grey in your mind; it still reads.*
7. **One frame, not two.** No `TermPane` stands in a `TermPane`. *Check: follow each frame down.*
8. **Nothing slides.** Structure appears and goes in one step. *Check: no `AnimatedContainer`, no slide of your own, no
   floating button, no carousel.*
9. **A width for reading.** `maxCols: 132` on `TermScreen` for a screen of several panes, `maxCols: TermScreen.formCols` for
   a form, settings or one list. *Check at 1440 and 2560: no line of words runs across the whole window.*

## Never

- No round corners, no shadows, no icons drawn in curves, no pictures as decoration.
- No green rain, no typing effect on text people wait for, no tube glow without being asked for one.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.termTheme

## App in the test

## More parts

### Screen
- TermApp: The app itself: the look in light and dark mode, screen change, toasts.
- TermScreen: One screen: its title line and its scrolling body.
- TermPageRoute: Pushes a screen.
- TermNavigationDestination: One place of the app shell, with the key that goes there.
- TermStatusLine: The line at the foot: where you are, what counts, which keys work.
- TermStatusSegment: One stretch of the status line.
- TermGrid: The size of a cell, for every distance.

### Rows and forms
- TermFieldset: Controls that answer one question, under one label.
- TermTimeField: A time typed in its parts.
- TermHoldToConfirm: A button that fills cell by cell while it is held, for what can't be undone.

### Over the screen
- showTermConfirmDialog: Asks a y/N question and waits for the answer.
- showTermDialog: Opens a dialog of your own.
- showTermSheet: Opens a sheet at the foot.
- showTermActionSheet: A short list of commands on one thing.
- TermContextMenu: Commands on a right click or a long press.

### Drawing
- TermBracketSet: The brackets round buttons, boxes and chips, for the whole app.
- TermSpinnerFrames: The signs a wait runs through.
- TermBarGlyphs: What bars are drawn in.
- TermCrt: A tube's glow and lines over the screen; off by itself.
- TermPagePattern: Bars printed across the page, under what stands on it; none by itself.
- TermPageGround: The page's ground with its bars, for a page of your own that is no screen or scaffold.

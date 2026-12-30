# Every check

Each check has a `label` for its messages (`DesignTapTargetCheck(label: 'Settings')` begins them with "Settings"). Its
own documentation has the rest of its arguments, such as tolerances and smallest sizes.

## What a control says and does

These read the semantics tree, the layout and hit testing. Run each on a whole screen, except the one for radio groups,
which takes one group.

- `DesignCheckableCheck`: each checkbox, radio and switch says what it is, as Flutter's do: a node that says it is
  checked or toggled does not also say it is a button, and a radio says whether it is checked.
- `DesignRadioGroupCheck`: a group of radios answers the keyboard as Flutter's `RadioGroup` does: one tab stop, on
  the chosen radio, and arrow keys that move round the radios that can be chosen and choose them. It moves the focus
  and presses keys, so it takes the tester's `sendKeyEvent` and `pump`.
- `DesignFieldSemanticsCheck`: each control inside a `RawInputDecorator` takes a tap through the semantics tree (a
  screen reader's, or a click on the web with semantics on) on a node of its own, a stepper's buttons lie under no
  node that would take their tap, and the field's label is read once.
- `DesignTextFieldNameCheck`: each text field says a name (a label, a hint or a tooltip) on its own node, so a
  screen reader does not read it as "text field" alone.
- `DesignFieldNodesCheck`: a text field keeps its nodes as its text changes: its entry is the same node after the first
  letter, and no node it had goes or changes role (on the web the entry's node is the browser's input, and a new one
  loses what was typed meanwhile). A test reads the fields, types, then checks them.
- `DesignTooltipNodeCheck`: each tooltip is on the node of the control it tips, so a screen reader reads them as one.
- `DesignFontFamilyCheck`: an app's own font families (`families`) reach the text on a screen, typed text included, as
  the app names them. A text style made with `package:` keeps it under another style, so an app's `Inter` becomes
  `packages/my_design/Inter`, which no one registers, and the text is drawn in another font without a word.
- `DesignControlNodesCheck`: each control keeps a node of its own: two controls that come to one node (a row's
  trailing "more" button merged into the row's node) are named, as a tap through the semantics tree reaches one of
  them. A checkbox, radio or switch merged into its row is one control with the row, as Flutter's `CheckboxListTile` is.
- `DesignNavigationCheck`: with a page pushed in the body, each destination of the navigation (a bar's, a rail's, a
  sidebar's) is still in the semantics tree and takes a tap. A rail painted before the body's navigator drops out
  under the page's barrier, though it shows.
- `DesignListSideCheck`: each open list that asks for below opens below its field while the room below holds it, or
  200 px of a longer one, as Material's menus and autocomplete do. A popover is held to its placement: its
  `preferredExtent`, and all of a surface placed with `RawPopoverFit.whole` (a month), which opens above where only
  above holds it whole.
- `DesignFieldWordsCheck`: a text field's help and error are read with the field, on its node or inside it, as
  Material's `TextField` reads them, not on a node beside it.
- `DesignOverlayCheck`: each open overlay (a popover, a menu, a picker, a sheet, a dialog) shows whole: all it paints
  stands on the screen, nothing in it is cut, and a grid in it (a month) doesn't shrink and scroll where the other
  side of its anchor holds it whole, nor scroll sideways by less than one of its controls.
- `DesignOverflowCheck`: no row or column holds more than it has room for; run it at text scale 2 too.
- `DesignDialogActionsCheck`: a dialog's actions stand in one row, or else in one column of one width with the
  confirming action on top; never some side by side and one under them.
- `DesignTapTargetCheck`: every control's tap target reaches the minimum size for the input (a phone's screen is read
  for a finger, a desk's for a pointer), and its target is where it is drawn; a text field's own keys (a clear or reveal
  key whose node lies in the field's) are part of the field's reach.
- `DesignCursorCheck`: a pointer over a live control shows the click cursor over its whole hit area, or one that
  says more (a text field's text cursor, a handle's grab, a divider's resize), and over an off control nothing of
  its own.
- `DesignDragCursorCheck`: each part a mouse drags says so and holds it for the whole drag, as `RawRangeSlider`
  and `RawReorderableList` do: a slider's track shows the click cursor and its thumb grabs, a handle, a wheel or a
  knob grabs (a divider or a colour area may show its own resize or crosshair), a drag shows grabbing (or that
  cursor) after every move and every frame until the drop, and an off slider shows the arrow. It drags each part
  with a mouse of its own, so it takes the tester's `sendEventToBinding` and `pump`.

The minimum sizes are the ones the `RawTapTargetScope` round each control declares (ui_core's `RawTapTargets.fallback`
where none does).

## What is drawn

These read the layout and, where only they show it, the painted pixels.

- `DesignLabelCheck` needs no list of controls: on any screen (each showcase page, each app screen) it reads every
  control that draws a visible box around one line of text or an icon, and checks that the label sits on the middle of
  the box (text by its capitals, so descenders do not count; an icon by its drawn pixels), giving the offset as laid out
  and as drawn. A label beside a text entry of more than one line (a note field) stands on the entry's first line and is
  held to that line's capitals instead. A painted mark that starts the row of a control's text (a way back's triangle,
  drawn by a custom paint holding no text) is read by its drawn pixels, as an icon is. Its `checkDensities` runs a
  screen under each density a design system ships. Given a `drawnTolerance` (a design system that wraps its labels in
  `RawCapCenter` gives 0.5), it holds each label's capitals, as drawn, to the middle of its visible box in device
  pixels, and an icon or a painted mark beside a label to the label's capitals.
- `DesignFaceInsetCheck`: a filled or outlined visible box keeps its label's drawn pixels at least 4 px from its edges,
  the least Material's buttons, chips and segments keep at any text scale.
- `DesignContrastCheck` measures the contrast each run of text and each icon a screen draws reads against what is drawn
  under it, and each checkbox, radio and switch at rest (unchecked, not chosen, at off) against the background round it:
  its advisories list every reading, with the colours and the ratio. It holds no levels of its own, and fails only under
  those a test passes (`failUnder: DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3, controls: 3)`, WCAG 2's
  AA, for an app that must meet it). A disabled control is left out, as is text over a background the read boundary holds
  translucent. Its `sweep` reads a screen in each of `DesignPalette.common`, the palettes people name most, in light and
  dark mode.
- `DesignPageDotsCheck` reads each dot of a row of page dots (a carousel's, a paged view's; `dots` names the
  design system's widget) against the background it is drawn on, as the colour of its drawing that stands out most, and
  fails under 3:1, WCAG 2's level for the graphics a control needs (1.4.11): a dot that isn't the current page shows no
  mark of its state, so only its own drawing tells a page is there.
- `DesignKeyboardCheck` raises an on-screen keyboard (`height`) under each text field of an open dialog, sheet, popover
  or command palette, and names a line being typed that isn't whole over it, a field that loses the focus as it comes
  up, and a control that can't be scrolled to.
- `DesignListContentCheck` puts lists where an app gives the content of a dialog, a sheet or a popover (a `ListView`, a
  column with an `Expanded` list, the design system's own group of rows), and names one that can't be laid out, that
  builds every row at once, or whose last row can't be scrolled to, with the on-screen keyboard down and up.
- `DesignPaletteFieldCheck` types each of `queries` in an open command palette, and names a field that moves as its list
  gets shorter.
- `DesignFocusInViewCheck` goes through a page with Tab, and back with Shift and Tab, scrolling it away from the focus
  before each press, and names a control that stays out of view, and a page that scrolls though the control was in
  sight.
- `DesignTabRoundCheck` goes through a page with Tab until it comes round, and names a control or a part that Tab
  doesn't leave.
- `DesignFocusMarkCheck` goes through a page with Tab and names a control that hardly shows it has the focus, and a
  focus ring that is cut at a side by the list it is in or the row beside it.
- `DesignEdgeShapeCheck` goes through a page with Tab and names a focus ring, an error's line, or what a pointer or a
  finger brings, that hasn't the corners of the control it is drawn on.
- `DesignFillWidthCheck` lays a part without a width (a placeholder, a progress bar, a divider, a text field) out in a
  `Column` from its start, a list, an `Expanded` and, where it has a width of its own, a `Row`, and names one that
  throws, draws nothing or stands narrower than its room.
- `DesignWordBreakCheck` names a word broken across two lines ("Groce" over "ries"): a box too narrow for its longest
  word.
- `DesignClipCheck` names a control a clip round it cuts (a month's Saturday cut by the room it is in), giving how much
  of it shows, and text cut by a clip or by its box (a line past its end, text past its last line with no ellipsis);
  what scrolls is read only against the clips inside its viewport, so the rest of a list is not cut, and a control
  wholly past a clip is hidden, not cut.
- `DesignShadowClipCheck`: no shadow, glow or rim is cut flat by a clip round it, and none shows square behind a round
  visible box. A scroll view's edge along its scroll, with more content past it, is scrolling, not a cut; at the end of
  its content, and across its scroll, the cut counts. Given `near:` (a control's rect), it reads only the casts that
  reach it, as a test of one control's press, hover or focus needs.
- `DesignBlurCheck` names what draws a blur whose sigma is 0.5 or less. A phone's renderer takes it for no blur, and then
  blurs it the long way, in every frame; 0.51 looks the same and is drawn quickly. With `mostOnWeb: 0` it also names the
  blurs a browser draws the long way: the shadow of a pill, a key or any outline that is no large round box.

The checks that read pixels read what is painted, and only that: not an `IndexedStack`'s other children, nor what
`Offstage` or `Visibility` keeps laid out, nor what a transform scales to nothing (an empty checkbox's check), nor a
list's rows laid out past what it shows (its cache extent); the rest of the screen is read without them. Before any of
them, a test loads every font family in the package's FontManifest.json (`setUpAll(loadFontManifest)`) and lets the
screen's images decode (each check's documentation shows how); text drawn in the test's own font fails the label check
once, with that reason, and a screen repainted since its last frame stops a check with that reason.

## How to run them

Twenty-one of them are
`DesignCheck`s, which `tester.runDesignCheck` runs on the whole app or, given `at:`, one part of it; each also has a
`check` method that takes an element and the tester's `pump` or `runAsync` as functions, so it can run outside a test
too. The other four take inputs a screen doesn't hold.

| Check | Run with |
| --- | --- |
| `DesignCheckableCheck` | `await tester.runDesignCheck(check)` |
| `DesignRadioGroupCheck` | `await check(group, before: node, sendKeyEvent: tester.sendKeyEvent, pump: tester.pump)`: `group` an element inside the group, `before` the focus node of the control just before it (`Focus.of(tester.element(find.text('Previous')))`) |
| `DesignFieldSemanticsCheck` | `await tester.runDesignCheck(check)` |
| `DesignTextFieldNameCheck` | `await tester.runDesignCheck(check)` |
| `DesignFieldNodesCheck` | `final before = check.read(screen);`, then type, pump and `check(before, screen)` |
| `DesignTooltipNodeCheck` | `await tester.runDesignCheck(check)` |
| `DesignFontFamilyCheck` | `await tester.runDesignCheck(check)`; made with `families`, the ones the screen's own text styles name |
| `DesignControlNodesCheck` | `await tester.runDesignCheck(check)` |
| `DesignNavigationCheck` | `check(screen, destinations: ['Home', 'Search'])`, with a page pushed in the body |
| `DesignListSideCheck` | `await tester.runDesignCheck(check)`, with the list open |
| `DesignFieldWordsCheck` | `await tester.runDesignCheck(check)`; made with `words`, the help and error text of the fields on the screen |
| `DesignOverlayCheck` | `await tester.runDesignCheck(check)`, with the overlay open |
| `DesignOverflowCheck` | `await tester.runDesignCheck(check)` |
| `DesignDialogActionsCheck` | `await tester.runDesignCheck(check)` with `at:` the dialog; made with `actions`, the action labels as a screen reader reads them, in order |
| `DesignTapTargetCheck` | `await tester.runDesignCheck(check)` |
| `DesignCursorCheck` | `await tester.runDesignCheck(check)` |
| `DesignDragCursorCheck` | `await tester.runDesignCheck(check)`; values change and lists reorder, so show the screen afresh before another check |
| `DesignLabelCheck` | `await tester.runDesignCheck(check)`, or `await checkDensities(densities: ..., screen: ..., pump: tester.pumpWidget, runAsync: tester.runAsync)` |
| `DesignFaceInsetCheck` | `await tester.runDesignCheck(check)` |
| `DesignContrastCheck` | `await tester.runDesignCheck(check)`, or `await sweep(show: ..., screen: ..., runAsync: tester.runAsync)`; made with `failUnder`, the levels the app must meet (none by default) |
| `DesignWordBreakCheck` | `await tester.runDesignCheck(check)` |
| `DesignClipCheck` | `await tester.runDesignCheck(check)` |
| `DesignShadowClipCheck` | `await tester.runDesignCheck(check)` |
| `DesignBlurCheck` | `await tester.runDesignCheck(check)`, in each state that draws a shadow of its own |
| `DesignToneCheck` | `check(sets)`: the design system's `DesignToneSet`s |

Each returns a `DesignReport`: `expect(report, hasNoDesignProblems)`, or `report.verify()`, fails the test with its
problems, and `advisories` lists what it reports without failing.

## Over variants of a screen

`DesignSweep` runs any check over named variants of a screen: a design system's style presets, its palettes, its
densities, text scale 2, right to left. `show` puts the screen in each variant and pumps it; `run` checks it after each,
and returns one report whose lines are headed with the variant's name:

```dart
final report = await DesignSweep<double>(
  variants: const {'text scale 1': 1, 'text scale 2': 2},
  show: (scale) async {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  },
).run(() => tester.runDesignCheck(const DesignOverflowCheck()));
expect(report, hasNoDesignProblems);
```

A design system runs its checks on its own defaults and its presets this way. None of them is a limit on an app: an app
that shrinks a target or a padding fails only its own tests, if it runs them.

## As Flutter's accessibility guidelines

`package:ui_core_test/guidelines.dart` offers the behaviour checks as guidelines, beside Flutter's
`androidTapTargetGuideline` and `labeledTapTargetGuideline`. Each reads every view's whole screen and fails with the
check's own lines:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/guidelines.dart';

import 'package:my_app/main.dart';

void main() {
  testWidgets('the settings screen meets the guidelines', (tester) async {
    await tester.pumpWidget(const MyApp());
    await expectLater(tester, meetsGuideline(checkableRoleGuideline));
    await expectLater(tester, meetsGuideline(textFieldNameGuideline));
  });
}
```

`checkableRoleGuideline`, `fieldSemanticsGuideline`, `textFieldNameGuideline`, `tapTargetReachGuideline`,
`cursorGuideline`, `labelPlacementGuideline`, `tooltipNodeGuideline`, `listSideGuideline`, `overlayGuideline`,
`overflowGuideline` and `controlNodesGuideline`. Only these eleven are guidelines; the other twelve checks (radio group,
field nodes, navigation, drag cursor, field words, dialog actions, visible-box inset, contrast, word break, clip, shadow
clip and tone) run as the table above shows. Contrast is no guideline: it measures, and fails only under the levels a
test passes; Flutter's `textContrastGuideline` holds text to WCAG's level as a guideline. Four of them could not be
guidelines, since a guideline reads a screen without changing it: the radio group check presses keys, the field nodes
check types, the drag cursor check drags and the navigation check needs a page pushed.

`DesignTapTargetGuideline` is Flutter's `MinimumTapTargetGuideline` for screens with typed dates and times: a day or an
hour is as wide as its figures and belongs to its field, so the field is held to the size and its parts are left out.

## The colours of a design system

One check reads what a test gives it, not a screen:

- `DesignToneCheck`: a design system's status tones (info, success, warning, danger and its own) stand apart in each
  palette, in light and dark mode: at least 24 apart in Material's HCT colour space, tone and chroma along the hue read as
  one line (Material's error red and an orange stand about 25 apart; two greens of one lightness, under 24).

Its documentation shows the test that lists the tones from the theme.

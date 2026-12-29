# Popover: `GlassPopover`

A popover is a small panel beside the thing that opened it.

**Use it** for a short note, or one or two controls, about that thing.

**Use instead:**

- [`GlassTooltip`](tooltip.md) for a hint that shows while pointing at a control.
- [`GlassMenu`](menu.md) for a list of commands.
- [`showGlassAlert`](dialog.md) when the app needs an answer before anything else.

## How it is made

`GlassPopover(…)`

- `required bool open`: Whether it is there.
- `ValueChanged<bool>? onOpenChanged`: Asks to close it, after a tap beside it, Escape or the system's back.
- `GlassKind kind = GlassKind.regular`: Regular or clear.
- `GlassShape? shape`: The outline of the glass without its tail.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `double margin = 7`: How far it stays away from the sides of the overlay and from what covers those, such as a notch.
- `GlassPopoverPlace? place`: Where it goes, when its caller decides that rather than the popover: given the box of `child`, the size of the glass and the room there is inside `margin`, all in one space, it says where the glass's top left corner goes and where it grows from.
- `GlassPopoverFeel feel = const GlassPopoverFeel()`: How it comes and goes.
- `String? semanticLabel`: What a screen reader calls it.
- `bool greysTint = true`: Whether the tint of what lies under it is grey while it is there, as iOS greys it under a popover; what lies on it keeps its colour.
- `bool flows = false`: Whether it grows out of the glass of `child` and goes back into it where that is one piece of glass in a bar, as a menu does out of its button: over it, without a tail.
- `required WidgetBuilder content`: What lies on it.
- `required Widget child`: What it points at.

## Its pieces

`GlassKind`: `regular`, `clear`, `sheet`

`GlassPopoverFeel(…)`

- `Duration delay = const Duration(milliseconds: 18)`: How long after it is asked to open it sets off.
- `Duration duration = const Duration(milliseconds: 345)`: How long it takes to open, as a spring's duration.
- `double bounce = .2`: How far it swings past its size at rest as it opens, from 0 for not at all.
- `Duration closeDelay = const Duration(milliseconds: 42)`: How long after it is asked to close it sets off.
- `Duration closeDuration = const Duration(milliseconds: 380)`: How long it takes to close, as a spring's duration.
- `double closeBounce = .157`: How much it bounces as it closes.

`GlassShape.capsule()`

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

Used with it: [`GlassButton`](icon-button.md).

## Read sharing details

Open Sharing details to see who can read the file. Dismiss the note and open it once more with the keyboard.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadSharingDetails extends StatefulWidget {
  const ReadSharingDetails({super.key});

  @override
  State<ReadSharingDetails> createState() => _ReadSharingDetailsState();
}

class _ReadSharingDetailsState extends State<ReadSharingDetails> {
  bool open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: open,
    onOpenChanged: (next) => setState(() => open = next),
    semanticLabel: 'Sharing details',
    content: (_) => const Padding(
      padding: EdgeInsets.all(20),
      child: Text('Only invited people can read this file.'),
    ),
    child: GlassButton(
      onPressed: () => setState(() => open = true),
      expanded: open,
      child: const Text('Sharing details'),
    ),
  );
}
```

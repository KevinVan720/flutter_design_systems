# Hover card: `Fluent2Popover`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`Fluent2Tooltip`](tooltip.md) for a few words about a control.

## How it is made

`Fluent2Popover(…)`

- `required String semanticLabel`: The popover's name, read as it opens.
- `required Widget Function(BuildContext, void Function()) trigger`: Builds the link under the pointer.
- `required Widget content`: Profile preview inside the flyout.
- `RawPopoverSide side = RawPopoverSide.below`: Chooses the preferred side of the anchor.
- `RawPopoverAlign align = RawPopoverAlign.start`: How it lines up with the trigger along that side.
- `double width = 288`: Its width, never wider than the window leaves.
- `Fluent2FlyoutAppearance appearance = Fluent2FlyoutAppearance.neutral`: Fluent's surface: neutral, brand or inverted.
- `Fluent2FlyoutSize size = Fluent2FlyoutSize.medium`: Its padding, Fluent's `size`.
- `bool openOnHover = false`: Shows the flyout on pointer entry.
- `Duration mouseLeaveDelay = const Duration(milliseconds: 500)`: How long a hover card stays once the pointer leaves the trigger and the card, Fluent's `mouseLeaveDelay`.

## Its pieces

`Fluent2FlyoutAppearance`: `neutral`, `brand`, `inverted`

`Fluent2FlyoutSize`: `small`, `medium`, `large`

Used with it: [`Fluent2Link`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Activate her name to read the same detail in the page.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class PreviewOwner extends StatefulWidget {
  const PreviewOwner({super.key});
  @override
  State<PreviewOwner> createState() => _PreviewOwnerState();
}

class _PreviewOwnerState extends State<PreviewOwner> {
  bool showProfile = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2Popover(
        semanticLabel: 'Mara Chen',
        openOnHover: true,
        trigger: (_, toggle) => Fluent2Link(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
        content: const Text('Design lead in Toronto.'),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```

# Hover card: `ApplianceHoverCard`

A hover card previews what is behind a name while someone points at it.

**Use it** with a mouse, for a person or a page named in a text.

**Use instead:**

- [`ApplianceTooltip`](tooltip.md) for a few words about a control.
- [`AppliancePopover`](popover.md) for something people open with a press.

## How it is made

`ApplianceHoverCard(…)`

- `required Widget child`: The named link that anchors the preview.
- `required WidgetBuilder card`: Supplies the profile information shown on hover.
- `double width = 280`: Maximum width of the preview.
- `MenuController? controller`: Opens and closes the card from outside: a tap on `child` opens it on a phone, where no pointer rests; null keeps one of its own.

Used with it: [`ApplianceLink`](link.md).

## Preview a file owner

Rest the pointer on Mara Chen to preview her role. Activate her name to read the same detail in the page.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceHoverCard(
        card: (_) => const Text('Design lead in Toronto.'),
        child: ApplianceLink(
          Text('Mara Chen'),
          onPressed: () => setState(() => showProfile = !showProfile),
        ),
      ),
      const SizedBox(height: 12),
      if (showProfile) const Text('Mara Chen · Design lead in Toronto.'),
    ],
  );
}
```

# Count badge: `Fluent2Badge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`Fluent2Tag`](tag.md) for a word.
- [`Fluent2Stat`](stat-tile.md) for a figure that matters by itself.

## How it is made

`Fluent2Badge(count, …)`

- `int count`: What it counts.
- `String? semanticLabel`: Names what the badge counts for a screen reader.
- `Widget? child`: Supplies the content inside the component.
- `int overflowCount = 99`: The largest count shown before it reads N+.
- `bool showZero = false`: Draw a zero count instead of nothing.
- `Fluent2BadgeCountColor color = Fluent2BadgeCountColor.brand`: Fluent's color.
- `Fluent2BadgeAppearance appearance = Fluent2BadgeAppearance.filled`: Selects the component’s visual treatment.
- `Fluent2BadgeSize size = Fluent2BadgeSize.medium`: Selects the size of the component.
- `Fluent2BadgeShape shape = Fluent2BadgeShape.circular`: Chooses the outline of the component.

`Fluent2Badge.dot(…)`: The 6 dot that says only that something is new ("New"). Without `count`, `overflowCount`, `showZero`, `size`.

## Its pieces

`Fluent2BadgeAppearance`: `filled`, `ghost`, `outline`, `tint`

`Fluent2BadgeCountColor`: `brand`, `danger`, `important`, `informative`

`Fluent2BadgeShape`: `circular`, `rounded`, `square`

`Fluent2BadgeSize`: `tiny`, `extraSmall`, `small`, `medium`, `large`, `extraLarge`

Used with it: [`Fluent2Button`](button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Inbox'),
        const SizedBox(height: 12),
        Fluent2Badge(unread, semanticLabel: '$unread unread messages'),
        const SizedBox(height: 12),
        Fluent2Button(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```

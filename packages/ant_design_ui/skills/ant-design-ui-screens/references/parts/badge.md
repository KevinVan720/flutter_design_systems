# Count badge: `AntBadge`

A count badge shows a small number beside a name or a symbol.

**Use it** for things that wait, such as unread messages.

**Use instead:**

- [`AntTag`](tag.md) for a word.
- [`AntStatistic`](stat-tile.md) for a figure that matters by itself.

## How it is made

`AntBadge(…)`

- `required int count`: How many.
- `int overflowCount = 99`: The most it says; more is this with a plus.
- `bool showZero = false`: Whether it shows a 0.
- `AntSize size = AntSize.middle`: How large the figure is: 14 high when small, else 20.
- `AntHue? hue`: Its colour in place of red, or of what `status` says.
- `String? semanticLabel`: What a screen reader says for the figure or the dot.
- `Widget? child`: What it stands on.

`AntBadge.dot(…)`: A dot, shown while `shows` is true. Also takes `bool shows = true`. Without `count`, `overflowCount`, `showZero`, `size`.

`AntBadge.status(…)`: A dot in the colour of `status`, with a `label` beside it. Also takes `required AntStatus status`, `Widget? label`. Without `count`, `overflowCount`, `showZero`, `size`, `child`.

## Its pieces

`AntHue`: `red`, `volcano`, `orange`, `gold`, `yellow`, `lime`, `green`, `cyan`, `blue`, `geekblue`, `purple`, `magenta`

`AntSize`: `small`, `middle`, `large`

`AntStatus`: `neutral`, `processing`, `success`, `warning`, `error`

Used with it: [`AntButton`](icon-button.md).

## Read messages

Begin with three unread messages. Mark one read to see the count fall, then reset the inbox when it is empty.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        const SizedBox(height: 8),
        AntBadge(count: unread, semanticLabel: '$unread unread'),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () =>
              setState(() => unread = unread == 0 ? 3 : unread - 1),
          child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
        ),
      ],
    ),
  );
}
```

# Icon button: `NothingIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`NothingButton`](button.md) when the symbol alone could be misread.
- [`NothingToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`NothingIconButton(…)`

- `required Widget icon`: The icon, usually a `NothingIcon`.
- `required String semanticLabel`: What the button does, for a screen reader.
- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `bool? isSelected`: Whether a toggle is on. A toggle that is on is filled. Null makes it a plain button.
- `bool loading = false`: Whether the action is still running. Dots take the icon's place, and presses are ignored.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`NothingIconButton.primary(…)`: The main action, filled. Without `isSelected`.

`NothingIconButton.accent(…)`: The one thing that matters, in the accent. Without `isSelected`.

`NothingIconButton.plain(…)`: The icon alone, with a disc under a pointer or a press.

Used with it: [`NothingIcon`](marks.md).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NothingIconButton(
        icon: const NothingIcon(NothingIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```

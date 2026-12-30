# Icon button: `HyperIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`HyperButton`](button.md) when the symbol alone could be misread.
- [`HyperToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`HyperIconButton(…)`

- `required Widget icon`: The icon, usually a `HyperIcon`.
- `required String semanticLabel`: What the button does, for a screen reader.
- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `bool? isSelected`: Whether a toggle is on. A toggle that is on has the accent. Null makes it a plain button.
- `bool loading = false`: Whether its work goes on.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`HyperIconButton.primary(…)`: The main action, in the accent. Without `isSelected`.

`HyperIconButton.plain(…)`: The icon alone, with a face under a pointer, a press or the keyboard.

## Its pieces

`HyperIcon(icon, …)`

- `HyperIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double? weight`: How thick its lines are, in the units of its box; 1.75 when null, and finer where a part shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Hyper's own theme, it does).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperIconButton(
        icon: const HyperIcon(HyperIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```

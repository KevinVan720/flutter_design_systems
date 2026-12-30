# Icon button: `AuroraIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`AuroraButton`](button.md) when the symbol alone could be misread.
- [`AuroraToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`AuroraIconButton(…)`

- `required Widget icon`: The icon, usually an `AuroraIcon`.
- `required String semanticLabel`: What the button does, for a screen reader.
- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `bool? isSelected`: Whether a toggle is on. A toggle that is on lights up. Null makes it a plain button.
- `bool loading = false`: Whether its work goes on.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`AuroraIconButton.primary(…)`: The main action, lit from below. Without `isSelected`.

`AuroraIconButton.plain(…)`: The icon alone, with a face under a pointer, a press or the keyboard.

Used with it: [`AuroraIcon`](light.md).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraIconButton(
        icon: const AuroraIcon(AuroraIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```

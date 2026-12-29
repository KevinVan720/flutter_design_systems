# Icon button: `BacklitIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`BacklitButton`](button.md) when the symbol alone could be misread.
- [`BacklitToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`BacklitIconButton(…)`

- `required Widget icon`: The icon: usually a `BacklitIcon`.
- `required String semanticLabel`: What it does, for a screen reader.
- `required VoidCallback? onPressed`: Called when it is pressed; null turns it off.
- `bool? isSelected`: Whether a toggle is on: it glows. Null when it is no toggle.
- `bool loading = false`: Whether work goes on: a light runs round its edge, and it takes no press.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`BacklitIconButton.primary(…)`: The main action, with a lamp behind it. Without `isSelected`.

`BacklitIconButton.plain(…)`: The icon alone, with a panel under a pointer, a press or the keyboard.

Used with it: [`BacklitIcon`](page.md).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitIconButton(
        icon: const BacklitIcon(BacklitIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```

# Icon button: `SpectrumActionButton.icon`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`SpectrumButton`](button.md) when the symbol alone could be misread.
- [`SpectrumToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`SpectrumActionButton.icon(…)`

- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `required Widget icon`: The icon, usually a `SpectrumIcon`.
- `required String semanticLabel`: What the button does, for a screen reader.
- `VoidCallback? onLongPress`: Called on a long press; a small triangle in the corner says that there is more.
- `bool? quiet`: Whether it has no background until you point at it.
- `SpectrumSize? size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.
- `SpectrumStaticColor? staticColor`: Its colour on a picture or a coloured ground; its group's when null.
- `bool pending = false`: Whether its work goes on.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Used with it: [`SpectrumIcon`](page.md).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumActionButton.icon(
        icon: const SpectrumIcon(SpectrumIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```

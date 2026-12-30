# Icon button: `AntButton.icon`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`AntButton`](button.md) when the symbol alone could be misread.
- [`AntToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`AntButton.icon(…)`

- `required VoidCallback? onPressed`: Called on a press; null turns the button off.
- `required Widget icon`: An icon beside them.
- `required String semanticLabel`: What a screen reader says in place of the words.
- `VoidCallback? onLongPress`: Called on a long press.
- `AntButtonType type = AntButtonType.standard`: How much it stands out.
- `bool danger = false`: Whether it destroys something.
- `bool ghost = false`: Whether it has no ground of its own, for a picture or a coloured one.
- `AntButtonShape shape = AntButtonShape.standard`: Its outline.
- `AntSize size = AntSize.middle`: How large it is.
- `bool loading = false`: Whether its work goes on.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

## Its pieces

`AntIcon(icon, …)`

- `AntIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Ant Design's own theme, it does).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton.icon(
        icon: const AntIcon(AntIcons.plusOutlined),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```

# Icon button: `PixelIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`PixelButton`](button.md) when the symbol alone could be misread.
- [`PixelToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`PixelIconButton(…)`

- `required Widget icon`: The glyph: usually a `PixelIcon`.
- `required String semanticLabel`: What the key does, for a screen reader.
- `required VoidCallback? onPressed`: Called when the key is pressed; null turns it off.
- `bool? isSelected`: Whether a toggle is on: the key stays latched half down. Null when it is no toggle.
- `bool flat = false`: Whether it shows no key at rest, as a bar's quiet action.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Used with it: [`PixelGapY`](page.md), [`PixelIcon`](drawn-in-pixels.md), [`PixelText`](drawn-in-pixels.md).

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelIconButton(
        icon: const PixelIcon(PixelIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const PixelGapY(6),
      PixelText('Loan period: $days days'),
    ],
  );
}
```

# Tooltip: `KeycapTooltip`

A tooltip is a few words that show while someone points at a control or reaches it with the keyboard.

**Use it** for the name of an icon button, or a hint people can do without.

**Use instead:**

- [`KeycapPopover`](popover.md) for a note that has to be read, or that holds a control.
- [`KeycapField`](form-field.md) for help with filling in a field.

## How it is made

`KeycapTooltip(…)`

- `String? message`: Its text.
- `Widget? richMessage`: Its text as a widget, shown in place of `message` (a screen reader hears `message`, or the widget's text when it is a `Text`).
- `required Widget child`: What it names.

Used with it: [`KeycapButton`](button.md).

## Explain a bookmark

Hover over Bookmark to reveal what saving the bookmark does. Try focusing it from the keyboard too. Activate the button to add the file, then activate it again to remove it.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class BookmarkHint extends StatefulWidget {
  const BookmarkHint({super.key});
  @override
  State<BookmarkHint> createState() => _BookmarkHintState();
}

class _BookmarkHintState extends State<BookmarkHint> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => KeycapTooltip(
    message: saved ? 'Remove from Saved files' : 'Keep in Saved files',
    child: KeycapButton(
      onPressed: () => setState(() => saved = !saved),
      child: Text(saved ? 'Remove bookmark' : 'Bookmark'),
    ),
  );
}
```

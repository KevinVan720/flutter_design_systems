# Code block: `RetroDesktopCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`RetroDesktopTextArea`](text-area.md) for text people edit.
- [`RetroDesktopKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`RetroDesktopCodeBlock(code, …)`

- `String code`
- `String? label`: The name of the file.
- `bool lineNumbers = false`: Shows the numbers.
- `bool wrap = false`: Whether a long line goes on under itself instead of scrolling.
- `TextDirection? textDirection`: Which way the lines run; null: from left to right, as code does.
- `bool copyable = true`: Whether it offers a copy.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The copy button's word; null: `RawWidgetsLocalizations.copyButtonLabel`, in the reader's language.
- `String? copiedLabel`: The copy button's word for a moment after a copy; null: `RawWidgetsLocalizations.copiedLabel`.

`RetroDesktopCodeBlock.lines(…)`: `lines` one by one: a change, or lines in their colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: RetroDesktopCodeBlock.lines(
        const [
          RawCodeLine('void main() {', number: 1),
          RawCodeLine("  print('Hello');", change: RawLineChange.removed),
          RawCodeLine("  print('Good morning');", change: RawLineChange.added),
          RawCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
```

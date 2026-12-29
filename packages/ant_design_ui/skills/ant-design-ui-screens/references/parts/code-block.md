# Code block: `AntCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`AntInput`](text-area.md) for text people edit.
- [`AntKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`AntCodeBlock(code, …)`

- `String code`: The code.
- `String? label`: What the code is: its language, a file's name.
- `bool lineNumbers = false`: Whether the lines are numbered.
- `bool wrap = false`: Whether a long line goes on under itself instead of scrolling.
- `TextDirection? textDirection`: Which way the lines run; null: from left to right, as code does. Give the reader's direction to words that are no code, such as a changed text.
- `bool copyable = true`: Whether it offers a copy.
- `VoidCallback? onCopy`: Told after the code was copied.
- `String? copyLabel`: The copy button's word; null: `RawWidgetsLocalizations.copyButtonLabel`, in the reader's language.
- `String? copiedLabel`: The copy button's word for a moment after a copy; null: `RawWidgetsLocalizations.copiedLabel`.

`AntCodeBlock.lines(…)`: `lines` one by one: a change, or lines in their colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: AntCodeBlock.lines(
        const [
          AntCodeLine('void main() {', number: 1),
          AntCodeLine("  print('Hello');", change: AntLineChange.removed),
          AntCodeLine("  print('Good morning');", change: AntLineChange.added),
          AntCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
```

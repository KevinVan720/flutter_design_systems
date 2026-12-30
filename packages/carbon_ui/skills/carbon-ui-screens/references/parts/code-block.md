# Code block: `CarbonCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`CarbonTextField`](text-area.md) for text people edit.
- [`CarbonKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`CarbonCodeBlock(code, …)`

- `String code`
- `String? label`: A label above the code, such as the language or a file name.
- `bool lineNumbers = false`: Whether the lines have numbers.
- `bool wrap = false`: Whether a long line continues on the next one instead of scrolling.
- `TextDirection? textDirection`: The direction of the lines; null is from left to right.
- `bool copyable = true`: Whether it has a copy button.
- `VoidCallback? onCopy`: Called after the code is copied.
- `String? copyLabel`: The copy button's name for a screen reader; null uses a standard one.
- `String? copiedLabel`: The copy button's name right after copying; null uses a standard one.

`CarbonCodeBlock.lines(…)`: A block with `lines` that can be marked as added or removed. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: CarbonCodeBlock.lines(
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

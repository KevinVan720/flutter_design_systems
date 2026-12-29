# Code block: `BacklitCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`BacklitTextField`](text-area.md) for text people edit.
- [`BacklitKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`BacklitCodeBlock(code, …)`

- `String code`: The code, or with `BacklitCodeBlock.lines` its lines, each with its number and its change.
- `String? label`: The name of the file or the language.
- `bool lineNumbers = false`: Whether the lines are numbered.
- `bool wrap = false`: Whether a long line goes on in the next one; by default the block scrolls sideways.
- `TextDirection? textDirection`: Which way the lines run; by default from left to right, as code does. Give the reader's direction to words that are no code.
- `bool copyable = true`: Whether it has a button that copies the code.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The words on that button.
- `String? copiedLabel`: Its words for a moment after a copy.

`BacklitCodeBlock.lines(…)`: `lines` one by one: a change, or lines in their colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: BacklitCodeBlock.lines(
        const [
          BacklitCodeLine('void main() {', number: 1),
          BacklitCodeLine(
            "  print('Hello');",
            change: BacklitLineChange.removed,
          ),
          BacklitCodeLine(
            "  print('Good morning');",
            change: BacklitLineChange.added,
          ),
          BacklitCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
```

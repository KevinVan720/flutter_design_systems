# Code block: `MinimalCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`MinimalTextArea`](text-area.md) for text people edit.
- [`MinimalKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`MinimalCodeBlock(code, …)`

- `String code`: The code, as it prints; of `MinimalCodeBlock.lines`, as it stands after the change.
- `String? label`: The name of the file.
- `bool copyable = true`: Whether it offers a copy action.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copiedMessage`: The toast the copy confirms with.
- `bool wrap = false`: Wrap long lines instead of scrolling them sideways.
- `TextDirection? textDirection`: Which way the lines run; null: from left to right, as code does.
- `bool lineNumbers = false`: Shows the numbers.

`MinimalCodeBlock.lines(…)`: A block showing `lines`, each with its own number, colours and change: a line that is new stands behind a `+` on the success tint, one taken away behind a `−` on the destructive one. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MinimalCodeBlock.lines(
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

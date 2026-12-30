# Code block: `SpectrumCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`SpectrumTextField`](text-area.md) for text people edit.
- [`SpectrumKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`SpectrumCodeBlock(code, …)`

- `String code`
- `String? label`: The name of the file, above the code.
- `bool lineNumbers = false`: Whether to show the numbers of the lines.
- `bool wrap = false`: Whether long lines wrap. By default the block scrolls sideways, and a line fades out where it goes on.
- `TextDirection? textDirection`: The direction of the lines. By default from left to right, as code runs.
- `bool copyable = true`: Whether to show the copy button.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The label of the button; "Copy" in the app's language when null.
- `String? copiedLabel`: The label for a moment after copying; "Copied" in the app's language when null.

`SpectrumCodeBlock.lines(…)`: A block with `lines`, such as the changes to a file or lines with colours. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: SpectrumCodeBlock.lines(
        const [
          SpectrumCodeLine('void main() {', number: 1),
          SpectrumCodeLine(
            "  print('Hello');",
            change: SpectrumLineChange.removed,
          ),
          SpectrumCodeLine(
            "  print('Good morning');",
            change: SpectrumLineChange.added,
          ),
          SpectrumCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
```

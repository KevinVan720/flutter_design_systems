# Code block: `AuroraCodeBlock`

A code block sets lines of code, or any other text whose lines matter, with numbers, copying and marks for lines that were added or removed.

**Use it** for a command, a file or a change to read or copy. Prose is plain text.

**Use instead:**

- [`AuroraTextField`](text-area.md) for text people edit.
- [`AuroraKbd`](keyboard-key.md) for the keys of a shortcut.

## How it is made

`AuroraCodeBlock(code, …)`

- `String code`
- `String? label`: The name of the file, above the code.
- `bool lineNumbers = false`: Whether to show the numbers of the lines.
- `bool wrap = false`: Whether long lines wrap. By default the block scrolls sideways, and a line fades out where it goes on.
- `TextDirection? textDirection`: The direction of the lines. By default from left to right, as code runs.
- `bool copyable = true`: Whether to show the copy button.
- `VoidCallback? onCopy`: Called after the code was copied.
- `String? copyLabel`: The label of the copy button; null takes `RawWidgetsLocalizations.copyButtonLabel`, in the app's language.
- `String? copiedLabel`: The label of the copy button for a moment after copying; null takes `RawWidgetsLocalizations.copiedLabel`.

`AuroraCodeBlock.lines(…)`: A block with `lines`, for a change to a file or for coloured code. Also takes `List<RawCodeLine> lines`. Without `code`.

## Review a change

One line was removed and one added. Copy the code: the numbers and the removed line stay behind.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: AuroraCodeBlock.lines(
        const [
          AuroraCodeLine('void main() {', number: 1),
          AuroraCodeLine("  print('Hello');", change: AuroraLineChange.removed),
          AuroraCodeLine(
            "  print('Good morning');",
            change: AuroraLineChange.added,
          ),
          AuroraCodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
```

# Toolbar: `HyperToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`HyperButtonGroup`](button-group.md) for two to four buttons.
- [`HyperMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`HyperSliverAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`HyperToolbar(…)`

- `required List<Widget> children`: The buttons, in reading order.
- `String? semanticLabel`: The name of the toolbar, for a screen reader.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a More button for the buttons that do not fit. Without it the row scrolls.
- `bool framed = true`: Whether the tools stand on a bar of their own. Over a picture that bar is glass.
- `bool isFloating = false`: Whether the bar floats over the page, with a shadow and frosted glass, as a phone's bar of places does.

## Its pieces

`HyperToolbarDivider(…)`

- `Axis direction = Axis.horizontal`: The direction of the toolbar.

Used with it: [`HyperBackdrop`](page.md), [`HyperButton`](button.md), [`HyperIconButton`](icon-button.md), [`HyperScene`](page.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HyperToolbar(
            semanticLabel: 'Text formatting',
            children: [
              HyperIconButton.plain(
                icon: const Text('B'),
                semanticLabel: 'Bold',
                isSelected: bold,
                onPressed: () => setState(() => bold = !bold),
              ),
              HyperIconButton.plain(
                icon: const Text('I'),
                semanticLabel: 'Italic',
                isSelected: italic,
                onPressed: () => setState(() => italic = !italic),
              ),
              HyperIconButton.plain(
                icon: const Text(
                  'U',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                semanticLabel: 'Underline',
                isSelected: underline,
                onPressed: () => setState(() => underline = !underline),
              ),
              const HyperToolbarDivider(),
              HyperButton.text(
                onPressed: () =>
                    setState(() => bold = italic = underline = false),
                child: const Text('Clear formatting'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Pack the tent before Friday.',
            style: TextStyle(
              fontWeight: bold ? FontWeight.w700 : null,
              fontStyle: italic ? FontStyle.italic : null,
              decoration: underline ? TextDecoration.underline : null,
            ),
          ),
        ],
      ),
    ),
  );
}
```

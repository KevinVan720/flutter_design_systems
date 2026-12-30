# Accordion: `AntCollapse`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`AntTabs`](tabs.md) for sections people switch between.

## How it is made

`AntCollapse<T>(…)`

- `required List<AntCollapsePanel<T>> panels`: The panels.
- `Set<T>? expanded`: The open ones; its own state when null.
- `Set<T> initiallyExpanded = const {}`: The ones open at first, where `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the ones that are to be open.
- `bool accordion = false`: Whether one closes when another opens.
- `bool bordered = true`: Whether a line is round it and each open panel is white.
- `bool ghost = false`: Whether it has no ground and no lines at all.
- `bool arrowAtEnd = false`: Whether the arrow stands at the title's end; on a phone it always does.
- `AntSize size = AntSize.middle`: How large it is on a computer.
- `int? headingLevel`: The heading level of the titles, for a screen reader.

## Its pieces

`AntCollapsePanel<T>(…)`

- `required T value`: The value it stands for in `AntCollapse.expanded`.
- `required Widget title`: The title.
- `required Widget child`: The content.
- `Widget? extra`: A widget at the end of the title, which can have its own button.
- `bool enabled = true`: Whether it can be opened and closed.
- `bool maintainState = false`: Whether `child` keeps its state while it is hidden.

`AntSize`: `small`, `middle`, `large`

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

class ReadQuestions extends StatelessWidget {
  const ReadQuestions({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: AntCollapse<String>(
        accordion: true,
        initiallyExpanded: const {'Delivery times'},
        panels: [
          for (final (title, answer) in _questions)
            AntCollapsePanel(
              value: title,
              title: Text(title),
              child: Text(answer),
            ),
        ],
      ),
    ),
  );
}
```

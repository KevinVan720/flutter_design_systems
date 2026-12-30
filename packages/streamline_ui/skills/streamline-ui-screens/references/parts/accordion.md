# Accordion: `StreamlineAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`StreamlineDisclosure`](disclosure.md) for a single detail.
- [`StreamlineTabBar`](tabs.md) for sections people switch between.

## How it is made

`StreamlineAccordion<T>(…)`

- `required List<Widget> children`: The sections.
- `Set<T>? expanded`: The values of the open sections; null keeps them inside.
- `Set<T> initiallyExpanded = const {}`: The values of the sections open at first, when `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open sections.
- `bool multiple = false`: Whether several sections can be open at once.
- `bool collapsible = true`: Whether the last open section can be closed.

Used with it: [`StreamlineDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      child: StreamlineAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            StreamlineDisclosure(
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

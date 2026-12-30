# Accordion: `TermAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`TermDisclosure`](disclosure.md) for a single detail.
- [`TermTabBar`](tabs.md) for sections people switch between.

## How it is made

`TermAccordion<T>(…)`

- `required List<Widget> children`: The sections.
- `Set<T>? expanded`: The open sections, if you keep them yourself; null leaves that to the accordion.
- `Set<T> initiallyExpanded = const {}`: The sections that begin open, for an accordion without `expanded`.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the open sections when one is opened or closed.
- `bool multiple = true`: Whether several can be open at once.
- `bool collapsible = true`: Whether the only open section can be closed.
- `int? headingLevel`: The level of all titles as headings for a screen reader, from 1 to 6.

Used with it: [`TermDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      child: TermAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            TermDisclosure(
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

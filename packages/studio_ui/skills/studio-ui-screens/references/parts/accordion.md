# Accordion: `StudioAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`StudioDisclosure`](disclosure.md) for a single detail.
- [`StudioTabBar`](tabs.md) for sections people switch between.

## How it is made

`StudioAccordion<T>(…)`

- `required List<Widget> children`: The sections, in order.
- `Set<T>? expanded`: The values of the open sections; null keeps them inside.
- `Set<T> initiallyExpanded = const {}`: The values of the sections open at first, when `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open sections.
- `bool multiple = true`: Whether several sections can be open at once.
- `bool collapsible = true`: Whether the open section can be closed when `multiple` is false.
- `int? headingLevel`: The level of the titles as headings, from 1 to 6.

Used with it: [`StudioDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      child: StudioAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            StudioDisclosure(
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

# Accordion: `MinimalAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`MinimalDisclosure`](disclosure.md) for a single detail.
- [`MinimalTabBar`](tabs.md) for sections people switch between.

## How it is made

`MinimalAccordion<T>(…)`

- `required List<Widget> children`: The rows, usually `MinimalDisclosure`s.
- `Set<T>? expanded`: The values of the open rows; null keeps them inside, starting with `initiallyExpanded`.
- `Set<T> initiallyExpanded = const {}`: The values of the rows that are open at first, when `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open rows when one opens or closes.
- `bool multiple = true`: Whether several rows can be open at once.
- `bool collapsible = true`: Whether the open row can be closed when `multiple` is false.
- `int? headingLevel`: The level of the titles as headings for a screen reader, from 1 to 6.

Used with it: [`MinimalDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            MinimalDisclosure(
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

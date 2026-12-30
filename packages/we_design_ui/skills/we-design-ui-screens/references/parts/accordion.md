# Accordion: `WeAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`WeDisclosure`](disclosure.md) for a single detail.
- [`WeTabBar`](tabs.md) for sections people switch between.

## How it is made

`WeAccordion<T>(…)`

- `required List<Widget> children`: The rows, in order, usually `WeDisclosure`s.
- `Set<T>? expanded`: The values of the open rows.
- `Set<T> initiallyExpanded = const {}`: The values of the rows that are open at first, when `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open rows after one is opened or closed.
- `bool multiple = true`: Whether more than one can be open.
- `bool collapsible = true`: Whether the open row can be closed, when only one can be open.
- `bool framed = true`: Whether it has a background.

Used with it: [`WeDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      child: WeAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            WeDisclosure(value: title, title: Text(title), child: Text(answer)),
        ],
      ),
    ),
  );
}
```

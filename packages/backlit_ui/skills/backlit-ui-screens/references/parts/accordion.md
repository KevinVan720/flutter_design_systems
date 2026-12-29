# Accordion: `BacklitAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`BacklitDisclosure`](disclosure.md) for a single detail.
- [`BacklitTabBar`](tabs.md) for sections people switch between.

## How it is made

`BacklitAccordion<T>(…)`

- `required List<Widget> children`: The disclosures, each given a `BacklitDisclosure.value`.
- `Set<T>? expanded`: The values open, for a caller that keeps them; null: it keeps its own.
- `Set<T> initiallyExpanded = const {}`: The values open at first, when it keeps its own.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values open after a press.
- `bool multiple = true`: Whether more than one can be open.
- `bool collapsible = true`: Whether the last open one can close.
- `bool framed = true`: Whether the questions share a panel of their own.

Used with it: [`BacklitDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the look keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      child: BacklitAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            BacklitDisclosure(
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

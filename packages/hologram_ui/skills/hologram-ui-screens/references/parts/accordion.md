# Accordion: `HologramAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`HologramDisclosure`](disclosure.md) for a single detail.
- [`HologramTabs`](tabs.md) for sections people switch between.

## How it is made

`HologramAccordion<T>(…)`

- `required List<Widget> children`: The disclosures, each with a `value`, in reading order.
- `Set<T>? expanded`: The values open, when the app keeps them; null keeps them here.
- `Set<T> initiallyExpanded = const {}`: The values open at first, when it keeps them.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values open after a change.
- `bool multiple = true`: Whether several may be open at once.
- `bool collapsible = true`: Whether the last open one may close.
- `bool framed = true`: Whether they stand in a plane.

Used with it: [`HologramDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      child: HologramAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            HologramDisclosure(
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

# Accordion: `AuroraAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`AuroraDisclosure`](disclosure.md) for a single detail.
- [`AuroraTabBar`](tabs.md) for sections people switch between.

## How it is made

`AuroraAccordion<T>(…)`

- `required List<Widget> children`: The sections. Each is an `AuroraDisclosure` with its own `value`.
- `Set<T>? expanded`: The values of the open sections, when your code keeps them. Null lets the accordion keep them.
- `Set<T> initiallyExpanded = const {}`: The sections that are open at first.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open sections after a press.
- `bool multiple = true`: Whether several sections can be open at once.
- `bool collapsible = true`: Whether the last open section can be closed.
- `bool framed = true`: Whether it brings its panel; without one it stands on what is round it.

Used with it: [`AuroraDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      child: AuroraAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            AuroraDisclosure(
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

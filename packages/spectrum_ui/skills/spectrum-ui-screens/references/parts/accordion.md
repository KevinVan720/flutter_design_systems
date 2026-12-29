# Accordion: `SpectrumAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`SpectrumDisclosure`](disclosure.md) for a single detail.
- [`SpectrumTabs`](tabs.md) for sections people switch between.

## How it is made

`SpectrumAccordion<T>(…)`

- `required List<Widget> children`: The sections. Each is a `SpectrumDisclosure` with its own `value`.
- `Set<T>? expanded`: The values of the open sections, when your code keeps them. Null lets the accordion keep them.
- `Set<T> initiallyExpanded = const {}`: The sections that are open at first.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the values of the open sections after a press.
- `bool multiple = true`: Whether several sections can be open at once.
- `bool collapsible = true`: Whether the last open section can be closed.
- `SpectrumSize size = SpectrumSize.m`: How large the titles are.
- `SpectrumDisclosureDensity density = SpectrumDisclosureDensity.regular`: How much room the titles have.
- `bool quiet = false`: Whether there are no lines between them.

## Its pieces

`SpectrumDisclosureDensity`: `compact`, `regular`, `spacious`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      child: SpectrumAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            SpectrumDisclosure(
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

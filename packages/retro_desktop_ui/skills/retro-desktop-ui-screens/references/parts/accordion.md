# Accordion: `RetroDesktopAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`RetroDesktopDisclosure`](disclosure.md) for a single detail.
- [`RetroDesktopTabBar`](tabs.md) for sections people switch between.

## How it is made

`RetroDesktopAccordion<T>(…)`

- `required List<Widget> children`: The sections, `RetroDesktopDisclosure`s in reading order; each one's `value` makes it a section the accordion keeps.
- `Set<T>? expanded`: The open sections' values, when the caller keeps them.
- `Set<T> initiallyExpanded = const {}`: The values of the sections open at first.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the open sections' values after a press.
- `bool multiple = true`: Whether several sections may be open at once; false opens one at a time.
- `bool collapsible = true`: Whether the open section of a one-open accordion shuts on its own press.
- `int? headingLevel`: The sections' level as headings, 1 to 6; a disclosure's own `headingLevel` wins.

Used with it: [`RetroDesktopDisclosure`](disclosure.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
      child: RetroDesktopAccordion<String>(
        multiple: false,
        initiallyExpanded: const {'Delivery times'},
        children: [
          for (final (title, answer) in _questions)
            RetroDesktopDisclosure(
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

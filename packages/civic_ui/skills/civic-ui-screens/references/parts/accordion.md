# Accordion: `CivicAccordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`CivicDetails`](disclosure.md) for a single detail.
- [`CivicTabBar`](tabs.md) for sections people switch between.

## How it is made

`CivicAccordion(…)`

- `required List<CivicAccordionSection> sections`: The sections, `CivicAccordionSection`s in reading order.
- `Set<int>? expanded`: The open sections' indexes, when the caller keeps them.
- `ValueChanged<Set<int>>? onExpandedChanged`: Called with the open sections' indexes after a press.
- `Set<int> initiallyExpanded = const {}`: The indexes of the sections open at first.
- `String? showAllLabel`: The text over the sections while any is shut.
- `String? hideAllLabel`: The text over the sections while all are open.
- `String? showLabel`: A shut section's words.
- `String? hideLabel`: An open section's words.
- `int? headingLevel`: Each heading's level to a screen reader.

## Its pieces

`CivicAccordionSection(…)`

- `required String title`: What the section is about, as a heading.
- `required Widget child`: What it shows when open.
- `String? summary`: A line under the title saying what it holds, open or shut.

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:civic_ui/civic_ui.dart';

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
      child: CivicAccordion(
        initiallyExpanded: const {0},
        sections: [
          for (final (title, answer) in _questions)
            CivicAccordionSection(title: title, child: Text(answer)),
        ],
      ),
    ),
  );
}
```

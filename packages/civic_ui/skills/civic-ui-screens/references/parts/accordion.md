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
- `String? showAllLabel`: The label above the sections; `CivicLocalizations.showAllSectionsLabel` when null.
- `String? hideAllLabel`: The label above the sections while all are open; `CivicLocalizations.hideAllSectionsLabel` when null.
- `String? showLabel`: The label of a closed section's button; "Show" when null, or "Expand" in the app's language.
- `String? hideLabel`: The label of an open section's button; "Hide" when null, or "Collapse" in the app's language.
- `int? headingLevel`: Each heading's level to a screen reader.

## Its pieces

`CivicAccordionSection(…)`

- `required String title`: The title.
- `required Widget child`: The content, shown while it is open.
- `String? summary`: A line below the title that says what is in the section.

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

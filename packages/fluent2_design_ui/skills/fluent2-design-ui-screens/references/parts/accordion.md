# Accordion: `Fluent2Accordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`Fluent2TabList`](tabs.md) for sections people switch between.

## How it is made

`Fluent2Accordion(…)`

- `required List<Fluent2AccordionItem> items`: The sections, `Fluent2AccordionItem`s in reading order.
- `bool multiple = false`: Whether more than one section may stand open.
- `bool collapsible = true`: Whether the open section may be shut again.
- `Set<Object>? expanded`: The open sections' values, when the caller keeps them.
- `Set<Object> initiallyExpanded = const <Object>{}`: The values of the sections open at first.
- `void Function(Object, bool)? onExpansionChanged`: Called with the section pressed and whether it is now open.
- `Fluent2AccordionSize size = Fluent2AccordionSize.medium`: Fluent's `size`: the headers' height and type.
- `Fluent2ExpandIconPosition expandIconPosition = Fluent2ExpandIconPosition.start`: Fluent's `expandIconPosition`: the chevron at the start or the end.
- `int? headingLevel`: Each header's level to a screen reader.

## Its pieces

`Fluent2AccordionItem(…)`

- `Widget? titleWidget`: `title` as a widget of the app's own, drawn in its place; `title` still names it (for a screen reader, search and type-ahead).
- `required Object value`: The value that names the section in the accordion's open set.
- `required String title`: The header's words.
- `required Widget child`: What the section shows while open.
- `Widget? icon`: The glyph before `title`; null shows none.
- `bool enabled = true`: False draws the header disabled; it does not open or shut.

`Fluent2AccordionSize`: `small`, `medium`, `large`, `extraLarge`

`Fluent2ExpandIconPosition`: `start`, `end`

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    child: Fluent2Accordion(
      initiallyExpanded: const {'Delivery times'},
      items: [
        for (final (title, answer) in _questions)
          Fluent2AccordionItem(value: title, title: title, child: Text(answer)),
      ],
    ),
  );
}
```

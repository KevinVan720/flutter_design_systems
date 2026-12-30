# Accordion: `Fluent2Accordion`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`Fluent2TabList`](tabs.md) for sections people switch between.

## How it is made

`Fluent2Accordion(…)`

- `required List<Fluent2AccordionItem> items`: The sections, in order.
- `bool multiple = false`: Whether several sections can be open at once.
- `bool collapsible = true`: Whether the last open section can be closed too.
- `Set<Object>? expanded`: The values of the open sections; when null, the accordion remembers them itself.
- `Set<Object> initiallyExpanded = const <Object>{}`: The values of the sections that are open at first, without `expanded`.
- `void Function(Object, bool)? onExpansionChanged`: Called with the value of the pressed section and whether it is now open.
- `Fluent2AccordionSize size = Fluent2AccordionSize.medium`: The size of the headers.
- `Fluent2ExpandIconPosition expandIconPosition = Fluent2ExpandIconPosition.start`: Where the arrow is.
- `int? headingLevel`: The heading level of the titles for a screen reader, from 1 to 6; none when null.

## Its pieces

`Fluent2AccordionItem(…)`

- `Widget? titleWidget`: Shown instead of `title`, which still names it for a screen reader.
- `required Object value`: The value that identifies the section.
- `required String title`: The title.
- `required Widget child`: The content, shown while the section is open.
- `Widget? icon`: An icon before `title`.
- `bool enabled = true`: Whether it can be opened and closed.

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

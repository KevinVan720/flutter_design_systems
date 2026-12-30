# Accordion: `GlassDisclosure`

An accordion is a stack of headings that each open their own text.

**Use it** for questions and answers, or groups of settings.

**Use instead:**

- [`GlassSegmentedControl`](tabs.md) for sections people switch between.

## How it is made

`GlassDisclosure(…)`

- `required Widget title`: What it holds.
- `required List<Widget> children`: The rows that show while it is open.
- `bool initiallyExpanded = false`: Whether it starts open, while `controller` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when a person opens or shuts it.
- `ExpansibleController? controller`: Opens and shuts it from outside.
- `bool enabled = true`: Whether it can be used.
- `Brightness? brightness`: Light or dark; null follows the platform.

Used with it: [`GlassList`](app-and-page.md), [`GlassListRow`](list-row.md), [`GlassListSection`](section-header.md).

## Read delivery questions

Delivery times starts open. Open Returns: where the design system keeps one answer open at a time, Delivery times closes. Open Payment, then press it again to close it.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

// One answer open at a time: opening one shuts the others.
class ReadQuestions extends StatefulWidget {
  const ReadQuestions({super.key});

  @override
  State<ReadQuestions> createState() => _ReadQuestionsState();
}

class _ReadQuestionsState extends State<ReadQuestions> {
  final _open = [for (final _ in _questions) ExpansibleController()];

  @override
  void initState() {
    super.initState();
    _open.first.expand();
  }

  @override
  void dispose() {
    for (final controller in _open) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 300,
      child: GlassList(
        children: [
          GlassListSection(
            children: [
              for (final (i, (title, answer)) in _questions.indexed)
                GlassDisclosure(
                  controller: _open[i],
                  title: Text(title),
                  onExpansionChanged: (open) {
                    if (!open) return;
                    for (final other in _open) {
                      if (other != _open[i]) other.collapse();
                    }
                  },
                  children: [GlassListRow(title: Text(answer))],
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
```

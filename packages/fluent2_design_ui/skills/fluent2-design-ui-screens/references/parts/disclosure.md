# Disclosure: `Fluent2Accordion`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`Fluent2Popover`](popover.md) for a note that leaves the page as it is.

## How it is made

`Fluent2Accordion(…)`

- `required List<Fluent2AccordionItem> items`: The sections, in order.
- `bool multiple = false`: Whether more than one section may be open.
- `bool collapsible = true`: Whether the open section may be shut again (with none open after).
- `Set<Object>? expanded`: Controls whether the detail is expanded. Leave it unset for internal state.
- `Set<Object> initiallyExpanded = const <Object>{}`: The sections open at first, by value.
- `void Function(Object, bool)? onExpansionChanged`: Told the section pressed and whether it is now open.
- `Fluent2AccordionSize size = Fluent2AccordionSize.medium`: Selects the size of the component.
- `Fluent2ExpandIconPosition expandIconPosition = Fluent2ExpandIconPosition.start`: Places the expansion indicator at the start or end.
- `int? headingLevel`: Each header's level as a heading to a screen reader, 1 to 6, where the page's outline places it (Fluent's `AccordionHeader` `as="h3"`: 3).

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

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const Fluent2Accordion(
        items: [
          Fluent2AccordionItem(
            value: 'pickup',
            title: 'Pickup instructions',
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}
```

# Description list: `Fluent2DescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`Fluent2Table`](table.md) for the facts of several things.
- [`Fluent2FormField`](form-field.md) for values people can change.
- [`Fluent2Stat`](stat-tile.md) for the one figure that matters most.

## How it is made

`Fluent2DescriptionList(…)`

- `required List<Fluent2DescriptionItem> properties`: The terms and values, in order.
- `Widget? title`: Sets the heading above the label–value pairs.
- `Fluent2DescriptionListLayout layout = Fluent2DescriptionListLayout.auto`: Each term beside its value, over it, or picked by the available width.
- `bool dividers = false`: Whether a hairline shows between items.
- `double labelWidth = 128`: The label column's width in the Fluent2DescriptionListLayout.columns layout.

## Its pieces

`Fluent2DescriptionItem(label, value, …)`

- `String label`: The term.
- `String? value`: The value's words; null shows `child`.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `Widget? child`: The value as a widget, when it is more than words.
- `Widget? icon`: The glyph before `label`; null shows none.
- `VoidCallback? onPressed`: Called when the item is pressed; null makes it still.

`Fluent2DescriptionListLayout`: `auto`, `columns`, `stacked`

Used with it: [`Fluent2Button`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class InspectBooking extends StatefulWidget {
  const InspectBooking({super.key});
  @override
  State<InspectBooking> createState() => _InspectBookingState();
}

class _InspectBookingState extends State<InspectBooking> {
  bool second = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Fluent2DescriptionList(
            properties: [
              Fluent2DescriptionItem('Room', second ? 'Loft' : 'Hall'),
              Fluent2DescriptionItem('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

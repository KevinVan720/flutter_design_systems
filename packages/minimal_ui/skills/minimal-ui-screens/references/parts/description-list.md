# Description list: `MinimalDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`MinimalTable`](table.md) for the facts of several things.
- [`MinimalFormField`](form-field.md) for values people can change.
- [`MinimalStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`MinimalDescriptionList(…)`

- `required List<MinimalProperty> properties`: The rows, top to bottom.

## Its pieces

`MinimalProperty(…)`

- `required Widget icon`: Its glyph.
- `required String label`: What it is.
- `String? value`: Its value; null for none yet.
- `String? detail`: A quiet tail after the value, set off by a middle dot: `best 21d`.
- `bool mono = false`: Print `value` in mono (a time, an id, a date).
- `MinimalTone? tone`: A status dot before the value, in the tone's colour.
- `Widget? child`: The value as a widget, in place of `value`.
- `String? placeholder`: What an empty property prints.
- `String? semanticValue`: The value as a screen reader says it, in place of `value` or of what a `child` announces.
- `VoidCallback? onPressed`: Edit the property; null for a row that only reads.
- `List<MinimalMenuItem>? items`: The property's choices, opened as a menu from the value, on its leading edge; the current one carries `selected: true`.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`MinimalButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalDescriptionList(
            properties: [
              MinimalProperty(
                icon: Icon(LucideIcons.mapPin),
                label: 'Room',
                value: second ? 'Loft' : 'Hall',
              ),
              MinimalProperty(
                icon: Icon(LucideIcons.calendar),
                label: 'Day',
                value: second ? 'Friday' : 'Monday',
              ),
            ],
          ),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```

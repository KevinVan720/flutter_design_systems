# Description list: `TermDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`TermTable`](table.md) for the facts of several things.
- [`TermTextField`](form-field.md) for values people can change.
- [`TermStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`TermDescriptionList(…)`

- `required List<(String, String)> items`: Each label together with its corresponding value.

Used with it: [`TermButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermDescriptionList(
            items: [
              ('Room', second ? 'Loft' : 'Hall'),
              ('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          TermButton(
            label: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```

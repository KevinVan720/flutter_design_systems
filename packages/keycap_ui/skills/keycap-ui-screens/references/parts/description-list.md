# Description list: `KeycapDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`KeycapTable`](table.md) for the facts of several things.
- [`KeycapField`](form-field.md) for values people can change.
- [`KeycapStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`KeycapDescriptionList(…)`

- `required List<({Widget term, Widget value})> items`: The terms with their values, in order.

Used with it: [`KeycapButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
          KeycapDescriptionList(
            items: [
              (term: Text('Room'), value: Text(second ? 'Loft' : 'Hall')),
              (term: Text('Day'), value: Text(second ? 'Friday' : 'Monday')),
            ],
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

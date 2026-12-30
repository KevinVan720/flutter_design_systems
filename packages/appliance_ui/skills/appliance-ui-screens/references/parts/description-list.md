# Description list: `ApplianceDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`ApplianceTable`](table.md) for the facts of several things.
- [`ApplianceField`](form-field.md) for values people can change.
- [`ApplianceStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`ApplianceDescriptionList(…)`

- `required List<(String, String)> items`: The names with their values, in order.

Used with it: [`ApplianceButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceDescriptionList(
            items: [
              ('Room', second ? 'Loft' : 'Hall'),
              ('Day', second ? 'Friday' : 'Monday'),
            ],
          ),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```

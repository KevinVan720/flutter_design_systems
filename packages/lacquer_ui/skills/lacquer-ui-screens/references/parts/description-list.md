# Description list: `LacquerDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`LacquerTable`](table.md) for the facts of several things.
- [`LacquerTextField`](form-field.md) for values people can change.
- [`LacquerStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`LacquerDescriptionList(…)`

- `required List<LacquerDescription> entries`: The terms with their details.

Used with it: [`LacquerButton`](button.md), [`LacquerDescription`](page.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
          LacquerDescriptionList(
            entries: [
              LacquerDescription(Text('Room'), Text(second ? 'Loft' : 'Hall')),
              LacquerDescription(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LacquerButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

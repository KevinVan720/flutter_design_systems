# Description list: `AuroraDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`AuroraTable`](table.md) for the facts of several things.
- [`AuroraTextField`](form-field.md) for values people can change.
- [`AuroraStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`AuroraDescriptionList(…)`

- `required List<AuroraDescription> items`: The names and their values.
- `bool stacked = false`: Whether each value goes below its name. By default it does on a narrow width and with large text.

## Its pieces

`AuroraDescription(…)`

- `required Widget term`: The name, such as "Seat".
- `required Widget details`: What belongs to it, such as "14A".

Used with it: [`AuroraButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraDescriptionList(
            items: [
              AuroraDescription(
                term: const Text('Room'),
                details: Text(second ? 'Loft' : 'Hall'),
              ),
              AuroraDescription(
                term: const Text('Day'),
                details: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AuroraButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

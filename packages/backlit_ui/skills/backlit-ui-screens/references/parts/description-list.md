# Description list: `BacklitDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`BacklitTable`](table.md) for the facts of several things.
- [`BacklitTextField`](form-field.md) for values people can change.
- [`BacklitStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`BacklitDescriptionList(…)`

- `required List<BacklitDescription> items`: The terms and descriptions.
- `bool stacked = false`: Whether each description goes under its term; by the width when null (under it below 360 wide or at large text).

## Its pieces

`BacklitDescription(…)`

- `required Widget term`: What it is about.
- `required Widget details`: What there is to say.

Used with it: [`BacklitButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitDescriptionList(
            items: [
              BacklitDescription(
                term: const Text('Room'),
                details: Text(second ? 'Loft' : 'Hall'),
              ),
              BacklitDescription(
                term: const Text('Day'),
                details: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

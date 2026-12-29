# Description list: `SpectrumLabeledValue`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`SpectrumTable`](table.md) for the facts of several things.
- [`SpectrumTextField`](form-field.md) for values people can change.
- [`SpectrumStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`SpectrumLabeledValue(…)`

- `required String labelText`: The name of the value.
- `required Widget child`: The value, usually a `Text`.
- `SpectrumSize? size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

Used with it: [`SpectrumButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              SpectrumLabeledValue(
                labelText: 'Room',
                child: Text(second ? 'Loft' : 'Hall'),
              ),
              SpectrumLabeledValue(
                labelText: 'Day',
                child: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SpectrumButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

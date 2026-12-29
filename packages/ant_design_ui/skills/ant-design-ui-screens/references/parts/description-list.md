# Description list: `AntDescriptions`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`AntTable`](table.md) for the facts of several things.
- [`AntInput`](form-field.md) for values people can change.
- [`AntStatistic`](stat-tile.md) for the one figure that matters most.

## How it is made

`AntDescriptions(…)`

- `required List<AntDescription> items`: The names and values.
- `Widget? title`: What it is about, over them.
- `Widget? extra`: What stands at the end of the `title`: a button.
- `bool bordered = false`: Whether lines part them, with the names on grey.
- `bool vertical = false`: Whether a value stands under its name and not beside it.
- `int? columns`: How many stand in a row; by the room when null: three from 768 on, two from 576, else one.
- `AntSize size = AntSize.large`: How much room the rows leave.

## Its pieces

`AntDescription(…)`

- `required Widget label`: The name.
- `required Widget child`: What it is.

`AntSize`: `small`, `middle`, `large`

Used with it: [`AntButton`](icon-button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntDescriptions(
            items: [
              AntDescription(
                label: const Text('Room'),
                child: Text(second ? 'Loft' : 'Hall'),
              ),
              AntDescription(
                label: const Text('Day'),
                child: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

# Description list: `RetroDesktopDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`RetroDesktopTable`](table.md) for the facts of several things.
- [`RetroDesktopFormField`](form-field.md) for values people can change.
- [`RetroDesktopStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`RetroDesktopDescriptionList(facts, …)`

- `List<RetroDesktopFact> facts`: The labelled facts displayed in order.
- `bool leaders = false`: Whether dotted leaders connect labels and values.

## Its pieces

`RetroDesktopFact(label, value, …)`

- `String label`: The visible or accessible name of this part.
- `String value`: The current value to display or edit.
- `Widget? icon`: The glyph shown with the content.
- `bool figures = false`: Whether `value` is set in the fixed-width surface, as a figure is.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopDescriptionList([
              RetroDesktopFact('Room', second ? 'Loft' : 'Hall'),
              RetroDesktopFact('Day', second ? 'Friday' : 'Monday'),
            ]),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(second ? 'First booking' : 'Second booking'),
              onPressed: () => setState(() => second = !second),
            ),
          ],
        ),
      ),
    ),
  );
}
```

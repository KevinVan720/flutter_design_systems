# Description list: `ComicDescriptionList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`ComicTable`](table.md) for the facts of several things.
- [`ComicFormField`](form-field.md) for values people can change.
- [`ComicStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`ComicDescriptionList(…)`

- `required List<ComicDescriptionItem> entries`: The pairs, in reading order.
- `double besideFrom = 480`: The width from which the term shows beside its detail.

## Its pieces

`ComicDescriptionItem(term, detail)`

- `Widget term`: What is described.
- `Widget detail`: Its description.

Used with it: [`ComicButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicDescriptionList(
            entries: [
              ComicDescriptionItem(
                Text('Room'),
                Text(second ? 'Loft' : 'Hall'),
              ),
              ComicDescriptionItem(
                Text('Day'),
                Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```

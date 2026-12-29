# Description list: `CivicSummaryList`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`CivicTable`](table.md) for the facts of several things.
- [`CivicTextField`](form-field.md) for values people can change.
- [`CivicKeyFigure`](stat-tile.md) for the one figure that matters most.

## How it is made

`CivicSummaryList(…)`

- `required List<CivicSummaryRow> rows`: The answers.

## Its pieces

`CivicSummaryRow(…)`

- `required String label`: What was asked, in a few words: Name, Date of birth.
- `required Widget value`: The answer, as the reader gave it.
- `String? actionLabel`: The action's word, in the reader's language: Change.
- `String? actionSemanticLabel`: What a screen reader hears for the action: Change your name.
- `VoidCallback? onActionPressed`: Called by the action; null shows no action.
- `Uri? actionUrl`: The address of the question's page the action goes back to: with one, Change is read as a link to it (`CivicLink.url`); without one, as a button that runs `onActionPressed` in place.

Used with it: [`CivicButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:civic_ui/civic_ui.dart';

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
          CivicSummaryList(
            rows: [
              CivicSummaryRow(
                label: 'Room',
                value: Text(second ? 'Loft' : 'Hall'),
              ),
              CivicSummaryRow(
                label: 'Day',
                value: Text(second ? 'Friday' : 'Monday'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CivicButton(
            onPressed: () => setState(() => second = !second),
            child: Text(second ? 'First booking' : 'Second booking'),
          ),
        ],
      ),
    ),
  );
}
```

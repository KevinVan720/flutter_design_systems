# Description list: `LedgerFacts`

A description list sets labels and their values in pairs.

**Use it** for the facts of one thing, such as a booking.

**Use instead:**

- [`LedgerRegister`](table.md) for the facts of several things.
- [`LedgerTextField`](form-field.md) for values people can change.
- [`LedgerStat`](stat-tile.md) for the one figure that matters most.

## How it is made

`LedgerFacts(…)`

- `required List<LedgerFact> facts`: The facts, in order.
- `LedgerFactColumns columns = LedgerFactColumns.two`: How the entries are laid out.
- `bool ruled = false`: Whether a coloured rule shows above the rows (when no heading does).

## Its pieces

`LedgerFact(label, text, …)`

- `String label`: The fact's name, in the capitals.
- `String text`: The fact's text, when it is not money.
- `required String note`: A line under the fact.
- `LedgerTone tone = LedgerTone.plain`: `LedgerTone.moneyIn` sets it green, `LedgerTone.over` vermilion.

`LedgerFact.money(…)`: A sum: its dollars, and its cents set smaller (`fact_money`). Also takes `num amount`, `bool showSign = false`, `bool showCents = true`. Without `text`.

`LedgerFactColumns`: `two`, `three`, `pair`

Used with it: [`LedgerButton`](button.md).

## Inspect a booking

Check the room and day for the first booking. Switch bookings and read the same two labels with their new values.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerFacts(
            facts: [
              LedgerFact('Room', second ? 'Loft' : 'Hall', note: 'Venue'),
              LedgerFact('Day', second ? 'Friday' : 'Monday', note: 'Visit'),
            ],
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(second ? 'First booking' : 'Second booking'),
            onPressed: () => setState(() => second = !second),
          ),
        ],
      ),
    ),
  );
}
```

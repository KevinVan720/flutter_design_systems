# Table: `LedgerRegister`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`LedgerDataTable`](data-table.md) for rows people sort.
- [`LedgerFacts`](description-list.md) for the facts of one item.
- [`LedgerRow`](list-row.md) for items with one or two facts.

## How it is made

`LedgerRegister(…)`

- `required List<Widget> children`: Its day groups and month rules, or its rows (showDay).
- `LedgerRegisterColumns columns = LedgerRegisterColumns.full`: Which of the desktop's columns show.
- `List<String>? heads`: The desktop's column heads, in order.
- `bool searchResults = false`: Uses the register’s search-result column layout.
- `bool showDay = false`: Whether each row carries its day, the first column widened (no day groups).

## Its pieces

`LedgerRegisterColumns`: `full`, `oneAccount`, `noCategory`, `noCategoryOneAccount`

`LedgerTransactionRow(…)`

- `required Widget title`: The merchant or the payer.
- `required Widget category`: The transaction's category.
- `required Widget when`: When it happened.
- `required Widget account`: The account it was on, in its column on the desktop.
- `required num amount`: The amount, signed.
- `String? initials`: The monogram's letters, when not the title's own.
- `Widget? glyph`: A move's glyph (a transfer's arrows, a card's payment): drawn dashed, its amount quiet.
- `bool pending = false`: Whether it has not settled yet, tagged.
- `Widget? pendingLabel`: The pending tag's text.
- `VoidCallback? onTap`: Opens the transaction's record.
- `FocusNode? focusNode`
- `bool autofocus = false`

Used with it: [`LedgerButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerRegister(
            columns: LedgerRegisterColumns.noCategoryOneAccount,
            heads: const ['Time', 'Item', 'Cost'],
            children: [
              for (final item in const [('Paper', 4.0), ('Ink', 7.0)])
                LedgerTransactionRow(
                  title: Text(item.$1),
                  category: Text('Supplies'),
                  when: Text('2 pm'),
                  account: Text('Desk'),
                  amount: item.$2 * (doubleOrder ? 2 : 1),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LedgerButton(
            Text(doubleOrder ? 'One order' : 'Two orders'),
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
          ),
        ],
      ),
    ),
  );
}
```

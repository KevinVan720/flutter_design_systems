# Slide to confirm: `MinimalSlideToConfirm`

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [`MinimalButton`](button.md) for a step that is easy to take back.
- [`MinimalDialog`](dialog.md) when people need to read something before they decide.

## How it is made

`MinimalSlideToConfirm(…)`

- `required String label`: What it asks for, such as “Slide to pay”.
- `required RawConfirmCallback? onConfirm`: The action. It shows that it is working while the Future runs, and goes back if that throws.
- `String? workingLabel`: The words while the action runs.
- `String? doneLabel`: The words once it is done.
- `Widget? icon`: The icon on the block; an arrow when null.
- `bool isDestructiveAction = false`: Draws it in the colour of danger.
- `RawConfirmErrorCallback? onError`: Hears what the action failed with.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

Used with it: [`MinimalButton`](button.md), [`MinimalHoldToConfirm`](over-the-page.md).

## Pay an invoice

Push the knob to the end to pay. Let go early and it goes back. The payment takes a second, then the next invoice can be paid.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class PayInvoice extends StatefulWidget {
  const PayInvoice({super.key});
  @override
  State<PayInvoice> createState() => _PayInvoiceState();
}

class _PayInvoiceState extends State<PayInvoice> {
  var invoice = 214;
  var paid = false;

  Future<void> pay() async {
    // Your payment goes here. If it throws, the slide goes back.
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => paid = true);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Invoice $invoice, \$48.00'),
        const SizedBox(height: 12),
        MinimalSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        MinimalButton(
          variant: MinimalButtonVariant.secondary,
          onPressed: paid
              ? () => setState(() {
                  invoice++;
                  paid = false;
                })
              : null,
          child: Text('Next invoice'),
        ),
      ],
    ),
  );
}
```

## Delete a draft

Hold the button until it has filled. Let go early and it empties again. Undo brings the draft back.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class DeleteDraft extends StatefulWidget {
  const DeleteDraft({super.key});
  @override
  State<DeleteDraft> createState() => _DeleteDraftState();
}

class _DeleteDraftState extends State<DeleteDraft> {
  var deleted = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
        const SizedBox(height: 12),
        if (deleted)
          MinimalButton(
            variant: MinimalButtonVariant.secondary,
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          MinimalHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}
```

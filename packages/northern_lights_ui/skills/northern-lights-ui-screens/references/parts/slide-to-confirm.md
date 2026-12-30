# Slide to confirm: `AuroraSlideToConfirm`

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [`AuroraButton`](button.md) for a step that is easy to take back.
- [`showAuroraDialog`](dialog.md) when people need to read something before they decide.

## How it is made

`AuroraSlideToConfirm(…)`

- `required String label`: The label, for what sliding does.
- `required RawConfirmCallback? onConfirm`: Called at the end; null disables it.
- `String? workingLabel`: The label while `onConfirm` is running; null is "Working".
- `String? doneLabel`: The label when it is done; null is "Done".
- `Widget? icon`: The icon on the knob; null shows an arrow.
- `bool isDestructiveAction = false`: Whether it deletes something: its light is red.
- `RawConfirmErrorCallback? onError`: Called with the error if `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`AuroraButton`](button.md), [`AuroraHoldToConfirm`](rows-and-forms.md).

## Pay an invoice

Push the knob to the end to pay. Let go early and it goes back. The payment takes a second, then the next invoice can be paid.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const SizedBox(height: 12),
        AuroraButton(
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
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          AuroraHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}
```

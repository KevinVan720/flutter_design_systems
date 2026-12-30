# Slide to confirm: `PixelSlideToConfirm`

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [`PixelButton`](button.md) for a step that is easy to take back.
- [`PixelDialog`](dialog.md) when people need to read something before they decide.

## How it is made

`PixelSlideToConfirm(…)`

- `required String label`: The label, which says what sliding does.
- `required RawConfirmCallback? onConfirm`: Called at the end; null disables it.
- `String? workingLabel`: The label while `onConfirm` runs; "Working" in the app's language when null.
- `String? doneLabel`: The label when it is done; "Done" in the app's language when null.
- `Widget? icon`: The icon on the handle; an arrow when null.
- `bool isDestructiveAction = false`: Whether the action is destructive, such as deleting.
- `RawConfirmErrorCallback? onError`: Called with the error when `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`PixelButton`](button.md), [`PixelGapY`](page.md), [`PixelHoldToConfirm`](rows-and-forms.md), [`PixelText`](drawn-in-pixels.md).

## Pay an invoice

Push the knob to the end to pay. Let go early and it goes back. The payment takes a second, then the next invoice can be paid.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelText('Invoice $invoice, \$48.00'),
        const PixelGapY(6),
        PixelSlideToConfirm(
          key: ValueKey(invoice),
          label: r'Slide to pay $48.00',
          workingLabel: 'Paying',
          doneLabel: 'Paid',
          onConfirm: pay,
        ),
        const PixelGapY(6),
        PixelButton(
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
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelText(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
        const PixelGapY(6),
        if (deleted)
          PixelButton(
            onPressed: () => setState(() => deleted = false),
            child: Text('Undo'),
          )
        else
          PixelHoldToConfirm(
            label: 'Hold to delete',
            isDestructiveAction: true,
            onConfirm: () => setState(() => deleted = true),
          ),
      ],
    ),
  );
}
```

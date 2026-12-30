# Slide to confirm: `RetroDesktopSlideToConfirm`

Slide to confirm is a control that acts only once its knob is pushed all the way to the end; hold to confirm acts once a button is held down.

**Use it** for a step that must not happen by accident, such as paying or deleting.

**Use instead:**

- [`RetroDesktopButton`](button.md) for a step that is easy to take back.
- [`RetroDesktopDialog`](dialog.md) when people need to read something before they decide.

## How it is made

`RetroDesktopSlideToConfirm(…)`

- `required String label`: What sliding it does.
- `required RawConfirmCallback? onConfirm`: Called at its end; null disables it.
- `String? workingLabel`: The text while `onConfirm` is working; null says "Working".
- `String? doneLabel`: The text when it is done; null says "Done".
- `Widget? icon`: The icon on the thumb; null takes a grip.
- `bool isDestructiveAction = false`: Whether it deletes something: a stop sign is before the text.
- `RawConfirmErrorCallback? onError`: Called with the error if `onConfirm` fails; null reports it to Flutter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopHoldToConfirm`](rows-and-forms.md), [`RetroDesktopSurface`](page.md).

## Pay an invoice

Push the knob to the end to pay. Let go early and it goes back. The payment takes a second, then the next invoice can be paid.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Invoice $invoice, \$48.00'),
          const SizedBox(height: 12),
          RetroDesktopSlideToConfirm(
            key: ValueKey(invoice),
            label: r'Slide to pay $48.00',
            workingLabel: 'Paying',
            doneLabel: 'Paid',
            onConfirm: pay,
          ),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text('Next invoice'),
            onPressed: paid
                ? () => setState(() {
                    invoice++;
                    paid = false;
                  })
                : null,
          ),
        ],
      ),
    ),
  );
}
```

## Delete a draft

Hold the button until it has filled. Let go early and it empties again. Undo brings the draft back.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(deleted ? 'The draft is deleted' : 'Draft: Autumn plans'),
          const SizedBox(height: 12),
          if (deleted)
            RetroDesktopButton(
              Text('Undo'),
              onPressed: () => setState(() => deleted = false),
            )
          else
            RetroDesktopHoldToConfirm(
              label: 'Hold to delete',
              isDestructiveAction: true,
              onConfirm: () => setState(() => deleted = true),
            ),
        ],
      ),
    ),
  );
}
```
